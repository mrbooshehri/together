import tempfile
import unittest
from pathlib import Path

from tools.together_supervisor import (
    Outcome,
    Supervisor,
    codex_executor,
    meaningful_change,
    snapshot,
)


BASE_CONFIG = {
    "max_executions": 20,
    "max_elapsed_seconds": 28_800,
    "max_transient_retries": 2,
    "max_consecutive_no_progress": 3,
    "success_delay_seconds": 15,
}


class FakeClock:
    def __init__(self):
        self.value = 0.0
        self.sleeps = []

    def now(self):
        return self.value

    def sleep(self, seconds):
        self.sleeps.append(seconds)
        self.value += seconds


class SupervisorTests(unittest.TestCase):
    def run_supervisor(self, tasks, outcomes, config=None, clock=None):
        clock = clock or FakeClock()
        calls = []

        def execute(task, number, timeout):
            calls.append((task["id"], number, timeout))
            result = outcomes.pop(0)
            return result

        supervisor = Supervisor(
            Path.cwd(), config or dict(BASE_CONFIG), tasks, execute,
            clock.sleep, clock.now, wall_clock=clock.now,
        )
        return supervisor.run(), calls, clock

    def test_execution_cap(self):
        report, calls, _ = self.run_supervisor(
            [{"id": "A", "priority": 1}],
            [Outcome(0, "in_progress", substantive=True) for _ in range(4)],
            {**BASE_CONFIG, "max_executions": 3},
        )
        self.assertEqual(report["stop_reason"], "limit_reached")
        self.assertEqual(len(calls), 3)

    def test_elapsed_time_cap(self):
        clock = FakeClock()

        def execute(task, number, timeout):
            self.assertEqual(timeout, 10)
            clock.value += 10
            return Outcome(0, "in_progress", substantive=True)

        supervisor = Supervisor(
            Path.cwd(), {**BASE_CONFIG, "max_elapsed_seconds": 10},
            [{"id": "A", "priority": 1}], execute, clock.sleep, clock.now,
            wall_clock=clock.now,
        )
        report = supervisor.run()
        self.assertEqual(report["execution_count"], 1)
        self.assertEqual(report["stop_reason"], "limit_reached")

    def test_two_transient_retries_then_stop(self):
        report, calls, _ = self.run_supervisor(
            [{"id": "A", "priority": 1}],
            [Outcome(75), Outcome(75), Outcome(75)],
        )
        self.assertEqual(report["stop_reason"], "execution_failed")
        self.assertEqual(len(calls), 3)
        self.assertEqual(report["execution_count"], 3)
        self.assertEqual(report["transient_retries"], 2)

    def test_transient_retry_cap_is_shared_across_deliverables(self):
        report, calls, _ = self.run_supervisor(
            [{"id": "A", "priority": 1}, {"id": "B", "priority": 2}],
            [
                Outcome(75), Outcome(0, "blocked", blocker="external fixture unavailable"),
                Outcome(75), Outcome(75),
            ],
        )
        self.assertEqual(report["stop_reason"], "execution_failed")
        self.assertEqual(len(calls), 4)
        self.assertEqual(report["transient_retries"], 2)

    def test_stop_after_three_executions_without_substantive_progress(self):
        report, calls, clock = self.run_supervisor(
            [{"id": "A", "priority": 1}], [Outcome(0) for _ in range(4)]
        )
        self.assertEqual(report["stop_reason"], "no_progress_limit")
        self.assertEqual(len(calls), 3)
        self.assertEqual(clock.sleeps, [15, 15])

    def test_waits_fifteen_seconds_between_successful_executions(self):
        report, calls, clock = self.run_supervisor(
            [{"id": "A", "priority": 1}, {"id": "B", "priority": 2}],
            [Outcome(0, "accepted", substantive=True), Outcome(0, "accepted", substantive=True)],
        )
        self.assertEqual(report["stop_reason"], "mission_complete_or_blocked")
        self.assertEqual([call[0] for call in calls], ["A", "B"])
        self.assertEqual(clock.sleeps, [15])

    def test_blocker_does_not_prevent_independent_eligible_work(self):
        report, calls, _ = self.run_supervisor(
            [{"id": "C2", "priority": 1}, {"id": "C3", "priority": 2}],
            [Outcome(0, "blocked", blocker="physical ARM64 hardware required"), Outcome(0, "accepted", substantive=True)],
        )
        self.assertEqual([call[0] for call in calls], ["C2", "C3"])
        self.assertEqual(report["deliverables"][0]["status"], "blocked")
        self.assertEqual(report["deliverables"][0]["blocker"], "physical ARM64 hardware required")

    def test_dependency_blocks_selection_until_accepted(self):
        clock = FakeClock()
        tasks = [
            {"id": "B", "priority": 1, "depends_on": ["A"]},
            {"id": "A", "priority": 2},
        ]
        report, calls, _ = self.run_supervisor(
            tasks, [Outcome(0, "accepted", substantive=True), Outcome(0, "accepted", substantive=True)], clock=clock
        )
        self.assertEqual([call[0] for call in calls], ["A", "B"])
        self.assertEqual(report["deliverables"][0]["status"], "accepted")

    def test_documentation_only_checkpoint_is_not_progress(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            subprocess_run = __import__("subprocess").run
            subprocess_run(["git", "init", "-q"], cwd=root, check=True)
            (root / "PROGRESS.md").write_text("old checkpoint\n", encoding="utf-8")
            subprocess_run(["git", "add", "PROGRESS.md"], cwd=root, check=True)
            subprocess_run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "initial"], cwd=root, check=True)
            before = snapshot(root)
            (root / "PROGRESS.md").write_text("new checkpoint only\n", encoding="utf-8")
            self.assertFalse(meaningful_change(root, before, "verified-evidence"))

    def test_verified_evidence_counts_only_with_evidence_text(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            subprocess_run = __import__("subprocess").run
            subprocess_run(["git", "init", "-q"], cwd=root, check=True)
            (root / "PROGRESS.md").write_text("old checkpoint\n", encoding="utf-8")
            (root / "docs/development").mkdir(parents=True)
            (root / "docs/development/SECURITY_BACKLOG.md").write_text("open requirement\n", encoding="utf-8")
            subprocess_run(["git", "add", "PROGRESS.md", "docs/development/SECURITY_BACKLOG.md"], cwd=root, check=True)
            subprocess_run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "initial"], cwd=root, check=True)
            before = snapshot(root)
            (root / "docs/development/SECURITY_BACKLOG.md").write_text(
                "SEC-002 emulator verification passed with `python3 -m unittest test_secure.py`.\n",
                encoding="utf-8",
            )
            self.assertTrue(meaningful_change(root, before, "verified-evidence"))

    def test_codex_launcher_uses_write_sandbox_without_bypass_flags(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            fake = root / "fake-codex"
            fake.write_text(
                "#!/usr/bin/env python3\n"
                "import pathlib, sys\n"
                "args = sys.argv[1:]\n"
                "codex_home = pathlib.Path(__import__('os').environ['CODEX_HOME'])\n"
                "assert codex_home.is_relative_to(pathlib.Path.cwd())\n"
                "assert (codex_home / 'auth.json').is_symlink()\n"
                "assert (codex_home / 'config.toml').is_symlink()\n"
                "(codex_home / 'installation_id').write_text('synthetic-installation-id')\n"
                "assert '--sandbox' in args and args[args.index('--sandbox') + 1] == 'workspace-write'\n"
                "assert not any('bypass' in item or item in {'--yolo', '--approve-for-me', '--ask-for-approval'} for item in args)\n"
                "out = pathlib.Path(args[args.index('--output-last-message') + 1])\n"
                "out.write_text('SUPERVISOR-RESULT: accepted\\nSUPERVISOR-PROGRESS: implementation\\nSUPERVISOR-BLOCKER:')\n",
                encoding="utf-8",
            )
            fake.chmod(0o755)
            source_home = root / "owner-codex-home"
            source_home.mkdir()
            for name in ("auth.json", "config.toml", "AGENTS.md"):
                (source_home / name).write_text("synthetic fixture only\n", encoding="utf-8")
            (source_home / "skills").mkdir()
            config = {
                "codex_command": str(fake),
                "sandbox": "workspace-write",
            }
            outcome = codex_executor(root, config, source_home)(
                {"id": "synthetic", "prompt": "test"}, 1, 10
            )
            self.assertEqual(outcome.returncode, 0)
            self.assertEqual(outcome.result, "accepted")
            self.assertFalse((source_home / "installation_id").exists())
            self.assertFalse(any((root / "tools" / "supervisor").iterdir()))

    def test_launcher_rejects_non_write_sandbox_config(self):
        with self.assertRaises(ValueError):
            codex_executor(Path.cwd(), {"sandbox": "danger-full-access"})

    def test_resume_preserves_execution_and_elapsed_budgets(self):
        clock = FakeClock()
        calls = []

        def execute(task, number, timeout):
            calls.append((number, timeout))
            return Outcome(0, "accepted", substantive=True)

        prior = {
            "stop_reason": "execution_failed",
            "execution_count": 1,
            "transient_retries": 1,
            "elapsed_seconds": 4,
            "run_started_unix": 90,
            "consecutive_without_progress": 0,
            "outcomes": [{"task": "A", "execution": 1, "outcome": "failed"}],
        }
        supervisor = Supervisor(
            Path.cwd(), BASE_CONFIG, [{"id": "A", "priority": 1}], execute,
            clock.sleep, clock.now, wall_clock=lambda: 100, prior=prior,
        )
        report = supervisor.run()
        self.assertEqual(calls, [(2, 28_790)])
        self.assertEqual(report["execution_count"], 2)
        self.assertGreaterEqual(report["elapsed_seconds"], 10)

    def test_resume_preserves_run_wide_retry_limit(self):
        clock = FakeClock()

        def execute(task, number, timeout):
            return Outcome(75)

        prior = {
            "stop_reason": "execution_failed",
            "execution_count": 2,
            "transient_retries": 2,
            "elapsed_seconds": 7,
            "consecutive_without_progress": 0,
            "outcomes": [],
        }
        supervisor = Supervisor(
            Path.cwd(), BASE_CONFIG, [{"id": "A", "priority": 1}], execute,
            clock.sleep, clock.now, prior=prior,
        )
        report = supervisor.run()
        self.assertEqual(report["stop_reason"], "execution_failed")
        self.assertEqual(report["execution_count"], 3)
        self.assertEqual(report["transient_retries"], 2)


if __name__ == "__main__":
    unittest.main()
