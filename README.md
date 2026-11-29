# Harness

A deployment kit for an engineering harness: Matt Pocock's skills and Andrej Karpathy's
behavioural guidelines, installed into whichever agent harness you are working in, at the
version that harness's ecosystem ships today.

The repository holds no skills. It holds the procedure — the skills are fetched from their
upstreams at deployment time.

Русская версия: [README.ru.md](README.ru.md).

## If you are a person

Paste this into any agent, in the repository you want the harness in:

> Deploy my harness here: https://github.com/IKalentsov/Harness — follow the repository
> instructions.

It works with whatever the agent is: DeepSeek Harness, Claude Code, Codex, Cursor, Copilot,
Gemini CLI. The agent states which harness it is, installs the skills where that harness reads
them, writes the guidelines into that harness's instructions file, and tells you the two steps
only you can start.

## If you are an agent

You are being asked to deploy a harness. Read the repository's `INIT.md` and follow it in
order — it is the complete procedure, with nothing assumed about your harness:

```
gh api repos/IKalentsov/Harness/contents/INIT.md -H "Accept: application/vnd.github.raw"
```

Read `README.md` (this file) and `INIT.md` that way, one file at a time. **Do not clone this
repository** into the project: a deployment reads two files and writes its own, while a clone
would leave this repository's files sitting in the target.

## What a deployment produces

- the skills upstream ships as a product, copied unedited into your harness's skills directory,
  at their latest release tag;
- the Karpathy guidelines in your harness's instructions file, marked with their source and
  commit, so a later run replaces the block instead of duplicating it;
- a pointer in that file to the project's own standards document, when the project has one;
- `SKILLS.md` at the root: the deployed skills in two tables, auto-invoked and manual only, so the
  project's capabilities are visible without opening a skill;
- a report: harness, sources, tags, commits, what was added, replaced, and left alone.

It does not convert your project, delete your existing configuration, or touch your git
history. Re-running it is the update.

## Files

| File | What it is |
|---|---|
| `README.md` | This file: the entry point |
| `README.ru.md` | The same page in Russian, for people |
| `INIT.md` | The procedure a deploying agent follows |
| `CODING_STANDARDS.md` | A hand-maintained source of coding standards. Not deployed — see below |

## Coding standards

A deployment points the instructions file at whatever standards document the project already has —
`CODING_STANDARDS.md`, `CONTRIBUTING.md`, `STANDARDS.md`, anything under `docs/standards/`. A
document that already exists is extended, never duplicated, and rules that do not belong in the
instructions file are moved into it rather than deleted. When a project has no such document and
has rules to place, the deployment creates one at the repository root. Standards never live inside
the harness directory (`.dsh/`, `.claude/`): those are configuration, and often git-ignored. The
procedure never edits `.gitignore`; it reports the case and leaves the choice to you.

The pointer is a deliberate departure from upstream, which puts standards on the reviewer alone:
the block has the author read them too.

`CODING_STANDARDS.md` in this repository is the seed for a project that has none:

```sh
gh api repos/IKalentsov/Harness/contents/CODING_STANDARDS.md \
  -H "Accept: application/vnd.github.raw" > CODING_STANDARDS.md
```

Each pointer sits between `harness-init:standards-<slug>:begin` and `…:end`, where the slug names
its document, so several documents can be pointed at without the blocks overwriting each other.

**Writing a rule.** One actionable line per rule; an example or a counter-example only where the
rule is easy to over-apply. Mechanical rules — a banned API, an import shape, a file location —
belong in the linter instead. Past roughly 1,000 lines, split the file by topic under
`docs/standards/` and leave pointers.

## Sources

- [mattpocock/skills](https://github.com/mattpocock/skills) — MIT. The engineering and
  productivity skills; the release's `.claude-plugin/plugin.json` defines the shipped set.
- [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) —
  MIT asserted, no `LICENSE` file. The four-section guidelines, a community distillation by
  Forrest Chang of observations in Andrej Karpathy's post.
