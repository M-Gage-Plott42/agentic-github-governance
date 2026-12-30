#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

for profile in solo team; do
  for flags in 00 01 10 11; do
    output="$tmp_dir/$profile-$flags.json"
    GOVERNANCE_PROFILE="$profile" RULESET_PAYLOAD_ONLY=1 RULESET_PAYLOAD_PATH="$output" \
      REQUIRE_CODEQL_CHECKS="${flags:0:1}" REQUIRE_DEPENDENCY_REVIEW="${flags:1:1}" \
      bash "$script_dir/bootstrap_repo.sh" example-owner/example-repo
    python3 - "$output" "$profile" "$flags" <<'PYTHON'
import json
import sys

_, path, profile, flags = sys.argv
with open(path, encoding="utf-8") as stream:
    payload = json.load(stream)
rules = {rule["type"]: rule["parameters"] for rule in payload["rules"]}
checks = rules["required_status_checks"]["required_status_checks"]
expected = {"ruff", "markdownlint", "yamllint", "actionlint", "shellcheck"}
if profile == "team":
    expected.add("governance")
if flags[0] == "1":
    expected.update(("Analyze (python)", "Analyze (actions)"))
if flags[1] == "1":
    expected.add("dependency-review")
if len(checks) != len(expected) or {c["context"] for c in checks} != expected:
    raise SystemExit(f"Wrong check contexts for {profile} {flags}")
if bool(payload["bypass_actors"]) != (profile == "solo"):
    raise SystemExit(f"Unexpected bypass policy for {profile}")
PYTHON
  done
done
echo "All eight offline ruleset payloads passed."
