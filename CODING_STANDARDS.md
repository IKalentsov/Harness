# Coding standards

Standards an agent should follow when it changes code. Read this file before implementing;
a task that changes no code — a spec, research, planning, documentation — does not need it.

**Status: maintained by hand in the harness kit repository, not deployed.** `INIT.md` neither
creates this file nor points at it. To use it in a project: copy it to that repository's root,
then add one line to the project's instructions file (`AGENTS.md` under DeepSeek Harness):

```markdown
## Coding standards

If this repository has `CODING_STANDARDS.md` (or `CONTRIBUTING.md`), read it before implementing
anything that changes code and follow it. Work that changes no code — specs, research, planning,
documentation — does not require it.
```

`code-review` reads this file as its Standards axis whenever it exists, so a rule written here is
enforced at review as well as read at implementation time.

## One place for one piece of knowledge (DRY)

Before extracting a shared abstraction ask: would a change to this rule require editing two
places? Similar-looking code is not duplication; duplicated knowledge is. Do not extract an
abstraction for a single caller, and do not refactor code your change does not touch.

## One reason to change (SRP)

A module, class or function should have one reason to change — one actor whose needs move it.
Ask "how many reasons to change does this have?" before splitting. A split that creates a new
coupling is not a simplification.

## How to add a standard

- One rule per section, phrased as something an agent can act on; show the counter-example when
  the rule is easy to over-apply, as the two above do.
- Mechanical rules — a banned API, an import shape, a file location — belong in the linter, a
  pre-commit hook or CI, not here. This file is for judgement calls a check cannot make.
- Short sections beat complete ones: a rule nobody reads is not a standard.
- Past roughly 1,000 lines, split the file by topic under `docs/standards/` and leave navigation
  pointers here.
