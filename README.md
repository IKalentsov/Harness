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
- a pointer in that file to `CODING_STANDARDS.md`, and the file itself as a stub: the agent
  reads the project's standards before changing code, and skips them for specs and planning;
- a report: harness, sources, tags, commits, what was added, replaced, and left alone.

It does not convert your project, delete your existing configuration, or touch your git
history. Re-running it is the update.

## Files

| File | What it is |
|---|---|
| `README.md` | This file: the entry point |
| `INIT.md` | The procedure a deploying agent follows |
| `old/` | Archive of the previous harness (53 skills, principles, templates, scripts). Not an input to any deployment |

## Sources

- [mattpocock/skills](https://github.com/mattpocock/skills) — MIT. The engineering and
  productivity skills; the release's `.claude-plugin/plugin.json` defines the shipped set.
- [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) —
  MIT asserted, no `LICENSE` file. The four-section guidelines, a community distillation by
  Forrest Chang of observations in Andrej Karpathy's post.
