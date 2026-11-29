# INIT — deploy the harness into this repository

You are reading this because a person asked you to deploy their harness here. This file is the
whole procedure: follow it in order, top to bottom. It is written for any agent harness — the
name of the tool you are running in is a fact you establish, not a fact this file assumes.

The harness being deployed is three things and nothing else:

1. **Matt Pocock's engineering skills** — the set his release ships as a product, copied
   unedited from `mattpocock/skills`.
2. **Andrej Karpathy's behavioural guidelines** — as text in the repository's own instructions
   file, from `multica-ai/andrej-karpathy-skills`.
3. **A pointer from that file to the project's own standards document** — whichever document the
   project already has, and nothing at all when it has none.

Everything is fetched over the GitHub CLI at deployment time. Nothing is vendored here, so
nothing here goes stale.

---

## 0. Identify your harness

Name the harness you are running in — the tool whose conversation the person is typing into
(DeepSeek Harness, Claude Code, Codex, Cursor, Copilot, Gemini CLI, ...). Then establish three
facts about it, from its own documentation or from an installation that already works:

- **the skills directory** it discovers for this project;
- **the instructions file** it reads for this project;
- **how a person verifies the skills catalog** in it.

Write those three facts down; everything later uses them. This file intentionally contains no
table of per-tool paths: such a table would be wrong within months, and your harness documents
itself.

If you cannot establish the skills directory or the instructions file with confidence, **stop**
and ask the person. A guessed path produces a harness that looks installed and is invisible.

Two cautions that hold across harnesses:

- Install at the **project root your harness resolves** — for harnesses that walk up to `.git`,
  that is the git root, not `backend/` or `apps/web/`. A set placed in a subdirectory is
  equivalent to no set at all.
- The skills directory holds skill folders **one level deep**:
  `<skills-dir>/<name>/SKILL.md`. Deeper nesting is not discovered.

## 1. Preflight, read-only

- `gh auth status`. If it fails, ask the person to run `gh auth login`, then stop.
- Look at the project: whether the skills directory exists and what is in it; which instructions
  files the harness reads and what is in them — the root one, any nested `AGENTS.md` or
  `CLAUDE.md`, local overlays; where the git root is; whether the project has a document stating
  how its work is done.
- **Report a plan before writing anything**, as four lists, however short each one is:
  - **add** — the skills from the shipped set that are missing, the guidelines block, and the
    standards pointer;
  - **replace** — skills present under a shipped name, and the guidelines or standards block when
    one is already there between markers;
  - **remove** — nothing, unless the person names it. A skill folder you did not install in this
    run belongs to the person, not to you: list it with one line on what it is and ask;
  - **keep** — everything else, including their own rules in the instructions file and any skill
    the release does not ship.

  A fresh checkout where every list but *add* is empty needs no confirmation. Otherwise wait for
  their word: an existing project usually means a *replace*, and a predecessor harness means a
  *remove* decision the person has to make.

- When the project already has a harness, treat the run as a migration and say so in the report:
  the previous set was larger, some of its skills do not exist upstream, and the instructions file
  may carry rules that were drafted for the old version. Migration means *add and replace*, never
  *delete everything first*.

## 2. Fetch the sources into a scratch directory

Scratch lives in the OS temp directory, never inside the project, so nothing half-copied can be
committed by accident.

```
scratch = <os-temp>/harness-init-<yyyyMMdd-HHmmss>
```

Take the **latest release** of the skills repository, not the head of `main`: upstream ships
releases, `main` carries work that is not shipped yet.

```
gh release view --repo mattpocock/skills --json tagName,publishedAt -q '.tagName'
gh repo clone mattpocock/skills <scratch>/mattpocock-skills -- --depth 1 --branch <tag>
gh repo clone multica-ai/andrej-karpathy-skills <scratch>/karpathy-skills -- --depth 1
```

Record, for each clone: the tag (when there is one), the resolved commit
(`git -C <clone> rev-parse --short=12 HEAD`), and today's date. They go into the report.

## 3. Place the skills

The set is **what upstream ships as a product**, read from the clone rather than hard-coded.
`<scratch>/mattpocock-skills/.claude-plugin/plugin.json` lists the skill paths of the release
(27 of them at v1.3.2). `skills/misc/` and `skills/in-progress/` are not shipped and are not
installed.

For each listed skill:

- copy the whole `<name>/` folder into the skills directory from step 0;
- copy it as it is — no edits to `SKILL.md`, no frontmatter changes, no renames;
- if a folder of that name is already there, **remove it first, then copy**, and count it as
  **replaced**, not added. Copying a folder over an existing folder of the same name nests it —
  `<name>/<name>/SKILL.md` — instead of replacing it. The catalog then shows one skill while the
  disk holds two, and every update makes it worse.

Check the result before moving on: the number of `SKILL.md` files under the skills directory must
equal the number of skills you copied. A larger number is the nesting above, not extra content.

One set, one directory. Do not also place skills in a compatibility directory of another
harness "so it works everywhere": a second copy makes every skill appear twice, which upstream
explicitly warns against.

## 4. Write the instructions file

Exactly one: the file **this** harness reads. Never create another harness's file alongside it —
in particular, a stray `CLAUDE.md` next to `AGENTS.md` is not harmless, because
`setup-matt-pocock-skills` edits `CLAUDE.md` whenever it exists, in any harness, and the
settings would land in the file nobody reads.

The content is Karpathy's four sections, verbatim: the body of
`<scratch>/karpathy-skills/skills/karpathy-guidelines/SKILL.md` with its YAML frontmatter
removed. That file is the canonical rendering; the repository's `CLAUDE.md` and `CURSOR.md`
carry the same text with a title and a closing line of their own, so take the skill body and
do not add either. Keep the marker comments around the block, so a later run replaces it
instead of appending a second copy:

```markdown
<!-- harness-init:begin
source: multica-ai/andrej-karpathy-skills@<commit>
date: <yyyy-mm-dd>
-->
...the guidelines, verbatim...
<!-- harness-init:end -->
```

- File missing → create it: a one-line title, the block, nothing else.
- File present, markers present → replace what is between them.
- File present, no markers, text not there → append the block.
- File present, the same text already there but without markers → show the person where it
  would go and ask before editing their file.
- Never reword, summarise or translate the guidelines. They are quoted material.

These guidelines are **not** installed as a skill: upstream's own skill is this same text, and a
second copy in the catalog is duplication, not coverage.

### 4a. One entry point

Instructions are discovered per directory. The file at the **project root** governs the project;
a file in a subdirectory — `.dsh/AGENTS.md`, `backend/AGENTS.md`, a `CLAUDE.md` beside either — is
scoped to that directory and governs nothing outside it. A project whose rules sit in `.dsh/` has
no rules in practice, because nobody works inside `.dsh`.

So: the rules belong in the root file, and a second instructions file is a split brain, not a
backup.

- Find them all: root `AGENTS.md` or `CLAUDE.md`, every nested `AGENTS.md`/`CLAUDE.md` the harness
  would read, and the `AGENTS.local.md`/`CLAUDE.local.md` overlays.
- A nested file that carries real rules → show its content, and offer to fold those rules into the
  root file **verbatim**. Delete the nested file only on the person's word.
- A file whose content duplicates the root one is dead weight: report it, do not delete it.
- A local overlay is the person's own business: leave it alone, and do not fold it into the root
  file, because that would publish their private rules to everyone who clones.

### 4b. Point the instructions at the project's standards

The harness shape of the instructions file is the guidelines block **plus** a pointer to whatever
document states how this project's work is done. Bring the file to that shape yourself; do not
recommend that the person does it. A rule that is not in the file does not exist for the agent.

- **Find the document.** Look first where a project keeps documents: `CODING_STANDARDS.md`,
  `CONTRIBUTING.md`, `STANDARDS.md`, `docs/standards/*`, or a file the person names. It does not
  have to be about code. **A document that already exists is the one to use**: extend it, never
  create a second document for the same subject. If several exist, ask which is the source of
  truth.
- **Never put a standards document inside a harness directory.** `.dsh/`, `.claude/`, `.cursor/`
  and the like hold configuration, are often git-ignored, and are the harness's property. Project
  rules belong in project files that are versioned: the repository root, or `docs/standards/` when
  a `docs/` tree already exists. This procedure never edits `.gitignore`; if the project already
  ignores the document the pointer names, say so in the report — a standard nobody clones is not a
  standard the team shares.
- **None exists.** Do not point at a missing file. If step 4c has rules to place, create the
  document at the root — a heading and the rules, nothing else — and point at it. If there is
  nothing to place, say so in the report and skip the block: a project with no written standards is
  a finding, not an error.
- **Add the block** after the guidelines block, between markers. The marker carries the id of its
  own document, so several blocks can coexist and a re-run can tell them apart:

```markdown
<!-- harness-init:standards-<slug>:begin
source: <path or name of the document>
date: <yyyy-mm-dd>
-->
## Project standards

Read `<document>` before implementing anything that changes code, and follow it: it is the source
of truth for how work is done here. Work that changes no code — specs, research, planning,
documentation — does not require it.
<!-- harness-init:standards-<slug>:end -->
```

- `<slug>` names the document, not its position: `code`, `process`, `docs`. Two blocks never share
  an id, and the id never changes between runs — that is what makes the replacement unambiguous.
- Marker rules are the guidelines block's: replace between the pair with the same id on a re-run,
  never append a second copy, never touch the person's text outside them.
- **One block per document.** A project may keep code standards and process standards separately:
  each gets its own block, and each states when its own document is read. Step 4c decides what
  lands in which.
- **Say what you did, and that it departs from upstream.** Upstream puts standards on the reviewer
  alone; this block has the author read them too. The person should know a rule was added, not
  just that some files changed.

### 4c. Nothing else in the instructions file

The shape is fixed and it does not depend on the length of the file: the guidelines block, then a
pointer to each standards document the project has. Nothing else. Whatever the file carried before
this run moves out — not trimmed, not kept "for later", not summarised into a parenthesis.

Go through it rule by rule and classify each one:

- **how code is written** — structure, naming, layering, patterns, error handling, boundaries →
  the code standards document of step 4b.
- **how anything else is done** — documents, reviews, commits, workflow, vocabulary, roles → the
  project's own standards document for that subject, or one the person creates. A project can have
  several such documents, and each gets its own pointer.
- **a mechanical rule** — a banned API, an import shape, a file location → a linter rule, hook or
  CI job, not a document.
- **a block another skill owns** — the `## Agent skills` block that `setup-matt-pocock-skills`
  writes, for example — is not a rule and is not yours to move. It stays in the instructions file
  exactly where that skill left it, and its content changes only when that skill is re-run. Moving
  it breaks its owner: the next run looks for the block in the instructions file, does not find it,
  appends a fresh one, and the moved copy is left behind as a stale twin.
- **how agents behave** — stays only if it belongs in the guidelines block, which is quoted
  material; do not edit upstream text to absorb it.
- **narrative, history, aspirations** — propose deleting it.

Show the triage as a table before touching anything — the rule (short quote), its destination, and
what changes where — then wait for the person's word. On their word, move each rule verbatim into
its new home and replace it in the instructions file with the pointer to that document. A rule that
moves keeps its wording, its order and its examples; only its address changes.

A pointer is not a rule: it lives in the instructions file and is never moved into a standards
document. A standards document holds standards, not lists of links.

The pointer says **when** to read the document, because that is what keeps a moved rule effective:

- code standards → before implementing anything that changes code;
- process and other standards → before starting any task, since they govern work, not only code.

Never delete a rule the person wrote, never leave the file half-moved, and if the person wants a
rule to stay where it is, it stays: this is a recommendation with a diff, not a mandate. A rule
that fits none of the destinations gets a section in the closest document — the point of the
triage is to keep the rule, not to find a bin for it.

## 5. Write the skills inventory

Write `SKILLS.md` at the repository root, next to the instructions file, **in Russian**: two
tables, one per way a skill is reached, so the person can see what this project has without
opening a single `SKILL.md`. It inventories the project — every skill in it, not only the ones this
run brought.

- **Include everything, not only what this run installed.** The map covers every skill the project
  has: the shipped set, the skills that were already there before this run, and anything else the
  harness can reach. A skill you never touched is still part of the project and still belongs in
  the inventory — the file describes the project, not the deployment.
- If the harness reads more than one skills root, list each skill once, under the root that wins,
  and say so in the header when there is more than one root.
- Read every skill: `name`, `description`, and whether `disable-model-invocation: true` is set.
- **Auto-invoked** table — the skills without that flag: the model may reach them on its own.
- **Manual only** table — the skills with the flag: a person starts them with `/name`.
- **Two columns and nothing else**: the skill name exactly as its frontmatter spells it, and one
  short Russian sentence on what it does. Condense the `description` into a clause: do not invent
  capabilities, do not translate the name, and do not paste the whole description.
- Above the tables: one line saying the file is generated by the harness procedure and is not to
  be edited by hand, then the date, the source release and commit, and the two counts.
- A re-run replaces the file whole. Never merge into it: a stale inventory reads as current, which
  is worse than none.

The sentence is one clause, not a paragraph. This file is a map, and a map that needs reading
defeats its purpose.

## 6. Report

Keep it short and factual:

- the harness you are in, and the three facts from step 0;
- sources: repository, release tag, commit, date, and how many skills came from it;
- what was added, what was replaced, what was already there and left alone, and where the result
  differs from the plan in step 1;
- the standards document the pointer names, or that none was found and the pointer was skipped;
- the inventory: its path, and how many skills each table holds;
- when the instructions file was triaged under 4c: what moved where, what was proposed as a check,
  and what was proposed for removal but left in place;
- files created or modified;
- the scratch path, and the note that keeping or deleting it is the person's decision —
  deleting it leaves the deployment working, because nothing points into it;
- what you did not touch: project sources, tests, documentation, git history.

## 7. Hand back to the person

Deployment is not finished until the human steps happen, because the two skills that finish the
setup cannot be started by a model — upstream marks both `disable-model-invocation: true`.

1. **Reload the session** (restart it) so the harness re-reads its skill catalog, then confirm
   the catalog: type `/` in the composer. Expect the deployed skills, plus whatever the harness
   ships itself, and no duplicates.
2. **`/setup-matt-pocock-skills`** — run this one first. It is not an installer and does not
   download anything: it asks where issues live, which triage labels to use, and how the domain
   docs are laid out, then writes `docs/agents/*.md` and an `## Agent skills` block into the
   instructions file. The skills are already in place by then. That block belongs there: it is the
   skill's own output, not a rule, and step 4c leaves it alone.
3. **`/grill-me`** — the requirements interview. Use it to settle what to build in this
   repository first.

**Coding standards are part of the deployment only when the project already has them.** The
pointer in step 4b names the document that exists. When none was found, the harness still works:
the document appears when the person writes one or when `/retro` records a judgement call, and a
re-run then adds the pointer. Mechanical rules belong in the project's linter, not in that
document — upstream says so, and a rule a check can enforce should be a check.

**Updating.** Re-running this procedure is the update: skills are replaced, the guidelines block
is replaced between its markers, the person's own files are untouched. This is the single
deliberate deviation from upstream's documented flow — their installers and update channels
(`npx skills update`, the plugin marketplaces) belong to their installer, and this procedure
must work in any harness instead. Everything else follows upstream: their shipped set, their
latest release, their text unedited, their setup skill for their own configuration.

## Never

- Edit an upstream `SKILL.md`, its frontmatter, or its file names.
- Install the same set twice, or into two directories.
- Rewrite, reword or reformat the person's own rules: insert a block between markers and leave
  their text as it is.
- Delete a rule the person wrote. A move is a proposal with a diff and their word to proceed.
- Delete a skill folder you did not install in this run.
- Create another harness's rules file "just in case".
- Touch project sources, tests, docs, or git history.
- Remove an existing harness, rules file, or skill set without being asked.

## Licence and provenance

`mattpocock/skills` is MIT. `multica-ai/andrej-karpathy-skills` asserts MIT in three places but
ships no `LICENSE` file; its four-section text is a community distillation by Forrest Chang,
based on observations in Andrej Karpathy's post. The block's header carries the source and the
commit, and the report repeats them, so provenance survives after the scratch directory is gone.
