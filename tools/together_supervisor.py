#!/usr/bin/env python3
"""Bounded local Codex runner for authorized Together deliverables."""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Callable, Protocol


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CONFIG = ROOT / "tools/supervisor/config.json"
DEFAULT_MISSION = ROOT / "tools/supervisor/mission.json"
TRANSIENT_CODES = {75, 124, 137, 143}


class Executor(Protocol):
    def __call__(self, task: dict, execution_number: int, timeout: float) -> "Outcome": ...


@dataclass
class Outcome:
    returncode: int
    result: str = "in_progress"
    progress: str = "none"
    blocker: str = ""
    substantive: bool = False
    summary: str = ""


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def parse_result(message: str) -> tuple[str, str, str]:
    values = {}
    for key in ("SUPERVISOR-RESULT", "SUPERVISOR-PROGRESS", "SUPERVISOR-BLOCKER"):
        match = re.search(rf"(?m)^{re.escape(key)}:\s*(.*?)\s*$", message)
        values[key] = match.group(1).strip() if match else ""
    result = values["SUPERVISOR-RESULT"].lower()
    progress = values["SUPERVISOR-PROGRESS"].lower()
    if result not in {"accepted", "blocked", "in_progress", "failed"}:
        result = "failed"
    if progress not in {"implementation", "verified-evidence", "requirement-closure", "none"}:
        progress = "none"
    return result, progress, values["SUPERVISOR-BLOCKER"][:500]


def snapshot(root: Path) -> tuple[str, set[str]]:
    head = subprocess.run(
        ["git", "rev-parse", "HEAD"], cwd=root, text=True, capture_output=True, check=True
    ).stdout.strip()
    status = subprocess.run(
        ["git", "status", "--porcelain", "--untracked-files=all"],
        cwd=root,
        text=True,
        capture_output=True,
        check=True,
    ).stdout
    paths = {line[3:] for line in status.splitlines() if len(line) > 3}
    return head, paths


def meaningful_change(root: Path, before: tuple[str, set[str]], progress: str) -> bool:
    after = snapshot(root)
    changed = set(after[1] - before[1])
    if after[0] != before[0]:
        diff = subprocess.run(
            ["git", "diff", "--name-only", f"{before[0]}..{after[0]}"],
            cwd=root,
            text=True,
            capture_output=True,
            check=True,
        ).stdout
        changed.update(line for line in diff.splitlines() if line)
    implementation = any(
        not path.startswith(("docs/", "specs/", ".specify/"))
        and Path(path).suffix not in {".md", ".txt", ".csv"}
        for path in changed
    )
    if implementation:
        return True
    if progress not in {"verified-evidence", "requirement-closure"}:
        return False
    evidence_paths = {
        "PROGRESS.md",
        "docs/development/HANDOVER.md",
        "docs/development/SECURITY_BACKLOG.md",
    }
    if not changed.intersection(evidence_paths):
        return False
    diff_args = ["git", "diff", f"{before[0]}..{after[0]}"] if before[0] != after[0] else ["git", "diff", "HEAD"]
    diff_text = subprocess.run(
        [*diff_args, "--", *sorted(changed.intersection(evidence_paths))],
        cwd=root,
        text=True,
        capture_output=True,
        check=True,
    ).stdout
    added = "\n".join(line[1:] for line in diff_text.splitlines() if line.startswith("+"))
    if progress == "verified-evidence":
        return bool(re.search(r"(?i)(\bverified\b|\bpass(?:ed)?\b).*(flutter|dart|adb|emulator|test|SEC-)", added))
    return "SEC-" in added and bool(re.search(r"(?i)\bcomplete\b", added))


class Supervisor:
    def __init__(
        self,
        root: Path,
        config: dict,
        tasks: list[dict],
        executor: Executor,
        sleep: Callable[[float], None] = time.sleep,
        clock: Callable[[], float] = time.monotonic,
        wall_clock: Callable[[], float] = time.time,
        prior: dict | None = None,
    ):
        self.root, self.config, self.tasks = root, config, tasks
        self.executor, self.sleep, self.clock = executor, sleep, clock
        prior = prior or {}
        self.elapsed_offset = float(prior.get("elapsed_seconds", 0))
        self.wall_clock = wall_clock
        self.run_started_unix = float(prior.get("run_started_unix", wall_clock() - self.elapsed_offset))
        self.executions = int(prior.get("execution_count", 0))
        self.transient_retries = int(prior.get("transient_retries", 0))
        self.no_progress = int(prior.get("consecutive_without_progress", 0))
        self.start = clock()
        self.outcomes: list[dict] = list(prior.get("outcomes", []))

    def elapsed(self) -> float:
        return max(self.elapsed_offset + self.clock() - self.start, self.wall_clock() - self.run_started_unix)

    def eligible(self) -> dict | None:
        accepted = {item["id"] for item in self.tasks if item.get("status") == "accepted"}
        candidates = [
            item
            for item in self.tasks
            if item.get("status", "pending") == "pending"
            and set(item.get("depends_on", [])).issubset(accepted)
        ]
        return sorted(candidates, key=lambda item: (item.get("priority", 999), item["id"]))[0] if candidates else None

    def run(self) -> dict:
        while self.executions < self.config["max_executions"]:
            if self.elapsed() >= self.config["max_elapsed_seconds"]:
                break
            task = self.eligible()
            if task is None:
                break
            while True:
                if self.executions >= self.config["max_executions"] or self.elapsed() >= self.config["max_elapsed_seconds"]:
                    return self.record("limit_reached")
                before = snapshot(self.root)
                self.executions += 1
                timeout = max(1, self.config["max_elapsed_seconds"] - self.elapsed())
                outcome = self.executor(task, self.executions, timeout)
                if outcome.returncode in TRANSIENT_CODES and self.transient_retries < self.config["max_transient_retries"]:
                    self.transient_retries += 1
                    self.outcomes.append({"task": task["id"], "execution": self.executions, "outcome": "transient_retry", "attempt": self.transient_retries})
                    continue
                if outcome.returncode != 0:
                    task["status"] = "pending"
                    self.outcomes.append({"task": task["id"], "execution": self.executions, "outcome": "failed", "summary": outcome.summary[:300]})
                    return self.record("execution_failed")
                meaningful = outcome.substantive or meaningful_change(self.root, before, outcome.progress)
                self.no_progress = 0 if meaningful else self.no_progress + 1
                if outcome.result == "accepted":
                    task["status"] = "accepted"
                elif outcome.result == "blocked":
                    task["status"] = "blocked"
                    task["blocker"] = outcome.blocker
                elif outcome.result == "failed":
                    task["status"] = "failed"
                else:
                    task["status"] = "pending"
                self.outcomes.append({
                    "task": task["id"], "execution": self.executions,
                    "outcome": outcome.result, "progress": outcome.progress if meaningful else "none",
                    "blocker": outcome.blocker, "summary": outcome.summary[:300],
                })
                if self.no_progress >= self.config["max_consecutive_no_progress"]:
                    return self.record("no_progress_limit")
                if outcome.result in {"accepted", "blocked"} and self.eligible() is None:
                    return self.record("mission_complete_or_blocked")
                if self.executions < self.config["max_executions"] and outcome.result != "failed":
                    remaining = self.config["max_elapsed_seconds"] - self.elapsed()
                    if remaining <= 0:
                        return self.record("limit_reached")
                    self.sleep(min(self.config["success_delay_seconds"], remaining))
                if outcome.result == "failed":
                    return self.record("task_failed")
                break
        limited = (
            self.executions >= self.config["max_executions"]
            or self.elapsed() >= self.config["max_elapsed_seconds"]
        )
        return self.record("limit_reached" if limited else "mission_complete_or_blocked")

    def record(self, stop_reason: str) -> dict:
        return {
            "stop_reason": stop_reason,
            "execution_count": self.executions,
            "transient_retries": self.transient_retries,
            "run_started_utc": datetime.fromtimestamp(self.run_started_unix, timezone.utc).isoformat(),
            "run_started_unix": self.run_started_unix,
            "elapsed_seconds": round(self.elapsed(), 3),
            "consecutive_without_progress": self.no_progress,
            "outcomes": self.outcomes,
            "deliverables": [{"id": t["id"], "status": t.get("status", "pending"), "blocker": t.get("blocker", "")} for t in self.tasks],
            "next_eligible": (self.eligible() or {}).get("id"),
        }


def codex_executor(root: Path, config: dict, codex_home_source: Path | None = None) -> Executor:
    if config.get("sandbox") != "workspace-write":
        raise ValueError("Supervisor requires the workspace-write sandbox")
    source_home = codex_home_source or (Path.home() / ".codex")

    def execute(task: dict, execution_number: int, timeout: float) -> Outcome:
        prompt = (
            task["prompt"]
            + "\n\nAt the end, emit exactly these machine-readable lines (blocker may be blank):\n"
            + "SUPERVISOR-RESULT: accepted|blocked|in_progress|failed\n"
            + "SUPERVISOR-PROGRESS: implementation|verified-evidence|requirement-closure|none\n"
            + "SUPERVISOR-BLOCKER: concise blocker without sensitive content"
        )
        supervisor_temp = root / "tools" / "supervisor"
        supervisor_temp.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(
            prefix=".codex-home-", dir=supervisor_temp
        ) as temp_dir:
            codex_home = Path(temp_dir)
            for name in ("auth.json", "config.toml", "AGENTS.md", "skills"):
                source = source_home / name
                if source.exists():
                    (codex_home / name).symlink_to(source, target_is_directory=source.is_dir())
            last_message = Path(temp_dir) / "last-message.txt"
            command = [
                config["codex_command"], "exec", "--sandbox", config["sandbox"],
                "-C", str(root),
                "--output-last-message", str(last_message), "-",
            ]
            try:
                environment = os.environ.copy()
                environment["CODEX_HOME"] = str(codex_home)
                completed = subprocess.run(
                    command, input=prompt, text=True, capture_output=True,
                    cwd=root, env=environment, timeout=timeout,
                )
            except subprocess.TimeoutExpired:
                return Outcome(124, summary="Codex execution reached the run time limit")
            message = last_message.read_text(encoding="utf-8") if last_message.exists() else completed.stdout
            result, progress, blocker = parse_result(message)
            summary = message[-500:] if message else completed.stderr[-500:]
            return Outcome(completed.returncode, result, progress, blocker, False, summary)
    return execute


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)
    run_parser = subparsers.add_parser("run", help="run one bounded mission")
    run_parser.add_argument("--config", type=Path, default=DEFAULT_CONFIG)
    run_parser.add_argument("--mission", type=Path, default=DEFAULT_MISSION)
    run_parser.add_argument("--record", type=Path, default=ROOT / "tools/supervisor/last-run.json")
    run_parser.add_argument("--resume", action="store_true", help="resume an execution failure without resetting run limits")
    args = parser.parse_args(argv)
    if args.command == "run":
        config, mission = load_json(args.config), load_json(args.mission)
        record_path = args.record.resolve()
        if not record_path.is_relative_to(ROOT):
            parser.error("run records must stay inside the Together repository")
        prior = None
        previous = load_json(record_path) if record_path.exists() else None
        if args.resume:
            if previous is None:
                parser.error("--resume requires an existing run record")
            if previous.get("stop_reason") != "execution_failed":
                parser.error("only an execution-failed run can be resumed")
            if previous.get("execution_count", 0) >= config["max_executions"]:
                parser.error("the execution limit has already been reached")
            if previous.get("elapsed_seconds", 0) >= config["max_elapsed_seconds"]:
                parser.error("the elapsed-time limit has already been reached")
            if previous.get("consecutive_without_progress", 0) >= config["max_consecutive_no_progress"]:
                parser.error("the no-progress limit has already been reached")
            if previous.get("transient_retries", 0) > config["max_transient_retries"]:
                parser.error("the transient retry limit has been exceeded")
            prior = previous
        if previous is not None:
            prior_status = {item["id"]: item for item in previous.get("deliverables", [])}
            for task in mission["deliverables"]:
                if task["id"] in prior_status:
                    task["status"] = prior_status[task["id"]].get("status", "pending")
                    task["blocker"] = prior_status[task["id"]].get("blocker", "")
        supervisor = Supervisor(ROOT, config, mission["deliverables"], codex_executor(ROOT, config), prior=prior)
        report = supervisor.run()
        record_path.parent.mkdir(parents=True, exist_ok=True)
        record_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        print(json.dumps(report, indent=2))
        return 0 if report["stop_reason"] != "execution_failed" else 1
    return 2


if __name__ == "__main__":
    sys.exit(main())
