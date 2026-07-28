# Agentic SDD Starter

[正體中文版](README.zh-TW.md)

A reusable project template for specification-driven development (SDD) with Claude Code, Codex, and GitHub Copilot.

It gives local coding agents a shared operating contract: interview the developer, turn intent into an approved specification, implement in small loops, collect evidence, and stop for human review when required.

## Quick start

Windows:

```bat
scripts\init-sdd.bat
```

macOS / Linux:

```sh
chmod +x scripts/*.sh
./scripts/init-sdd.sh
```

The initializer creates a feature workspace under `specs/<feature-id>/`.

Validate a draft:

```sh
./scripts/validate-sdd.sh specs/001-example
```

Validate the release gate:

```sh
./scripts/validate-sdd.sh --ready specs/001-example
```

On Windows, use `scripts\validate-sdd.bat` with the same positional arguments.

## Workflow

```mermaid
flowchart LR
    A["Intake"] --> B["Refine requirements"]
    B --> C{"Human approved?"}
    C -- "No" --> B
    C -- "Yes" --> D["Plan smallest slice"]
    D --> E["Implement"]
    E --> F["Run checks and record evidence"]
    F --> G{"Acceptance criteria met?"}
    G -- "No" --> D
    G -- "Yes" --> H["Open or update PR"]
    H --> I["Review feedback triage"]
    I --> J{"Human decision needed?"}
    J -- "Yes" --> K["Ready for human"]
    J -- "No" --> D
```

The release gate is evidence-based. It does not claim a subjective “100% confidence.” A change is ready only when the approved specification, acceptance criteria, required checks, risks, and review disposition are all recorded.

## Repository map

- `AGENTS.md`: shared contract for Codex and other repository-aware agents.
- `CLAUDE.md`: Claude Code entry point.
- `.github/copilot-instructions.md`: GitHub Copilot implementation and review guidance.
- `templates/`: reusable requirements, SDD, plan, and evidence documents.
- `scripts/`: interactive initialization and validation for Windows, macOS, and Linux.
- `specs/`: one directory per feature.
- `docs/`: workflow and operating-contract details.

## Boundaries

- The agent must not implement a feature while its requirements status is `draft`.
- Security, privacy, authorization, public API, data migration, destructive operations, and architecture decisions require explicit human approval.
- Passing the validator proves document completeness, not software correctness. CI, tests, review, and human judgment remain required.
- Never place secrets, tokens, private keys, cookies, or personal data in specifications or evidence.

## Tests

The scripts have no third-party runtime dependencies. Exercise both the normal and failure paths:

```sh
./scripts/init-sdd.sh --feature-id 001-example --title "Example" --non-interactive
./scripts/validate-sdd.sh specs/001-example
./scripts/validate-sdd.sh --ready specs/001-example
```

The final command should fail until the feature is approved and unresolved placeholders are removed.

## Contributing

Keep changes small and reviewable. If a template contract changes, update both platform implementations and test normal, boundary, failure, and regression cases.

## License

[MIT](LICENSE)
