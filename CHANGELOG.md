# Changelog

All notable changes to this repository are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Added explicit solo and team ruleset profiles, an offline test workflow,
  a revision-specific PR template and a verification guide with worked tests.
- Added shared `scripts/install_actionlint.sh` and `scripts/run_actionlint.sh`
  helpers so CI and local pre-commit use the same verified `actionlint`
  release binary.
- Added `CLAUDE.md` as a thin shim that imports `AGENTS.md` for Claude Code.
- Added repository-level `AGENTS.md` for live Codex collaboration rules.
- Added `docs/AGENTS.example.md` as a downstream template.
- Added `docs/execution-plan-template.md` for structured non-trivial task planning.
- Added Actions lint workflow (`actionlint`).
- Added shell lint workflow (`shellcheck`).
- Added `CONTRIBUTING.md` and `.github/CODEOWNERS`.
- Added `scripts/generate_ruleset_payload.sh` for reusable ruleset JSON generation.
- Added `scripts/smoke_bootstrap_ruleset_payload.sh` for payload smoke testing.
- Added `scripts/run_repo_quick_gate.sh` as a one-command local guardrail.
- Added `scripts/check_storage_boundaries.py` for optional storage boundary audits.
- Added optional operations pattern guidance (`docs/operations-patterns.md`).
- Added optional host profile, storage boundary, and run manifest example policies.
- Added active-focus and ADR example scaffolding (`docs/active/*`, `docs/adr/*`).
- Added dependency review workflow (`.github/workflows/dependency-review.yml`)
  and config file (`.github/dependency-review-config.yml`).

### Changed

- Breaking change. Select `GOVERNANCE_PROFILE` before generating policy.
  Live bootstrap is limited to public solo templates. Team mode is preview only.
- Gave disabled dependency scans a distinct check name. Added strict local
  checks and explicit partial results. Strict storage audits require an
  explicit policy path. Git failures stop the audit. Strict pre-commit
  verification rejects a nonempty `SKIP` override.
- Linked to the CodeQL workflow for current pins to avoid stale version copies.
- Updated Python and YAML lint to the verified `actions/setup-python`
  `v7.1.0` release commit; both workflows retain Python 3.12.
- Updated both CodeQL action pins from `v4.38.2` to the verified `v4.38.3`
  release commit and synchronized the current template documentation.
- Removed the empty `pip` Dependabot entry: this template has no Python
  dependency manifest, and the updater failed with `No files found in /`.
  GitHub Actions updates and dependency review remain enabled.
- Updated both CodeQL action pins to the verified `v4.38.0` release commit.
- Updated every `actions/checkout` workflow pin to the verified `v7.0.1`
  release commit.
- Updated both CodeQL workflow action pins to the verified `v4.37.6` release
  commit.
- Pinned the Python lint workflow to Ruff 0.15.1 so CI matches pre-commit and
  does not silently adopt a new lint contract.
- Renamed the template identity toward agentic GitHub governance while keeping
  tool-specific guidance explicit.
- Updated the Actions lint workflow and pre-commit hook to use `actionlint`
  `v1.7.12` from the verified upstream release binary instead of divergent
  local and CI install paths.
- Updated CodeQL workflow to use explicit `build-mode: none` for Python and
  GitHub Actions in advanced setup.
- Pinned `github/codeql-action` workflow references to full commit SHAs.
- Added workflow-level concurrency to required-check workflows so superseded
  runs are canceled on active refs.
- Added `merge_group` triggers to required-check workflows for merge-queue
  compatibility.
- Updated bootstrap automation to disable CodeQL default setup when applying
  this template, preventing advanced/default setup conflicts.
- Updated bootstrap ruleset payload to require `actionlint` and `shellcheck`.
- Updated bootstrap/ruleset generation to support opt-in required dependency
  review via `REQUIRE_DEPENDENCY_REVIEW=1`.
- Added optional CodeQL-required-check rollout via
  `REQUIRE_CODEQL_CHECKS=1` after first green CodeQL run.
- Updated bootstrap to support `RULESET_PAYLOAD_ONLY=1` for payload-only runs.
- Updated bootstrap to attempt cleanup of legacy dynamic CodeQL workflow entries
  with manual UI fallback messaging if API disable is rejected.
- Updated pre-commit hooks to include `actionlint` and `shellcheck` parity checks.
- Added a "Use This Template In 60 Seconds" section to README with a first-action
  setup path and topic guidance.
- Added harness-engineering guidance across README, AGENTS, standards, and
  contributing docs.
- Updated README and standards docs to document AGENTS pattern and CodeQL mode.
- Updated README and standards docs with current Actions SHA-pinning guidance
  and dependency review support matrix.
- Enabled repository-level Actions SHA pinning for the live template repo while
  keeping bootstrap automation docs-only for that setting.
- Updated AGENTS/CONTRIBUTING guidance with setup-trigger and quick-gate usage.
- Added SSH-first git transport guidance for Codex/headless push workflows.
- Expanded optional operations guidance with reusable workflow recommendations
  for multi-repo estates.
- Updated pinned CodeQL action references to v4.37.0 and markdownlint action
  reference to v24.0.0, and grouped future `github/codeql-action/*` Dependabot
  updates into one pull request.
- Retired the blanket Dependabot Actions auto-merge workflow so dependency
  updates remain review-gated.
- Recorded pull request #26 as a policy-control exception: its legitimate,
  green grouped CodeQL update auto-merged without review. The update is retained
  while the automatic merge control is removed.

## [0.1.0] - 2026-02-16

### Added

- Initial template baseline for Codex + GitHub best practices.
- CI workflows for Python, Markdown, YAML, and CodeQL scanning.
- Dependabot updates and Actions-only Dependabot auto-merge workflow.
- Pre-commit configuration for local lint parity.
- Security policy, standards guide, and bootstrap automation script.
