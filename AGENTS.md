# Working on tam-alot with an AI agent

tam-alot holds Volume 1 of the offline Tamlinux Guide: the extended pages
and the curated tldr pages. Read this file first.

Rules for how a page reads and teaches are in `docs/corpus-authoring.md`,
`docs/corpus-style.md` and `docs/corpus-pedagogy.md`; read the first
before you write a page.

## Two repositories, one Guide

The Guide is assembled from two sibling checkouts:

- **tam-bud** holds Volume 0 (the essential pages), the `tam` reader, the
  assembler and the corpus tools, and the skills registry
  `tam-bud/knowledge/skills/skills.json`.
- **tam-alot** (here) holds Volume 1 under `knowledge/`.

A page path such as `desktop/index.html` exists in exactly one of them. The
assembler stops with `duplicate corpus path` if both have it. Before you
create or edit a page, find its owner.

Editing a page or registry that lives in tam-bud (a parent hub, a new skill
ID in `skills.json`) is tam-bud work: claim it in the tam-bud clone too.

## Links

Every `href` in a page is read from the Guide root, whatever folder the page
sits in. Write no leading `/` and no `../`. A page at
`desktop/graphics/png.html` links `glossary/p/png.html`, not
`../../glossary/p/png.html`. Links to another page's `#fragment` are
rejected; link a whole page.

Links between the volumes are recorded in two manifests:
`knowledge/volume0-pages.tsv` (Volume 0 pages that tam-alot links to) and
`tam-bud/knowledge/volume1-pages.tsv` (the reverse). Add a row,
classification `neutral-keep`, when you add a new cross-volume link.
tam-bud's `tools/check-volume-manifests.lua` enforces both manifests
against the actual pages: it runs in tam-alot's `make check` (target
`manifests`, needs the tam-bud sibling) and in tam-bud's `make
corpus-check` when `TAM_ALOT_SRC` is set. Every row must name real pages
in the right volumes and, for `neutral-keep`, a real link; every actual
cross-volume link needs a row, except links a standalone Volume 1 build
satisfies itself (`index.html` and the generated glossary indexes).
The standalone Volume 1 build passes `make corpus-check` without
tam-bud (verified 2026-12-21, W65); in that build, a link to a page that
does not exist yet is reported as an "undeclared cross-volume link".

## Claim before you edit

```sh
export TAM_WORK_OWNER=<tool> TAM_WORK_SESSION=<session id>
tam-work begin --scope knowledge/desktop/graphics --note 'what and why'
```

`<tool>` is your harness name. `<session id>` is the id your runtime exposes
(Claude Code sets `$CLAUDE_CODE_SESSION_ID`); without one, use a unique label
and keep it for the whole session. Claim the pages, their hub, any manifest
rows, the version files and your `work/` record. Commit only your paths with
`git commit -m '...' -- <paths>`. Finish with `tam-work finish --note 'outcome'`.

## Check your work, from here

Everything runs in this checkout; you never need to run anything in tam-bud.

| Command | What it does | When |
| --- | --- | --- |
| `make lint` | tam-alot's own linter: entities, glossary titles, first-mention links, quiz and risk markup. Seconds; needs no tam-bud. `PAGES=knowledge/x.html` limits it. | after every page |
| `make corpus-check` | Assembles the whole Guide with `../tam-bud` and validates links, indexes, paths and rendering (about 5 seconds after an edit, 40 the first time). | before every commit |
| `make see` | Copies edited pages from both volumes into the installed Guide, so plain `tam show` displays them. Under a second; lists uncommitted edits apart from committed pages, and lints both as warnings. `PAGES=glossary/p/png.html` limits it, which matters when another session has edits here. Search and topic lists wait for `make install-corpus-dev`. | while writing |
| `make preview PAGE=<topic>` | Shows a page as a reader sees it. | when writing |
| `make check` | check-repo, unit tests and lint. | before committing tools or docs |

For a tldr page, no copy is needed:
`TAM_TLDR_DIR=knowledge/tldr tam tldr <command>`.

The linter is a verbatim copy of tam-bud's engine in
`tools/vendor/lint-corpus/`, with its rule data in `tools/lint/rules.json`.
Do not edit either. A rule term (a glossary-title allowlist row or a
first-mention term) is changed in tam-bud's `tools/*.tsv`; then run
`make lint-sync` here. `make check-repo` warns when the copy is behind.

## Versions

tam-bud and tam-alot share one corpus version series. The next version is
the higher of the two `knowledge/version` files, bumped a minor step for new
pages and a patch step for fixes. This prints it and changes nothing:

```sh
make update DRY_RUN=1 MINOR=1   # leave out MINOR=1 for a patch step
```

Set it by hand in the same commit as the work: `VERSION`,
`knowledge/version`, and in `ROADMAP.md` the **Current version** line plus a
milestone row. `make check-repo` checks that all three agree. Another
session may bump the version while you work, so read it again just before
you commit.

## Choosing a template

Every page has text for a general audience, shown at every level. A page
may then add `novice`, `learner` and `expert` sections that explain the same
material in progressively more difficult detail. Add the sections the topic
needs, and declare exactly those in `<meta name="level">`. Do not pad a page
to fill all three. Start every page from `docs/templates/`:

| Page | Template |
| --- | --- |
| Teaching page whose levels each need their own section | `ladder.html` |
| Teaching page that is mostly general text with a few level-specific blocks | `layered.html` |
| Glossary entry, bibliography entry, hub, reference table | `single.html` |
| Learning path in `knowledge/paths/` | `path.html` |

Copy an existing page of the same kind for its exact markup: for example
`knowledge/glossary/p/` for glossary entries and `knowledge/bibliography/`
for sources.

## Records

Follow `work/README-work`: read `work/WHATNOW` first, write one
`work/W<n>-<name>` record per session, and revise WHATNOW. The next work is the lowest ready CS slice; the rules
and the order are in `plans/P07-expert-corpus-program.md`, "Ready slices".
Tool and page traps are in `docs/corpus-traps.md`. Commits made with
AI help carry `Co-authored-by`, `AI-Tool` and `AI-Model` trailers. Public
files never contain session ids, home-directory paths or private
repository names.
