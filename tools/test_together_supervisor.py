import tempfile
import subprocess
import unittest
from pathlib import Path

from tools.together_supervisor import (
    Outcome,
    Supervisor,
    codex_executor,
    meaningful_change,
    reconcile_tasks,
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
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            check_paths = {
                check["path"] for task in tasks
                for check in task.get("acceptance_checks", []) + task.get("blocker_checks", [])
            }
            for relative in check_paths:
                path = root / relative
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text("baseline\n", encoding="utf-8")
            if not check_paths:
                (root / "baseline.txt").write_text("baseline\n", encoding="utf-8")
            subprocess.run(["git", "add", "-A"], cwd=root, check=True)
            subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "baseline"], cwd=root, check=True)

            def execute(task, number, timeout):
                calls.append((task["id"], number, timeout))
                result = outcomes.pop(0)
                checks = task.get("acceptance_checks", []) if result.result == "accepted" else task.get("blocker_checks", [])
                if checks and result.evidence_paths is None:
                    result.evidence_paths = [check["path"] for check in checks]
                    for check in checks:
                        path = root / check["path"]
                        path.write_text(check["pattern"] + "\n", encoding="utf-8")
                return result

            supervisor = Supervisor(
                root, config or dict(BASE_CONFIG), tasks, execute,
                clock.sleep, clock.now, wall_clock=clock.now,
            )
            return supervisor.run(), calls, clock

    @staticmethod
    def accepted_task(task_id, priority=1, dependency=None):
        path = f"evidence/{task_id}.md"
        return {
            "id": task_id, "priority": priority,
            "depends_on": [dependency] if dependency else [],
            "evidence_paths": [path],
            "acceptance_checks": [{"path": path, "pattern": f"VERIFIED {task_id}"}],
        }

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

    def test_supervisor_wide_child_process_failure_still_stops_the_run(self):
        report, calls, _ = self.run_supervisor(
            [{"id": "A", "priority": 1}, {"id": "B", "priority": 2}],
            [Outcome(1, "failed", summary="Codex child process failed to start.")],
        )
        self.assertEqual(report["stop_reason"], "execution_failed")
        self.assertEqual([call[0] for call in calls], ["A"])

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
            [self.accepted_task("A"), self.accepted_task("B", 2)],
            [Outcome(0, "accepted", "verified-evidence"), Outcome(0, "accepted", "verified-evidence")],
        )
        self.assertEqual(report["stop_reason"], "mission_complete")
        self.assertEqual([call[0] for call in calls], ["A", "B"])
        self.assertEqual(clock.sleeps, [15])

    def test_blocker_does_not_prevent_independent_eligible_work(self):
        blocked_path = "docs/development/SECURITY_BACKLOG.md"
        blocked_task = {
            "id": "C2-SEC009-physical", "priority": 1, "depends_on": [],
            "evidence_paths": [blocked_path],
            "blocker_checks": [{"path": blocked_path, "pattern": "physical hardware required"}],
        }
        report, calls, _ = self.run_supervisor(
            [blocked_task, self.accepted_task("C4-D7-goals", 2)],
            [Outcome(0, "blocked", "verified-evidence", "physical hardware required"), Outcome(0, "accepted", "verified-evidence")],
        )
        self.assertEqual([call[0] for call in calls], ["C2-SEC009-physical", "C4-D7-goals"])
        self.assertEqual(report["deliverables"][0]["status"], "blocked")
        self.assertEqual(report["deliverables"][0]["blocker"], "physical hardware required")
        self.assertEqual(report["stop_reason"], "blocked_work_remaining")

    def test_task_local_failure_preserves_evidence_and_continues_to_independent_work(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            failure_path = "specs/003-dependency-provenance/evidence.csv"
            accepted = self.accepted_task("C3-licensed-holiday-evidence", 2)
            (root / failure_path).parent.mkdir(parents=True)
            (root / failure_path).write_text("no new source evidence\n", encoding="utf-8")
            accepted_path = root / accepted["acceptance_checks"][0]["path"]
            accepted_path.parent.mkdir(parents=True)
            accepted_path.write_text("baseline\n", encoding="utf-8")
            subprocess.run(["git", "add", "-A"], cwd=root, check=True)
            subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "baseline"], cwd=root, check=True)

            failed = {
                "id": "C2-SEC008-batch", "priority": 1, "depends_on": [],
                "evidence_paths": [failure_path], "failure_watch_paths": [failure_path],
            }
            calls = []

            def execute(task, number, timeout):
                calls.append(task["id"])
                if task["id"] == failed["id"]:
                    return Outcome(0, "failed", summary="Independent acceptance review unavailable.", evidence_paths=[failure_path])
                accepted_path.write_text(accepted["acceptance_checks"][0]["pattern"] + "\n", encoding="utf-8")
                return Outcome(0, "accepted", "verified-evidence", evidence_paths=[accepted["acceptance_checks"][0]["path"]])

            report = Supervisor(root, BASE_CONFIG, [failed, accepted], execute, lambda _: None, lambda: 0, wall_clock=lambda: 0).run()
            self.assertEqual(calls, ["C2-SEC008-batch", "C3-licensed-holiday-evidence"])
            failed_record = next(item for item in report["deliverables"] if item["id"] == failed["id"])
            self.assertEqual(failed_record["status"], "failed")
            self.assertEqual(failed_record["failure"], "Independent acceptance review unavailable.")
            self.assertEqual(failed_record["failure_evidence"], [failure_path])
            self.assertEqual(report["stop_reason"], "blocked_work_remaining")

            reconcile_tasks([failed, accepted], report, root)
            self.assertEqual(failed["status"], "failed")
            self.assertIsNone(Supervisor(root, BASE_CONFIG, [failed, accepted], lambda *_: Outcome(0)).eligible())
            (root / failure_path).write_text("new artifact evidence available\n", encoding="utf-8")
            reconcile_tasks([failed, accepted], report, root)
            self.assertEqual(failed["status"], "pending")

    def test_dependency_blocks_selection_until_accepted(self):
        clock = FakeClock()
        tasks = [
            self.accepted_task("B", 1, "A"),
            self.accepted_task("A", 2),
        ]
        report, calls, _ = self.run_supervisor(
            tasks, [Outcome(0, "accepted", "verified-evidence"), Outcome(0, "accepted", "verified-evidence")], clock=clock
        )
        self.assertEqual([call[0] for call in calls], ["A", "B"])
        self.assertEqual(report["deliverables"][0]["status"], "accepted")

    def test_accepted_result_without_changed_verified_evidence_is_not_accepted(self):
        report, calls, _ = self.run_supervisor(
            [self.accepted_task("C2-SEC008-batch")],
            [Outcome(0, "accepted", "implementation", substantive=True, evidence_paths=[])],
            {**BASE_CONFIG, "max_executions": 1},
        )
        self.assertEqual(len(calls), 1)
        self.assertEqual(report["deliverables"][0]["status"], "pending")
        self.assertEqual(report["outcomes"][0]["outcome"], "in_progress")
        self.assertEqual(report["stop_reason"], "limit_reached")

    def test_fresh_run_ignores_stale_package_blockers_and_does_not_zero_select(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            (root / "docs/development").mkdir(parents=True)
            authority = root / "docs/development/DEVELOPMENT_PLAN.md"
            authority.write_text("C2 SEC-008 still has eligible exact artifact comparisons.\n", encoding="utf-8")
            artifact = root / "specs/003-dependency-provenance/evidence.csv"
            artifact.parent.mkdir(parents=True)
            artifact.write_text("pending\n", encoding="utf-8")
            subprocess.run(["git", "add", "-A"], cwd=root, check=True)
            subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "baseline"], cwd=root, check=True)
            task = {
                "id": "C2-SEC008-batch", "priority": 1, "depends_on": [],
                "evidence_paths": ["docs/development/DEVELOPMENT_PLAN.md", "specs/003-dependency-provenance/evidence.csv"],
                "acceptance_checks": [{"path": "specs/003-dependency-provenance/evidence.csv", "pattern": "PASS T016"}],
            }
            stale_record = {"deliverables": [
                {"id": "C2", "status": "blocked", "blocker": "could not retrieve task specifications"},
                {"id": "C3", "status": "blocked", "blocker": "Calendar fixture unavailable"},
            ]}
            reconcile_tasks([task], stale_record, root)
            calls = []

            def execute(selected, number, timeout):
                calls.append(selected["id"])
                artifact.write_text("PASS T016\n", encoding="utf-8")
                authority.write_text("C2-SEC008-batch accepted after verified evidence.\n", encoding="utf-8")
                return Outcome(0, "accepted", "verified-evidence", evidence_paths=[
                    "docs/development/DEVELOPMENT_PLAN.md", "specs/003-dependency-provenance/evidence.csv"
                ])

            report = Supervisor(root, BASE_CONFIG, [task], execute, lambda _: None, lambda: 0, wall_clock=lambda: 0).run()
            self.assertEqual(calls, ["C2-SEC008-batch"])
            self.assertEqual(report["execution_count"], 1)
            self.assertEqual(report["stop_reason"], "mission_complete")

    def test_current_mission_reconciles_old_package_record_to_individual_deliverables(self):
        root = Path(__file__).resolve().parents[1]
        mission = __import__("json").loads((root / "tools/supervisor/mission.json").read_text(encoding="utf-8"))
        tasks = mission["deliverables"]
        ids = {task["id"] for task in tasks}
        self.assertNotIn("C2", ids)
        self.assertNotIn("C3", ids)
        self.assertTrue({"C2-SEC008-batch", "C3-calendar-provider-fixture", "C4-D7-goals-history", "C5-essential-accessibility", "C6-release-build-config"}.issubset(ids))
        for task in tasks:
            prompt = task.get("prompt", "")
            for name, path in (
                ("DEVELOPMENT_PLAN.md", "docs/development/DEVELOPMENT_PLAN.md"),
                ("SECURITY_BACKLOG.md", "docs/development/SECURITY_BACKLOG.md"),
                ("HANDOVER.md", "docs/development/HANDOVER.md"),
                ("UI_COMPLETENESS_AUDIT.md", "docs/design/UI_COMPLETENESS_AUDIT.md"),
                ("USER_JOURNEY_MAP.md", "docs/product/USER_JOURNEY_MAP.md"),
            ):
                if name in prompt:
                    self.assertIn(path, prompt)
            for path in task.get("evidence_paths", []):
                self.assertTrue((root / path).exists() or path.startswith(("specs/010-", "specs/011-", "specs/012-", "specs/013-")), path)
        old_record = {"deliverables": [
            {"id": "C2", "status": "blocked", "blocker": "could not retrieve task specifications"},
            {"id": "C3", "status": "blocked", "blocker": "Calendar Provider fixture unavailable"},
            {"id": "C2-SEC008-batch", "status": "failed", "failure": "Independent review unavailable.",
             "failure_evidence": ["specs/003-dependency-provenance/tasks.md"]},
        ], "outcomes": [
            {"task": "C2-SEC008-batch", "outcome": "failed", "summary": "Independent review unavailable.",
             "evidence": ["specs/003-dependency-provenance/tasks.md"]},
        ]}
        reconcile_tasks(tasks, old_record, root)
        supervisor = Supervisor(root, BASE_CONFIG, tasks, lambda *_: Outcome(0))
        self.assertEqual(supervisor.eligible()["id"], "C3-licensed-holiday-evidence")
        failed_batch = next(task for task in tasks if task["id"] == "C2-SEC008-batch")
        self.assertEqual(failed_batch["status"], "failed")
        self.assertEqual(failed_batch["_failure_summary"], "Independent review unavailable.")
        self.assertEqual(next(task for task in tasks if task["id"] == "C3-scheduler-gated-boundary")["status"], "accepted")
        self.assertEqual(next(task for task in tasks if task["id"] == "C3-calendar-provider-fixture")["status"], "blocked")
        self.assertEqual(next(task for task in tasks if task["id"] == "C4-D7-goals-history")["status"], "pending")

    def test_persisted_acceptance_survives_only_while_current_evidence_matches(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            task = self.accepted_task("C4-D7-action-reflection")
            path = root / task["acceptance_checks"][0]["path"]
            path.parent.mkdir(parents=True)
            path.write_text("VERIFIED C4-D7-action-reflection\n", encoding="utf-8")
            previous = {"deliverables": [{
                "id": task["id"], "status": "accepted", "acceptance_evidence": [task["acceptance_checks"][0]["path"]]
            }]}
            reconcile_tasks([task], previous, root)
            self.assertEqual(task["status"], "accepted")
            path.write_text("evidence no longer matches\n", encoding="utf-8")
            reconcile_tasks([task], previous, root)
            self.assertEqual(task["status"], "pending")

    def test_stale_blocker_for_same_deliverable_recovers_to_pending(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            (root / "placeholder").write_text("baseline\n", encoding="utf-8")
            subprocess.run(["git", "add", "-A"], cwd=root, check=True)
            subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "baseline"], cwd=root, check=True)
            p = root / "docs/development/DEVELOPMENT_PLAN.md"
            p.parent.mkdir(parents=True)
            p.write_text("The provider fixture is now available.\n", encoding="utf-8")
            task = {
                "id": "C3-calendar-provider", "priority": 1, "evidence_paths": ["docs/development/DEVELOPMENT_PLAN.md"],
                "blocker_checks": [{"path": "docs/development/DEVELOPMENT_PLAN.md", "pattern": "fixture unavailable"}],
            }
            previous = {"deliverables": [{"id": task["id"], "status": "blocked", "blocker": "fixture unavailable", "blocker_evidence": ["docs/development/DEVELOPMENT_PLAN.md"]}]}
            reconcile_tasks([task], previous, root)
            self.assertEqual(task["status"], "pending")

    def test_persisted_blocker_survives_when_authoritative_evidence_still_matches(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            path = root / "docs/development/DEVELOPMENT_PLAN.md"
            path.parent.mkdir(parents=True)
            path.write_text("A safe synthetic provider fixture is unavailable.\n", encoding="utf-8")
            relative = "docs/development/DEVELOPMENT_PLAN.md"
            task = {"id": "C3-calendar-provider-fixture", "evidence_paths": [relative],
                    "blocker_checks": [{"path": relative, "pattern": "fixture is unavailable"}]}
            previous = {"deliverables": [{"id": task["id"], "status": "blocked", "blocker": "fixture is unavailable",
                                          "blocker_evidence": [relative]}]}
            reconcile_tasks([task], previous, root)
            self.assertEqual(task["status"], "blocked")

    def test_execution_failure_does_not_erase_a_current_requirement_blocker(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            path = root / "docs/development/DEVELOPMENT_PLAN.md"
            path.parent.mkdir(parents=True)
            path.write_text("Physical hardware is unavailable.\n", encoding="utf-8")
            relative = "docs/development/DEVELOPMENT_PLAN.md"
            task = {
                "id": "C2-SEC009-physical", "status": "blocked", "blocker": "Physical hardware is unavailable.",
                "blocker_evidence": [relative], "evidence_paths": [relative],
                "blocker_checks": [{"path": relative, "pattern": "Physical hardware is unavailable"}],
            }
            previous = {"deliverables": [{"id": task["id"], "status": "pending"}]}
            reconcile_tasks([task], previous, root)
            self.assertEqual(task["status"], "blocked")

    def test_blocked_work_is_distinguished_from_completed_mission(self):
        tasks = [{"id": "C2-SEC009-physical", "status": "blocked", "blocker": "hardware"}]
        supervisor = Supervisor(Path.cwd(), BASE_CONFIG, tasks, lambda *_: Outcome(0))
        self.assertEqual(supervisor.run()["stop_reason"], "blocked_work_remaining")
        tasks[0]["status"] = "accepted"
        self.assertEqual(supervisor.run()["stop_reason"], "mission_complete")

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
                "prompt = sys.stdin.read()\n"
                "assert 'evidence/synthetic.md' in prompt\n"
                "codex_home = pathlib.Path(__import__('os').environ['CODEX_HOME'])\n"
                "assert codex_home.is_relative_to(pathlib.Path.cwd())\n"
                "assert (codex_home / 'auth.json').is_symlink()\n"
                "assert (codex_home / 'config.toml').is_symlink()\n"
                "(codex_home / 'installation_id').write_text('synthetic-installation-id')\n"
                "assert '--sandbox' in args and args[args.index('--sandbox') + 1] == 'workspace-write'\n"
                "assert not any('bypass' in item or item in {'--yolo', '--approve-for-me', '--ask-for-approval'} for item in args)\n"
                "out = pathlib.Path(args[args.index('--output-last-message') + 1])\n"
                "out.write_text('SUPERVISOR-RESULT: accepted\\nSUPERVISOR-PROGRESS: verified-evidence\\nSUPERVISOR-BLOCKER:\\nSUPERVISOR-EVIDENCE: evidence/synthetic.md')\n",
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
                {"id": "synthetic", "prompt": "test", "evidence_paths": ["evidence/synthetic.md"],
                 "acceptance_checks": [{"path": "evidence/synthetic.md", "pattern": "PASS"}]}, 1, 10
            )
            self.assertEqual(outcome.returncode, 0)
            self.assertEqual(outcome.result, "accepted")
            self.assertEqual(outcome.evidence_paths, ["evidence/synthetic.md"])
            self.assertFalse((source_home / "installation_id").exists())
            self.assertFalse(any((root / "tools" / "supervisor").iterdir()))

    def test_launcher_rejects_non_write_sandbox_config(self):
        with self.assertRaises(ValueError):
            codex_executor(Path.cwd(), {"sandbox": "danger-full-access"})

    def test_resume_preserves_execution_and_elapsed_budgets(self):
        clock = FakeClock()
        calls = []

        evidence = "evidence/A.md"
        task = self.accepted_task("A")
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            (root / evidence).parent.mkdir(parents=True)
            (root / evidence).write_text("baseline\n", encoding="utf-8")
            subprocess.run(["git", "add", "-A"], cwd=root, check=True)
            subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "baseline"], cwd=root, check=True)

            def execute(task, number, timeout):
                calls.append((number, timeout))
                (root / evidence).write_text("VERIFIED A\n", encoding="utf-8")
                return Outcome(0, "accepted", "verified-evidence", evidence_paths=[evidence])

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
                root, BASE_CONFIG, [task], execute,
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
