# agentic-github-governance

[![License](https://img.shields.io/github/license/M-Gage-Plott42/agentic-github-governance?label=License)](LICENSE)
[![ruff](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-python.yml/badge.svg?branch=main)](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-python.yml)
[![markdownlint](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-markdown.yml/badge.svg?branch=main)](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-markdown.yml)
[![yamllint](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-yaml.yml/badge.svg?branch=main)](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-yaml.yml)
[![actionlint](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-actions.yml/badge.svg?branch=main)](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-actions.yml)
[![shellcheck](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-shell.yml/badge.svg?branch=main)](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/lint-shell.yml)
[![CodeQL](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/codeql.yml/badge.svg?branch=main)](https://github.com/M-Gage-Plott42/agentic-github-governance/actions/workflows/codeql.yml)

Opinionated template for AI-assisted development repositories using agentic
GitHub governance defaults:

- predictable CI and lint checks,
- dependency hygiene with Dependabot,
- security defaults and vulnerability reporting,
- explicit solo and team review profiles,
- [AI-assisted review](docs/ai-review.md) with reproducible failure examples,
- cross-agent instruction pattern with `AGENTS.md`, `CLAUDE.md`, and an
  illustrative AGENTS template.

## Harness Engineering Model

This template treats repository docs as an operating harness for both humans and
agents:

- `AGENTS.md` defines local execution behavior and escalation rules.
- `docs/standards.md` defines governance, CI, and quality baselines.
- `docs/execution-plan-template.md` is the default plan format for non-trivial changes.

## Start with the right review policy

1. Click **Use this template** on GitHub to create your new repository.
1. Set your repository name/description and confirm default branch is `main`.
1. Replace the template owner in `.github/CODEOWNERS` and check the destination's reporting channel and automation permissions.
1. [Compare solo and team profiles](docs/governance-profiles.md). Preview without contacting GitHub.

   ```bash
   GOVERNANCE_PROFILE=team bash scripts/generate_ruleset_payload.sh
   python3 -m unittest discover -s tests -v
   ```

1. For a public project, optionally set discovery topics.

   ```bash
   gh repo edit <owner>/<repo> \
     --add-topic github-actions \
     --add-topic codeql \
     --add-topic dependabot \
     --add-topic pre-commit \
     --add-topic repo-template \
     --add-topic governance
   ```

## Included Files

- `docs/ai-review.md` and `docs/governance-profiles.md`
- `.github/workflows/governance.yml` and `tests/`
- `.github/pull_request_template.md`
- `.github/dependabot.yml`
- `.github/workflows/lint-python.yml`
- `.github/workflows/lint-markdown.yml`
- `.github/workflows/lint-yaml.yml`
- `.github/workflows/lint-actions.yml`
- `.github/workflows/lint-shell.yml`
- `.github/workflows/codeql.yml`
- `.github/workflows/dependency-review.yml`
- `.github/dependency-review-config.yml`
- `.github/CODEOWNERS`
- `.pre-commit-config.yaml`
- `.markdownlint.yaml`
- `.yamllint.yml`
- `AGENTS.md`
- `CLAUDE.md`
- `CONTRIBUTING.md`
- `scripts/install_actionlint.sh`
- `scripts/run_actionlint.sh`
- `scripts/generate_ruleset_payload.sh`
- `scripts/smoke_bootstrap_ruleset_payload.sh`
- `scripts/run_repo_quick_gate.sh`
- `scripts/check_storage_boundaries.py`
- `docs/execution-plan-template.md`
- `docs/operations-patterns.md`
- `docs/active/current_focus.example.md`
- `docs/adr/README.md`
- `docs/policies/host_profiles.example.json`
- `docs/policies/storage_boundaries.example.json`
- `docs/policies/run_manifest.example.json`
- `src/template_sanity.py`
- `CHANGELOG.md`
- `SECURITY.md`
- `docs/AGENTS.example.md`
- `docs/standards.md`
- `scripts/bootstrap_repo.sh`

## Quickstart

```bash
git clone git@github.com:M-Gage-Plott42/agentic-github-governance.git
cd agentic-github-governance
python3 -m venv .venv
source .venv/bin/activate
pip install pre-commit ruff yamllint
pre-commit install
pre-commit run --all-files
bash scripts/run_repo_quick_gate.sh
```

## Quick Local Gate

Use one command before push:

```bash
bash scripts/run_repo_quick_gate.sh
```

Use `--strict` to require pre-commit with no `SKIP` list. The default diagnostic mode reports
`PARTIAL` when the tool is absent or the boundary audit is advisory.
Strict boundary mode enables that audit even without `--with-boundaries`.
Strict audits require an explicit policy path. Supply the actual file for your checkout. This checks Git ignore and
tracking state, with no control over file reads or network traffic.

```bash
bash scripts/run_repo_quick_gate.sh --strict --strict-boundaries --boundaries-config path/to/policy.json
```

## Workflow Hardening Defaults

Required-check workflows in this template are hardened to be portable and
predictable:

- action references are pinned to full commit SHAs,
- the live template uses the verified `actions/checkout` `v7.0.1` release
  commit across its required-check workflows,
- both CodeQL steps use the same full commit in the
  [CodeQL workflow](.github/workflows/codeql.yml), the authoritative version record,
- Python and YAML lint use the verified `actions/setup-python` `v7.1.0`
  release commit with Python 3.12,
- Python lint installs Ruff 0.15.1 to match the pinned pre-commit hook; update
  both surfaces together when adopting a newer lint contract,
- Dependabot groups `github/codeql-action/*` updates so CodeQL workflow steps
  advance together in one pull request,
- Dependabot monitors GitHub Actions in this template; downstream repositories
  should add a `pip` entry when they introduce a Python dependency manifest,
- Dependabot pull requests remain review-gated; no blanket workflow queues
  them for automatic merge,
- workflow-level concurrency cancels superseded runs on the same ref,
- `merge_group` triggers are included so merge queue can reuse the same
  required checks without missing status reports.

## Actions SHA Pinning Setting

As of `2026-04-12`, this repository's Actions permissions audit returns
`sha_pinning_required=true`.

Audit a repository setting read-only with:

```bash
gh api repos/<owner>/<repo>/actions/permissions
```

Enable the setting manually in the GitHub UI:

- `Settings -> Actions -> General -> Require actions to be pinned to a full-length commit SHA`

Or via the Actions permissions API:

- `PATCH /repos/{owner}/{repo}/actions/permissions`

This template does not automate that API call in `scripts/bootstrap_repo.sh`
yet, because the same endpoint also controls `allowed_actions`, which is a
broader policy decision than simply flipping SHA enforcement. The live template
repository now enforces the setting directly at the repository level.

## Git Transport For Agent Sessions

Prefer SSH remotes for push operations from non-interactive agent shells. HTTPS
pushes can fail on credential prompts in headless environments.

Use:

```bash
git remote set-url origin git@github.com:<owner>/<repo>.git
gh auth setup-git
```

Check:

```bash
git remote -v
```

## Bootstrap a public solo template

**Migration.** Explicitly select `GOVERNANCE_PROFILE=solo` or `team`.
Only public solo repositories support live bootstrap. Team mode is render-only
and requires independent approval, code-owner review and no configured bypass.
[Review the rollout and rollback guide](docs/governance-profiles.md) first.

```bash
GOVERNANCE_PROFILE=solo RULESET_PAYLOAD_ONLY=1 bash scripts/bootstrap_repo.sh owner/repo
```

Omitting `RULESET_PAYLOAD_ONLY=1` applies repository settings, enables template
and auto-merge features, and installs a ruleset with administrator bypass
and zero required approvals. Only apply after explicit owner authorization.
Each application replaces the named ruleset. Include all optional flags
you intend to keep.

For CodeQL, this template uses the advanced workflow in `.github/workflows/codeql.yml`, and bootstrap disables GitHub's CodeQL default setup to prevent SARIF upload conflicts.

If a legacy dynamic CodeQL workflow entry remains listed in Actions metadata, bootstrap attempts cleanup and prints a manual UI fallback if the GitHub API refuses the disable operation.

CodeQL required-check rollout is intentionally two-phase. After one confirmed green CodeQL run, enforce CodeQL checks in branch rulesets with:

```bash
GOVERNANCE_PROFILE=solo REQUIRE_CODEQL_CHECKS=1 bash scripts/bootstrap_repo.sh owner/repo
```

## Dependency Review (Optional, Gated)

This template includes a dependency review workflow plus
`.github/dependency-review-config.yml`, but keeps required-check enforcement
opt-in.

Support matrix:

- public repositories: supported by default;
- private repositories: supported only with GitHub Code Security or GitHub
  Advanced Security.

Default behavior:

- public repositories run dependency review automatically on pull requests;
- private repositories without `ENABLE_DEPENDENCY_REVIEW=true` (or `1`)
  emit a separate `dependency-review-disabled` check. This cannot satisfy a
  requirement named `dependency-review`. Confirm entitlement and test the real
  job before requiring it. Never require the disabled name.

Make dependency review required in branch rulesets only when the repository is
ready. This example previews the team policy:

```bash
GOVERNANCE_PROFILE=team REQUIRE_DEPENDENCY_REVIEW=1 bash scripts/generate_ruleset_payload.sh
```

Ruleset payload smoke test:

```bash
bash scripts/smoke_bootstrap_ruleset_payload.sh
```

## AGENTS.md Pattern

- `AGENTS.md` is the live operational contract for this template repository.
- `CLAUDE.md` imports `AGENTS.md` with Claude-specific notes kept below the
  import.
- `docs/AGENTS.example.md` is a reusable starting template for downstream repositories.

## Optional Operational Patterns

The template now includes portable patterns for:

- event-triggered setup checks,
- machine-readable host profiles,
- manifest-first run provenance,
- storage boundary audits,
- active-doc contraction with ADR memory,
- reusable workflows with `workflow_call` for multi-repo estates.

See `docs/operations-patterns.md`.
