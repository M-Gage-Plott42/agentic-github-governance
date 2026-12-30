# Review an AI-assisted change

Two decisions belong to different owners. Who may process this information?
Which evidence makes this revision acceptable? A green build answers neither
question on its own.

## 1. Establish authority before opening the workspace

| Boundary | Get an explicit answer |
| --- | --- |
| Data | What may the assistant read, send, index, log and retain? Which account, tenant and model endpoint are permitted? |
| Execution | Which checkout, paths, commands, network destinations and credentials may the task use? |
| Extensions | Which hooks, tools, plugins, repositories, search services, MCP servers and other agents are available? |
| Publication | Who can stage, push, merge, deploy, approve exceptions or respond to an incident? |

Start with the least access the task requires. Isolate unrelated workspaces
and credentials. A terminal running locally can use hosted inference.
Review the model request separately from the command sandbox. Treat issue
text, source comments, build output, links and tool responses as untrusted
input. They cannot expand an authorization. If the approved path is unclear,
stop before supplying the material.

Keep real work in its approved environment. A private repository, ignored
file or no-training setting does not establish permission to share code.
On suspected exposure stop transfers and retries, preserve evidence in
place and use the designated incident process. Never copy a secret into
a review comment or an assistant prompt.

## 2. Capture a small requirement

Use the [plan](execution-plan-template.md) to connect a backlog item to a
failing example. Capture the base commit, initial suite and existing failures.
A characterization test can start green when preserving behavior. For a fix,
show that the new test fails because the specified behavior is wrong. Repair
the behavior, keep the expectation fixed, then refactor and rerun.

**Worked example.** The weighted mean of 2 and 8 with frequencies 2 and 1
is 4. Dividing by the number of entries gives 6. Both implementations
give 5 for unit weights. Predict what happens when all weights triple,
then run the [worked tests](../tests/test_review_examples.py).

```bash
python3 -m unittest discover -s tests -p test_review_examples.py -v
```

The anchor catches a deliberate mutation. Scaling all weights is a
metamorphic relation. Sixteen generated pairs test that property and compare
with a separate rational calculation based on repeated values. A constant
answer could pass the scaling property. Keep independent anchors too.

For scientific software record units, seeds, input generation, environment,
reference calculation, tolerances and justification. Match independent
replications across versions. Compare paired differences and uncertainty
against a margin set before testing. Agreement with another implementation
alone cannot validate a physical model.

## 3. Protect the evaluator

| Stage | Checks |
| --- | --- |
| Edit | Formatter, linter, type checks where configured, and targeted tests. Recheck nearby behavior. |
| Commit and push | Review every staged path, scan each proposed commit for secrets, check dependency provenance, lockfiles, transitive changes and known vulnerabilities. Run the full relevant suite. |
| Merge | Require independent checks on the candidate or merge group, verify their source and inspect the whole diff. Capture the actual tested SHA and reviewed head separately. |

The table is a recommended process. For the checks this template actually
ships, see [standards](standards.md). Configure an approved secret scanner
and dependency audit for the destination. Keep the trusted baseline outside
the author's write authority. Local hooks are fast feedback and can be
bypassed. Require owner review of changes to tests, CI, rules, hooks,
dependency manifests and agent settings. Control access at the host as well.

Compare the identities and strength of collected tests, exclusions, fixtures,
skips, expected failures and coverage thresholds. A suite can retain its size
while losing the decisive assertion. Challenge a critical check by reintroducing
the fault in a disposable copy. Explain a surviving mutant. Preserve all flaky
failures and investigate under recorded inputs. A successful retry alone
cannot clear the earlier failure.

## 4. Return a decision to a human

Tie the review to a full candidate revision. Reassess affected evidence
after changes to the code, base, evaluation rules or dependencies.
Separate observed results from reported claims, inferences and unknowns.

A practical starting budget is three failed repair attempts per issue.
A repeated observation of one revision is a rerun. A new patch is a repair.
Stop earlier for uncertain authority, possible disclosure, wider scope or
pressure to weaken checks. Record the rule, location, expected and observed
result, environment, revision and minimal sanitized reproduction in the
approved system. Ask a human to decide the remaining risk. Turn a repeated
mistake into an executable regression before updating instructions.

## Further reading

- [Google Cloud Tech · testing and bounded repair](https://www.youtube.com/watch?v=_u-5XEu8fiU&t=106s)
- [GitHub · secure use of Actions](https://docs.github.com/en/actions/reference/security/secure-use)
- [GitHub · conditions and skipped jobs](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-jobs-with-conditions)
- [OpenAI · model requests in the Codex agent loop](https://openai.com/index/unrolling-the-codex-agent-loop/)
- [OpenAI · administrator-managed controls](https://learn.chatgpt.com/docs/enterprise/agent-security)
- [NIST · Secure Software Development Framework](https://csrc.nist.gov/Projects/SSDF)
