# SDD and Loop Engineering Workflow

## State model

| State | Owner | Exit condition |
| --- | --- | --- |
| `intake` | Developer + Agent | Problem and desired outcome are recorded. |
| `refine` | Developer + Agent | Scope, constraints, risks, and acceptance criteria are testable. |
| `approved` | Developer | `requirements.md` contains `Status: approved`. |
| `plan` | Agent | Small implementation slices and verification are mapped. |
| `implement` | Agent | The selected slice is changed without exceeding scope. |
| `verify` | Agent | Actual commands, exit codes, and results are recorded. |
| `review` | Agent + reviewers | Comments are classified and dispositioned. |
| `ready-for-human` | Agent | The evidence gate passes and a review summary exists. |

Only the developer can move requirements into `approved`. The agent may recommend a transition but must not approve on the developer's behalf.

## Intake interview

Ask the smallest useful batch of questions. Prefer one to three questions covering:

1. Who experiences the problem, and what happens today?
2. What observable outcome would count as success?
3. What is explicitly out of scope?
4. Which interfaces, data, security rules, deadlines, or compatibility constraints cannot change?
5. What failures must be handled, and how should the user recover?

After each answer, update the requirements and show:

- confirmed facts;
- assumptions that still need confirmation;
- decisions made;
- unresolved questions;
- proposed acceptance criteria.

## Loop engineering

Each loop must be small enough to explain and verify:

```text
select criterion
  -> inspect affected contracts
  -> implement minimum change
  -> run relevant checks
  -> record evidence
  -> compare with criterion
  -> continue, revise, or ask
```

If the implementation reveals a missing requirement, return to `refine`; do not silently rewrite the contract.

## Pull-request loop

1. Run the ready gate.
2. Open or update a PR with links to the feature documents.
3. Wait for CI and reviewer feedback.
4. Classify every actionable comment as `valid`, `already-fixed`, `not-applicable`, `scope-expansion`, or `needs-decision`.
5. For `valid`, make the smallest correction, rerun checks, and update evidence.
6. For `scope-expansion` or `needs-decision`, stop for human direction.
7. Notify the developer when the PR is ready for human review.

The loop ends at human review. Merge, release, and deployment require separate authorization.
