# GitHub Copilot Instructions

Use `AGENTS.md` and the active feature documents under `specs/<feature-id>/` as the source of truth.

## Implementation guidance

- Do not implement a feature whose `requirements.md` is not `Status: approved`.
- Produce the smallest change that satisfies one or more explicit acceptance criteria.
- Preserve public interfaces and data formats unless the approved specification says otherwise.
- Add or update tests for normal, boundary, failure, and regression behavior.
- Never hide failures, weaken important assertions, hard-code test-only results, or bypass required checks.
- Do not introduce secrets, personal data, or insecure defaults.

## Pull-request review guidance

Review against the approved requirements and SDD, not only style preferences.

Prioritize:

1. correctness and acceptance-criterion gaps;
2. security, privacy, authentication, and authorization;
3. data contracts, migrations, compatibility, and rollback;
4. error, timeout, retry, concurrency, and idempotency behavior;
5. tests, observability, performance, and operations;
6. maintainability when it has a concrete impact.

For each finding:

- cite the affected acceptance criterion or technical contract;
- identify the concrete failure scenario and impact;
- point to the narrowest relevant code location;
- suggest a minimal correction or a test that demonstrates the issue;
- distinguish a defect from optional improvement or scope expansion.

Do not request unrelated refactoring. If a recommendation changes scope or architecture, label it as requiring a human decision.
