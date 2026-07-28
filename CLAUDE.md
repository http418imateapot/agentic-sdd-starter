# Claude Code Entry Point

Follow `AGENTS.md` as the repository-wide operating contract.

Before implementation:

1. Read `docs/agent-operating-contract.md` and `docs/workflow.md`.
2. Identify or create the target workspace under `specs/<feature-id>/`.
3. Interview the developer and refine `requirements.md`.
4. Wait for explicit human approval: `Status: approved`.

Use the smallest verifiable implementation loop. Keep `implementation-plan.md` and `test-evidence.md` current, and run the release-gate validator before proposing a pull request.

If a request conflicts with an approved specification, changes a protected boundary, or requires a material decision, stop and ask the developer instead of guessing.
