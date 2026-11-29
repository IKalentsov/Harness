# Harnes — reference harness

A knowledge base for deploying an agent working environment for a concrete project.
It holds the sections `backend/`, `frontend/` and `shared/`: skills, engineering principles
and build templates. A project's `.dsh/` is **assembled from this base by copying** —
the base is not a project and is never linked into one.

Deliberately absent: the roles and process of concrete projects ("who is the architect",
"who is the executor", `ai-tasks`, reports, micro-task reviews, git conventions). Those are
properties of a project, not of an engineering base; they live in the project's own
`.dsh/AGENTS.md`.

## Layout

```
Harnes/
├── README.md               # this file
├── AGENTS.md               # how to work with the base
├── MIGRATION.md            # migration log: what was taken, what was not, and why
├── PLUGINS.md              # DSH plugin reference: name and purpose
├── DEPLOY.md               # prompt to paste into a project: adopt this base there
├── shared/                 # true for both backend and frontend
│   ├── principles/         # engineering principles (reference)
│   ├── skills/             # 29 skills; a vendored one carries SOURCE.md next to SKILL.md
│   └── README.md
├── backend/                # .NET: architecture, data, API, tests, toolchain
│   ├── principles/         # engineering principles (reference)
│   ├── skills/             # 8 skills: dotnet/skills (4) + SQL Server (Microsoft Learn, 4)
│   ├── templates/          # build config templates
│   ├── sources.md          # official skill sources and what to take from them
│   └── README.md
├── frontend/               # React + TypeScript: structure, data, UI, quality
│   ├── principles/
│   ├── skills/             # 16 skills: vercel-labs (React) + jakubkrehel (interface quality)
│   ├── templates/
│   ├── sources.md
│   └── README.md
└── scripts/
    ├── install-skills.ps1  # lays a set from the base into <project>/.dsh/skills
    ├── verify-library.ps1  # checks frontmatter, names and links across all skills
    ├── fetch-sources.ps1   # pulls an official set into _vendor/ (network required)
    └── vendor-mattpocock.ps1  # replaces shared/skills from a fetched release, writes the records
```

## Deploying a project harness

`DEPLOY.md` is this procedure as a prompt: paste it into a session opened on the target project
and the agent reads the base, lays the skills out and drafts the project files. The steps below
are the same thing by hand.

1. Copy the sections the project needs: `backend/` for the server side, `frontend/` for the
   client side, `shared/` in both cases.
2. Lay the skills into the project:

   ```powershell
   # shared + backend only
   pwsh -NoProfile -File .\scripts\install-skills.ps1 -Project ..\my-project -Set shared,backend

   # shared + frontend only
   pwsh -NoProfile -File .\scripts\install-skills.ps1 -Project ..\my-project -Set shared,frontend
   ```

   `-Project` takes any path, relative to the directory you run from — the base is normally a
   sibling of the projects it deploys into. Call the script through `pwsh`, not as a bare
   `.\scripts\install-skills.ps1`: the DSH tool's own shell is Windows PowerShell 5.1 with an
   execution policy of `Restricted`, so a `.ps1` is refused before it runs. The environment notes
   below have the details.

   The script copies `<name>/SKILL.md` directories into `<project>/.dsh/skills`. The flat
   layout is mandatory: DSH reads exactly one level (`skills/<name>/SKILL.md`) and never
   looks into subfolders such as `skills/backend/...`.

   `-Only a,b,c` keeps a short allow-list and `-Exclude a,b,c` drops a short deny-list, both
   by exact folder name and both applied after the sets are chosen. `-Exclude` is what a .NET
   project with no database uses to leave the four SQL Server skills behind — `backend/README.md`
   has the command. A name that matches no skill in the selected sets is refused rather than
   ignored.
3. Use the section's principles as the draft of the project's `.dsh/AGENTS.md`: drop what
   does not apply and add the project's specifics. Principles are an input, not a finished
   project file.
4. Put the files from `templates/` at the root of the backend build (`Directory.Build.props`,
   `Directory.Packages.props`, `.globalconfig`, `global.json`, `.gitignore`) and fill in real
   package versions.
5. Pull official skill sets with `scripts/fetch-sources.ps1` (the list of sources is in each
   section's `sources.md`).

## Base rules

- **One meaning, one place.** A skill, a principle or a template lives in one section; copies
  inside projects are consumables, never the source of truth.
- **The section decides ownership.** True for both stacks → `shared/`; knows about layers,
  a database or ASP.NET → `backend/`; knows about React, the browser or layout → `frontend/`.
- **Vendor the official, leave the local behind.** Skills from official sources are kept as
  copies with their source and date recorded; home-made skills for a project's process never
  enter the base.
- **Versions are pinned exactly.** No floating ranges and no `latest` in the templates.
- **A third-party licence stays third-party.** A vendored skill arrives with its source
  licence; it is recorded in `SOURCE.md` and travels with the skill into a project. The skill
  text is not rewritten: a divergence from the official line is written as an explicit
  deviation block with a reason and a date.
- **Keep the global layer minimal.** The user's `~/.dsh` holds model connections and session
  data only; rules and skills live in the base (sections) or in the project (`.dsh/`).
  Configuring an environment through `~/.dsh/skills` is unnecessary.

## How DSH sees the skills

DSH reads exactly one level (`skills/<name>/SKILL.md`) and loads a skill in two steps: the
`description` (with `whenToUse` when the skill has one) enters the session catalog, and only
the skill a task actually needs is read in full. A section of forty skills therefore costs
forty short lines until one of them is used.

Two frontmatter keys decide who can reach a skill:

| Frontmatter | Effect |
|---|---|
| neither key | The model sees the skill in the catalog and may invoke it on its own |
| `disable-model-invocation: true` | The skill is absent from the catalog and from the `skill` tool; a person opens it with `/name` |

In `shared/skills` **16 of 29 skills are user-invoked** — the whole Matt Pocock pipeline among
them. The list is in `shared/README.md`. This matters when a project expects the agent to run a
flow by itself: an agent-first harness gets the 13 model-invoked skills of that section, and the
pipeline starts when a person types the command.

Across all three sections:

| Section | Skills | User-invoked | Model-invoked |
|---|---|---|---|
| `shared/skills` | 29 | 16 | 13 |
| `backend/skills` | 8 | 0 | 8 |
| `frontend/skills` | 16 | 4 | 12 |
| **total** | **53** | **20** | **33** |

`backend/skills` hides nothing: a `-Set shared,backend` harness hands the model all 8. The 4
user-invoked frontend skills are listed in `frontend/README.md`.

**Vocabulary of the source.** A vendored skill is not edited, so it speaks the vocabulary of
the tool it was written for: "the Skill tool" is DSH's `skill` tool, `/clear` and `/compact`
are context commands of the host, `/name` is a user-invoked skill. Read them as host concepts,
not as literals. Since the 1.3 release the skills name that tool outright — `Call the Skill tool
with "grilling"` — because a bare `/name` in prose does not reliably make a skill load; on DSH
the sentence is already correct, and the names it uses are this base's skill names.

**The base's own `.dsh/`.** This repository runs on a hand-picked subset of its own sections
placed in `.dsh/skills` (7 skills). It is a build, not a source — the sections stay the single
source of truth — but it is **tracked in git**, so a clone restores a working harness without
re-running anything and nothing is lost with a local copy. Nothing machine-local lands there:
DSH keeps sessions, caches and settings under its harness home (`$DSH_HOME`, `~/.dsh`), and
inside a project it only ever reads `<projectRoot>/.dsh/skills`, where the project root is the
nearest `.git` ancestor of the session's working directory, or that directory itself when there is
no `.git` at all. A harness installed into a subdirectory of a monorepo is therefore never
discovered. Rebuild this base's own copy after a section changes, and commit the result:

```powershell
pwsh -NoProfile -File .\scripts\install-skills.ps1 -Project . -Set shared,backend `
  -Only architecture-drift-check,codebase-design,domain-modeling,karpathy-guidelines,research,sqlserver-index-verification,writing-for-agents
```

`scripts/verify-library.ps1` compares every copy there against the section it came from, so a
rebuild that was forgotten fails the check instead of being committed quietly.

**Where provenance lives.** A vendored skill carries `SOURCE.md` next to `SKILL.md`; in the base
it points at the section manifest `../SOURCES.json` for the per-file hashes. The manifest and
`verify-set.cmd` stay in the base — `install-skills.ps1` copies skill folders only, so a project
receives the provenance record, not the checker.

## Checking the base

```powershell
# every section
pwsh -NoProfile -File .\scripts\verify-library.ps1

# one section
pwsh -NoProfile -File .\scripts\verify-library.ps1 -Set frontend
```

It checks the properties that make DSH skip a skill without a word: a present `SKILL.md`,
frontmatter with `name` and `description`, the name matching the folder, unquoted colons
inside a value, broken relative links. The vendored set in `shared/skills` is additionally
checked for integrity: `shared\skills\verify-set.cmd` compares SHA-256 against its manifest.
That manifest lists upstream files only — a `SOURCE.md` next to a skill is this base's own
provenance record and is skipped by the comparison. The same script also compares every tracked
copy in `.dsh/skills` against the section it came from, so drift between a section and the base's
own build cannot be committed unnoticed.

## Environment notes

- **Two PowerShell versions, and the shell depends on how you call it.** The DSH tool runs its own
  commands in **Windows PowerShell 5.1** (`5.1.26100.9444` here) with an execution policy of
  `Restricted`, so a bare `.\script.ps1` is refused before it starts. **pwsh 7.6.6** is installed
  and on `PATH` with `RemoteSigned`, so `pwsh -NoProfile -File <script>` runs a script with none
  of the 5.1 traps below. `shared/skills/verify-set.cmd` already prefers pwsh and falls back to
  5.1. Every script invocation written in this base therefore names `pwsh`.
- **Under 5.1, `$ErrorActionPreference = 'Stop'` plus `2>&1` on a native command that writes to
  stderr throws.** `git` writes progress to stderr on every push, which is how a push script dies
  half-way through. pwsh 7 leaves native stderr alone
  (`$PSNativeCommandUseErrorActionPreference` is `False`). When a 5.1 call to git is unavoidable,
  drop the `2>&1` or read `$LASTEXITCODE` rather than relying on `Stop`.
- **Cyrillic is fine in arguments and in command text.** A Cyrillic path survives the tool's shell
  and a child process of either version, and a project under such a path installs and verifies.
  An earlier note here claimed the opposite; it was not reproducible.
- **Non-ASCII inside a `.ps1` still needs UTF-8 with a BOM.** 5.1 reads a BOM-less file as ANSI:
  a Cyrillic string literal arrives as mojibake and the parser loses the terminator. pwsh 7 reads
  BOM-less UTF-8 correctly. The scripts keep ASCII messages anyway, so the 5.1 fallback in
  `verify-set.cmd` still works on a machine without pwsh.
- Network: **node's `fetch` is the transport that works inside the sandbox.** Every
  schannel-based client fails there with `schannel: SEC_E_NO_CREDENTIALS` — `curl.exe`,
  `Invoke-WebRequest` and `System.Net.WebClient` alike — and `git clone` fails on the same check,
  so it stays behind `-UseGit` for machines outside the sandbox. `scripts/fetch-sources.ps1`
  therefore downloads through node and falls back to curl; `scripts/vendor-mattpocock.ps1` takes
  an already-unpacked release, because unpacking is `tar.exe`'s job and needs no network.
  An earlier version of this note said curl worked; it did on 2026-09-21 and stopped working
  later, which is why the transport is now probed instead of assumed.
- The agent edits files one at a time (`write`/`edit`) rather than through `Set-Content` or a
  write-back `-replace`: a bulk edit is irreversible and leaves no trace of what changed.
- A skill directory never contains an `AGENTS.md`: DSH reads that file as directory
  instructions and loads it into context, duplicating `SKILL.md`. Compiled `AGENTS.md` files
  from official sets are not vendored.
