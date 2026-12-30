"""Regression tests for offline policy rendering. Never contact a GitHub host."""

import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from unittest.mock import patch

from scripts import check_storage_boundaries as boundaries

ROOT = Path(__file__).resolve().parents[1]


class PolicyTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.temp = Path(temp.name)
        # An isolated tool path cannot inherit a user's pre-commit hooks or gh.
        for name in ("bash", "dirname", "mktemp", "rm", "git", "python3", "cat"):
            (self.temp / name).symlink_to(shutil.which(name))
        self.output = self.temp / "policy.json"
        # Keep local .venv tools and real repositories out of the fixture.
        self.checkout = self.temp / "fixture"
        shutil.copytree(ROOT / "scripts", self.checkout / "scripts")
        subprocess.run(["git", "init", "-q", str(self.checkout)], check=True)

    def script(self, script, *args, **env):
        return subprocess.run(
            ["bash", f"scripts/{script}.sh", *args],
            capture_output=True,
            text=True,
            cwd=self.checkout,
            env={
                "PATH": str(self.temp),
                "RULESET_PAYLOAD_PATH": str(self.output),
                **env,
            },
            timeout=20,
        )

    def payload(self, profile, **flags):
        result = self.script(
            "bootstrap_repo",
            "example/fixture",
            RULESET_PAYLOAD_ONLY="1",
            GOVERNANCE_PROFILE=profile,
            **flags,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        return json.loads(self.output.read_text())

    def test_team_requires_new_independent_review(self):
        payload = self.payload("team")
        self.assertEqual(payload["bypass_actors"], [])
        rules = {r["type"]: r["parameters"] for r in payload["rules"]}
        pr = rules["pull_request"]
        self.assertGreaterEqual(pr["required_approving_review_count"], 1)
        for flag in (
            "require_code_owner_review",
            "dismiss_stale_reviews_on_push",
            "require_last_push_approval",
            "required_review_thread_resolution",
        ):
            self.assertIs(pr[flag], True)
        required = rules["required_status_checks"]
        self.assertIs(required["strict_required_status_checks_policy"], True)
        self.assertIn(
            "governance", {c["context"] for c in required["required_status_checks"]}
        )

    def test_solo_preserves_explicit_bypass(self):
        p = self.payload("solo")
        self.assertEqual(p["bypass_actors"][0]["bypass_mode"], "always")
        self.assertEqual(
            p["rules"][0]["parameters"]["required_approving_review_count"], 0
        )
        self.assertNotEqual(p["name"], self.payload("team")["name"])

    def test_unknown_profile_or_flags_cannot_downgrade(self):
        for flags in (
            {},
            {"GOVERNANCE_PROFILE": "tem"},
            {"GOVERNANCE_PROFILE": "team", "REQUIRE_CODEQL_CHECKS": ""},
            {"GOVERNANCE_PROFILE": "solo", "REQUIRE_DEPENDENCY_REVIEW": ""},
            {"GOVERNANCE_PROFILE": "team", "REQUIRE_CODEQL_CHECKS": "yes"},
            {"GOVERNANCE_PROFILE": "solo", "REQUIRE_DEPENDENCY_REVIEW": "2"},
        ):
            r = self.script("generate_ruleset_payload", **flags)
            self.assertNotEqual(r.returncode, 0)
            self.assertEqual(r.stdout, "")

    def test_team_bootstrap_is_render_only(self):
        r = self.script("bootstrap_repo", "example/fixture", GOVERNANCE_PROFILE="team")
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("render", r.stderr.lower())
        self.assertFalse(self.output.exists())

    def test_optional_checks_are_independent(self):
        for code, dep in (("0", "0"), ("1", "0"), ("0", "1"), ("1", "1")):
            p = self.payload(
                "team", REQUIRE_CODEQL_CHECKS=code, REQUIRE_DEPENDENCY_REVIEW=dep
            )
            checks = p["rules"][1]["parameters"]["required_status_checks"]
            names = {c["context"] for c in checks}
            self.assertEqual(len(names), len(checks))
            self.assertEqual("dependency-review" in names, dep == "1")
            self.assertNotIn("dependency-review-disabled", names)
            for lang in ("python", "actions"):
                self.assertEqual(f"Analyze ({lang})" in names, code == "1")

    def test_diagnostic_mode_never_claims_full_success_when_missing_tools(self):
        r = self.script("run_repo_quick_gate")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("PARTIAL", r.stdout)
        self.assertNotIn("[quick-gate] OK", r.stdout)

    def test_strict_mode_requires_pre_commit(self):
        r = self.script("run_repo_quick_gate", "--strict")
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("pre-commit", r.stderr)

    def test_strict_boundaries_cannot_silently_skip_audit(self):
        r = self.script(
            "run_repo_quick_gate",
            "--strict-boundaries",
            "--boundaries-config",
            str(self.temp / "missing.json"),
        )
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("Config not found", r.stderr)

    def test_strict_boundary_mode_requires_an_explicit_policy(self):
        for flags in (("--strict-boundaries",), ("--strict", "--with-boundaries")):
            r = self.script("run_repo_quick_gate", *flags)
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("--boundaries-config", r.stderr)

    def test_standalone_strict_audit_does_not_default_to_the_example(self):
        sample = self.checkout / "docs/policies/storage_boundaries.example.json"
        sample.parent.mkdir(parents=True)
        sample.write_text(json.dumps({"local_only": [], "tracked": ["src/"]}))

        def check(*args):
            return subprocess.run(
                ["python3", "scripts/check_storage_boundaries.py", *args],
                cwd=self.checkout,
                capture_output=True,
                text=True,
                timeout=10,
            )

        advisory = check()
        self.assertEqual(advisory.returncode, 0, advisory.stderr)
        strict = check("--strict")
        self.assertEqual(strict.returncode, 2, strict.stdout)
        self.assertIn("--config", strict.stderr)
        explicit = check("--strict", "--config", str(sample))
        self.assertEqual(explicit.returncode, 0, explicit.stderr)

    def test_tracked_local_file_fails_even_if_later_ignored(self):
        policy = self.checkout / "policy.json"
        policy.write_text(json.dumps({"local_only": ["scratch/"], "tracked": ["src/"]}))
        (self.checkout / "scratch").mkdir()
        (self.checkout / "scratch" / "example").write_text("synthetic")
        (self.checkout / ".gitignore").write_text("scratch/\n")
        flags = ("--strict-boundaries", "--boundaries-config", "policy.json")
        before = self.script("run_repo_quick_gate", *flags)
        self.assertEqual(before.returncode, 0, before.stderr)
        self.assertIn("Storage boundary audit passed", before.stdout)
        subprocess.run(
            ["git", "add", "-f", "scratch/example"], cwd=self.checkout, check=True
        )
        after = self.script("run_repo_quick_gate", *flags)
        self.assertNotEqual(after.returncode, 0)
        self.assertIn("has tracked files", after.stdout)

    def test_strict_mode_rejects_hook_omissions(self):
        r = self.script("run_repo_quick_gate", "--strict", SKIP="ruff")
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("SKIP", r.stderr)

    def test_git_errors_are_not_empty_results(self):
        for fn in (boundaries._is_ignored, boundaries._tracked_entries):
            with patch.object(
                boundaries,
                "_run_git",
                return_value=subprocess.CompletedProcess(
                    ["git"], 128, "", "git failed"
                ),
            ):
                with self.assertRaises(RuntimeError):
                    fn(ROOT, "somewhere/")


if __name__ == "__main__":
    unittest.main()
