#!/usr/bin/env bash
set -euo pipefail

REQUIRE_CODEQL_CHECKS="${REQUIRE_CODEQL_CHECKS-0}"
REQUIRE_DEPENDENCY_REVIEW="${REQUIRE_DEPENDENCY_REVIEW-0}"

case "${GOVERNANCE_PROFILE-}" in
  solo)
    name=main-pr-required-checks
    bypass='[{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}]'
    approvals=0
    independent=false
    ;;
  team)
    name=team-pr-required-checks
    bypass='[]'
    approvals=1
    independent=true
    ;;
  *)
    echo "Select GOVERNANCE_PROFILE=solo or team explicitly." >&2
    exit 2
    ;;
esac

for toggle in "$REQUIRE_CODEQL_CHECKS" "$REQUIRE_DEPENDENCY_REVIEW"; do
  if [[ "$toggle" != 0 && "$toggle" != 1 ]]; then
    echo "Required-check flags must be 0 or 1." >&2
    exit 2
  fi
done

required_checks=(
  "ruff"
  "markdownlint"
  "yamllint"
  "actionlint"
  "shellcheck"
)

if [[ "$GOVERNANCE_PROFILE" == team ]]; then
  required_checks+=("governance")
fi

if [[ "${REQUIRE_DEPENDENCY_REVIEW}" == "1" ]]; then
  required_checks+=(
    "dependency-review"
  )
fi

if [[ "${REQUIRE_CODEQL_CHECKS}" == "1" ]]; then
  required_checks+=(
    "Analyze (python)"
    "Analyze (actions)"
  )
fi

required_checks_json=""
for context in "${required_checks[@]}"; do
  if [[ -n "${required_checks_json}" ]]; then
    required_checks_json+=$',\n'
  fi
  required_checks_json+="          {\"context\": \"${context}\"}"
done

cat <<JSON
{
  "name": "$name",
  "target": "branch",
  "enforcement": "active",
  "bypass_actors": $bypass,
  "conditions": {
    "ref_name": {
      "include": [
        "~DEFAULT_BRANCH"
      ],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": $approvals,
        "dismiss_stale_reviews_on_push": $independent,
        "required_reviewers": [],
        "require_code_owner_review": $independent,
        "require_last_push_approval": $independent,
        "required_review_thread_resolution": true,
        "allowed_merge_methods": [
          "merge",
          "squash",
          "rebase"
        ]
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict_required_status_checks_policy": true,
        "do_not_enforce_on_create": false,
        "required_status_checks": [
${required_checks_json}
        ]
      }
    }
  ]
}
JSON
