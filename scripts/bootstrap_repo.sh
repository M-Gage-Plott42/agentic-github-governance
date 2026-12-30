#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: GOVERNANCE_PROFILE=solo|team $0 <owner/repo>"
  echo "Team mode requires RULESET_PAYLOAD_ONLY=1."
  echo "Optional: REQUIRE_CODEQL_CHECKS=1 to require CodeQL checks after first green run."
  echo "Optional: REQUIRE_DEPENDENCY_REVIEW=1 to require dependency review when supported."
  echo "Optional: RULESET_PAYLOAD_ONLY=1 to render ruleset payload JSON and exit."
  exit 1
fi

REPO="$1"
REQUIRE_CODEQL_CHECKS="${REQUIRE_CODEQL_CHECKS-0}"
REQUIRE_DEPENDENCY_REVIEW="${REQUIRE_DEPENDENCY_REVIEW-0}"
RULESET_PAYLOAD_ONLY="${RULESET_PAYLOAD_ONLY-0}"
case "${GOVERNANCE_PROFILE-}:$RULESET_PAYLOAD_ONLY" in
  solo:0|solo:1|team:1) ;;
  team:0) echo "Team settings are render-only. Set RULESET_PAYLOAD_ONLY=1." >&2; exit 2 ;;
  *) echo "Choose GOVERNANCE_PROFILE=solo or team and a 0/1 payload flag." >&2; exit 2 ;;
esac
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
payload_tmp="$(mktemp)"
trap 'rm -f "$payload_tmp"' EXIT

if REQUIRE_CODEQL_CHECKS="${REQUIRE_CODEQL_CHECKS}" \
  REQUIRE_DEPENDENCY_REVIEW="${REQUIRE_DEPENDENCY_REVIEW}" \
  bash "$SCRIPT_DIR/generate_ruleset_payload.sh" > "$payload_tmp"; then
  :
else
  echo "Failed to generate ruleset payload." >&2
  exit 1
fi

if [[ "${RULESET_PAYLOAD_ONLY}" == "1" ]]; then
  if [[ -n "${RULESET_PAYLOAD_PATH:-}" ]]; then
    cat "$payload_tmp" > "$RULESET_PAYLOAD_PATH"
  else
    cat "$payload_tmp"
  fi
  exit 0
fi

visibility="$(gh api "repos/$REPO" --jq '.visibility')"
if [[ "$visibility" != public ]]; then
  echo "Live bootstrap targets public solo templates only. Render and review settings separately." >&2
  exit 2
fi

echo "Applying repo settings to ${REPO}..."
gh repo edit "${REPO}" \
  --enable-wiki=false \
  --enable-projects=false \
  --enable-auto-merge \
  --delete-branch-on-merge \
  --template

gh api -X PUT "repos/${REPO}/vulnerability-alerts" \
  -H 'Accept: application/vnd.github+json' >/dev/null

gh api -X PUT "repos/${REPO}/private-vulnerability-reporting" \
  -H 'Accept: application/vnd.github+json' >/dev/null

gh api -X PATCH "repos/${REPO}" \
  -H 'Accept: application/vnd.github+json' \
  -f 'security_and_analysis[dependabot_security_updates][status]=enabled' >/dev/null

# This template uses advanced CodeQL configuration from
# .github/workflows/codeql.yml. Default setup and advanced setup cannot both
# upload CodeQL SARIF for the same repository, so ensure default setup is off.
if gh api -X PATCH "repos/${REPO}/code-scanning/default-setup" \
  -H 'Accept: application/vnd.github+json' \
  -f state=not-configured >/dev/null 2>&1; then
  echo "Disabled CodeQL default setup (advanced workflow mode)."
else
  echo "Warning: Unable to disable CodeQL default setup via API." >&2
  echo "         Disable it manually in Security -> Code scanning to avoid conflicts." >&2
fi

legacy_dynamic_codeql_ids="$(gh api "repos/${REPO}/actions/workflows" --jq '.workflows[] | select(.path=="dynamic/github-code-scanning/codeql") | .id')"
if [[ -n "${legacy_dynamic_codeql_ids}" ]]; then
  echo "Found legacy dynamic CodeQL workflow entries. Attempting cleanup..."
  while IFS= read -r workflow_id; do
    [[ -z "${workflow_id}" ]] && continue
    if gh workflow disable -R "${REPO}" "${workflow_id}" >/dev/null 2>&1; then
      echo "Disabled legacy dynamic CodeQL workflow ${workflow_id}."
    else
      echo "Warning: Unable to disable legacy dynamic CodeQL workflow ${workflow_id} via API." >&2
      echo "         Disable it manually in Security -> Code scanning settings." >&2
    fi
  done <<< "${legacy_dynamic_codeql_ids}"
fi

echo "Creating/refreshing default-branch ruleset..."

existing_id="$(gh api "repos/${REPO}/rulesets" --jq '.[] | select(.name=="main-pr-required-checks") | .id')"
if [[ "${REQUIRE_CODEQL_CHECKS}" == "1" ]]; then
  echo "Including CodeQL checks in required status checks."
else
  echo "Skipping CodeQL required checks. Set REQUIRE_CODEQL_CHECKS=1 after one green CodeQL run."
fi

if [[ "${REQUIRE_DEPENDENCY_REVIEW}" == "1" ]]; then
  echo "Including dependency review in required status checks."
else
  echo "Skipping dependency review required check. Set REQUIRE_DEPENDENCY_REVIEW=1 when the repo supports dependency review."
fi

if [[ -n "${existing_id}" ]]; then
  gh api -X PUT "repos/${REPO}/rulesets/${existing_id}" --input "$payload_tmp" >/dev/null
  echo "Updated ruleset ${existing_id}."
else
  gh api -X POST "repos/${REPO}/rulesets" --input "$payload_tmp" >/dev/null
  echo "Created ruleset main-pr-required-checks."
fi

echo "Done."
