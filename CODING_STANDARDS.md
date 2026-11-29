# Coding standards

`code-review` reads this file as its Standards axis. It holds judgement calls, not a checklist.

Source: https://github.com/IKalentsov/Harness — the kit does not deploy this file; its README
says how to wire it into a project.

## Rules

- **DRY**: one place per piece of knowledge. Similar shape is not duplication; no abstraction for
  a single caller; do not refactor code your change does not touch.
- **SRP**: one reason to change per module. A split that adds coupling is not a simplification.

## Adding a rule

One actionable line. Add an example or a counter-example only where the rule is easy to
over-apply. Mechanical rules — a banned API, an import shape, a file location — belong in the
linter, not here. Past roughly 1,000 lines, split by topic under `docs/standards/`.
