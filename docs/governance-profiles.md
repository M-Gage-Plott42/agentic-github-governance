# Select a ruleset profile

## Migration from implicit solo settings

The generator and bootstrap require an explicit `GOVERNANCE_PROFILE`.
Existing installations keep their settings until an administrator changes
them. Nothing here modifies a host on checkout. Test in a disposable
repository before enforcing changes. Review inherited rules and save the
current settings for rollback.

| Setting | `solo` | `team` |
| --- | --- | --- |
| Ruleset name | `main-pr-required-checks` | `team-pr-required-checks` |
| Bypass | Repository administrator, always | None in the generated ruleset |
| Approvals | Zero | At least one, code-owner review and approval of the last reviewable push |
| Dismiss stale approvals | No | Yes |
| Require resolved conversations and up-to-date checks | Yes | Yes |
| Checks | Five lint jobs | Same five plus `governance` |
| Live automation | Public solo bootstrap only | Render only, review with the administrator |

Both profiles can add CodeQL and dependency review. A sole maintainer
cannot supply an independent approval on their own PR. Team adopters need
eligible reviewers with write access. A profile describes a proposed
ruleset. It cannot establish regulatory compliance, detect every change to
a workflow or grant the authority to process a dataset.

## Preview offline

```bash
GOVERNANCE_PROFILE=solo bash scripts/generate_ruleset_payload.sh
GOVERNANCE_PROFILE=team REQUIRE_CODEQL_CHECKS=1 REQUIRE_DEPENDENCY_REVIEW=1 \
  bash scripts/generate_ruleset_payload.sh
bash scripts/smoke_bootstrap_ruleset_payload.sh
python3 -m unittest discover -s tests -v
```

For a bootstrap preview set `RULESET_PAYLOAD_ONLY=1` and optionally
`RULESET_PAYLOAD_PATH` to a new file in a trusted directory. Otherwise
preview JSON goes to standard output. Choose required checks deliberately
on each invocation. Omitted optional flags mean zero, including on updates.
Do not replace an existing policy without comparing the complete payload.

## Activate through the repository owner

1. Confirm host and plan support. Adjust workflow branch filters if the
   default branch differs from `main`. Replace the template
   [CODEOWNERS](../.github/CODEOWNERS) entries with eligible owners. Cover
   tests, workflow files, instruction files, scripts, dependency configuration
   and CODEOWNERS itself. Verify actual review requests.
2. Run a representative PR first. Check the exact job names and outcomes.
   If using a merge queue, exercise a merge group too. Confirm the source
   application for each required check. The generated contexts name checks
   only. Bind the expected App in host settings where supported.
3. For private or internal repositories, verify dependency-review entitlement
   and set `ENABLE_DEPENDENCY_REVIEW=true` or `1` before requiring the scan.
   The disabled matrix entry uses a distinct name. Never require
   `dependency-review-disabled`. If the real scan is required but disabled,
   it should remain missing and block merging. Restore the scan and rerun.
4. Have an administrator review and apply the team policy through the
   host's ruleset settings. Keep existing protections until the replacement
   is verified. Check effective bypass privileges and org-level controls.
   Use a trial PR to confirm that an unapproved push, invalidated review
   or required failure blocks merge. Keep the trusted evaluator outside
   the candidate's control.
5. Record the policy version, observed check sources and reviewer. If rollout
   fails, have the administrator restore the reviewed prior settings and
   confirm enforcement. Reverting a file does not revert live settings.

The [public solo bootstrap](../scripts/bootstrap_repo.sh) also changes
repository features, template status, auto-merge availability, branch cleanup,
alerts and CodeQL setup. Its live mode is unsuitable for shared destinations.
Only invoke it with explicit authorization and after reviewing the full script.

See [GitHub rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)
and [required checks](https://docs.github.com/en/pull-requests/how-tos/merge-and-close-pull-requests/troubleshooting-required-status-checks).
