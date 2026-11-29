# Harness

A deployment kit for an engineering harness: Matt Pocock's skills and Andrej Karpathy's
behavioural guidelines, installed into whichever agent harness you are working in, at the
version that harness's ecosystem ships today.

The repository holds no skills. It holds the procedure — the skills are fetched from their
upstreams at deployment time.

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
repository**: it carries an `old/` archive of the previous harness (about 1 MB, hundreds of
files) that has nothing to do with a deployment. Nothing under `old/` is an input: no skills, no
rules, no instructions.

## What a deployment produces

- the skills upstream ships as a product, copied unedited into your harness's skills directory,
  at their latest release tag;
- the Karpathy guidelines in your harness's instructions file, marked with their source and
  commit, so a later run replaces the block instead of duplicating it;
- a report: harness, sources, tags, commits, what was added, replaced, and left alone.

It does not convert your project, delete your existing configuration, or touch your git
history. Re-running it is the update.

## Files

| File | What it is |
|---|---|
| `README.md` | This file: the entry point |
| `INIT.md` | The procedure a deploying agent follows |
| `CODING_STANDARDS.md` | A hand-maintained source of coding standards. Not deployed — see below |
| `old/` | Archive of the previous harness (53 skills, principles, templates, scripts). Not an input to any deployment |

## If you want the coding standards

`CODING_STANDARDS.md` here is a source file, not part of a deployment: `INIT.md` neither creates
it in the target project nor points the instructions at it. Upstream leaves coding standards to
the reviewer, and this kit keeps that. To have the agent follow them while it writes code as
well, do two things in the project, by hand:

1. Put the file next to `AGENTS.md`, at the repository root:

```sh
gh api repos/IKalentsov/Harness/contents/CODING_STANDARDS.md \
  -H "Accept: application/vnd.github.raw" > CODING_STANDARDS.md
```

2. Add this block to `AGENTS.md`, below the harness block and **outside** its
   `harness-init:begin … end` markers, so that a re-run replaces only the harness block:

```markdown
## Coding standards

If this repository has `CODING_STANDARDS.md` (or `CONTRIBUTING.md`), read it before implementing
anything that changes code and follow it. Work that changes no code — specs, research, planning,
documentation — does not require it.
```

Both files then survive every re-run. This is a deliberate departure from upstream, which puts
the standards on the reviewer alone: the block has the author read them too. It is the project's
decision, not the kit's.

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
