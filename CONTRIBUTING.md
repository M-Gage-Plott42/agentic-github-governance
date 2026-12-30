# Contributing

Thanks for contributing. This repository is a template, so changes should stay
small, portable, and easy to apply in downstream repos.

## Before Opening a PR

1. Read `README.md`, `AGENTS.md`, and `docs/standards.md`.
2. Keep workflow, script, and docs changes synchronized.
3. Update `CHANGELOG.md` under `[Unreleased]` for user-visible changes.
4. Prefer SSH git remotes for push operations in non-interactive agent sessions.

## Execution Plan Requirement

Use `docs/execution-plan-template.md` when the change is non-trivial (multi-file
edits, policy changes, CI/security changes, or uncertain scope). Include the plan
in the PR description.

## Local Checks

Run the same checks expected by CI:

```bash
bash scripts/run_repo_quick_gate.sh --strict
python3 -m unittest discover -s tests -v
ruff check .
yamllint -c .yamllint.yml .
markdownlint-cli2 "**/*.md"
bash scripts/run_actionlint.sh
shellcheck scripts/*.sh
bash -n scripts/bootstrap_repo.sh
bash scripts/smoke_bootstrap_ruleset_payload.sh
```

If configured, replace `path/to/policy.json` with the repository policy.

```bash
bash scripts/run_repo_quick_gate.sh --strict --strict-boundaries --boundaries-config path/to/policy.json
```

## Pull Request Guidance

1. Keep PRs focused on one logical improvement.
2. Explain intent, risk, and rollback strategy in the PR description.
3. Include links to relevant workflow runs for CI/security changes.
4. Keep the reviewed head and tested revision explicit. Revisit evidence after changes.
5. Hold the PR for missing, failed or unexpectedly skipped checks. Follow [the review guide](docs/ai-review.md).

## Documentation Entropy Controls

When changes affect governance or automation behavior, update docs in the same PR:

1. Workflow changes: update `README.md` and `docs/standards.md`.
2. Bootstrap/script behavior changes: update `README.md`, `docs/standards.md`, and usage examples.
3. Policy or process changes: update `AGENTS.md` and/or `CONTRIBUTING.md`.
4. User-visible behavior changes: update `CHANGELOG.md`.

## CodeQL Check Rollout Policy

This template intentionally separates CodeQL rollout into two phases:

1. Keep CodeQL running but not required until the repository has at least one
   confirmed green CodeQL run after configuration changes.
2. Preview the complete policy and follow the [rollout guide](docs/governance-profiles.md). For example:

```bash
GOVERNANCE_PROFILE=team REQUIRE_CODEQL_CHECKS=1 bash scripts/generate_ruleset_payload.sh
```

This avoids locking PRs on unstable check contexts while preserving a clear
path to stricter enforcement.
