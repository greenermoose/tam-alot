# Writing the tam knowledge corpus

Read this before you add or change a page under `knowledge/`. It supplements
tam-alot's `AGENTS.md`, which covers the two repositories, claims, checks
and versions. This is tam-alot's own copy of the authoring guide: the
policy matches tam-bud's, and the procedures are written for this checkout.

The subject library is defined by tam-bud's organization plan,
`tam-bud/docs/plans/subject-library.md`.
Canonical subject tracks are `hardware`, `systems`, `terminal`, `networking`,
`security`, `programming`, `desktop`, and `tamlinux`. Shared tracks are `paths`,
`glossary`, `bibliography`, `skills`, and `help`. The root has an empty track.
Every other page declares its canonical `parent`; folder hubs form the parent
chain back to the root. Breadcrumbs match that chain. Older corpora retain
their historical tracks and directory fallback when read by the command.

The index column layout and optional parent, kind, skill, and path sidecars
remain compatible. New folders need a hub. Choose a subject home by what the
page principally teaches, then cross-link other subjects. Do not duplicate a
lesson to place it in a second section. Keep task and learning-path navigation
separate from canonical ownership.

Use a Background knowledge list at the top of the Learner section for actual
prerequisites, Next for recommended continuation, Related for other useful
branches, and Sources and further reading for evidence and deeper study. Keep
prerequisite metadata and visible links in agreement. Do not put a separate
prerequisite block in the shared text outside the level sections; a page never
links to itself.
Keywords include ordinary phrasing, acronyms, and synonyms; they power Search,
not a separate catalog. Glossary entries live in `glossary/<initial>/`, or in
`glossary/numeric/` when the title begins with a digit, and link back to
teaching pages. Bibliography entries retain stable citation IDs.

The corpus is public product documentation. Readers trust it to describe the
Tamlinux they are running, so the rules below are about one thing: every
statement about Tamlinux must be true of Tamlinux, and a reviewer must be able
to confirm it quickly.

## The sourcing rule

- **A statement about Tamlinux traces to a source:** a file in a product
  repository, the real output of a command, or a recorded decision in a
  public plan. This covers what Tamlinux ships, binds, runs, names, chose or
  rejected, and why.
- **General Linux knowledge needs no source,** such as what a TTY or a display
  manager is. Do not present it as a Tamlinux choice.
- **A page that names a specific standard or specification document cites
  it.** When prose names an RFC number, an ISO, IEC, IEEE or ITU designator,
  or another spec (ECMA-48, T.81, NIST SP 800-88, ...), wrap the mention in
  a `<cite data-ref>` naming the bibliography entry's section id, with the
  exact entry link on the document number. If no bibliography entry exists
  for the document yet, create one first; general knowledge stays exempt.
- **Anything not built yet is marked planned.** If a command's own help lists
  a verb under "Planned", the page says planned too. The same applies to the
  target base system and a future compositor.
- **Say how a claim is known when it is not plain fact.** Use one of four
  words in the page text: *planned* (not built), *proposed* (not decided),
  *untested* (built, but not tried on real hardware or a real install), or
  *measured* (with the host and the date). Never present a proposal as a
  decision, or a sandbox or stub run as a hardware result. State what does
  not work in the page itself, not in a footnote.
- **Do not write history that no source records.** "Tamlinux evaluated and
  rejected X" needs a decision that says so.
- **When sources disagree, do not choose.** Write what is certain, and report
  the disagreement to the developer in your session record.
- **List what you checked** in the session record's `Checked against:` line,
  for example `bindings/tiling.lua, src/install.c, tam --help`. Sources do not
  appear on the page.

## What the Guide writes and what it links

Tamlinux runs on four Linux rootstocks: Alpine (preferred), Arch, Gentoo and
Void. Name all four, in that order, where a page lists them. The Arch Wiki
already documents generic Linux configuration well and keeps it current.
Restating that material here creates pages that go stale. So (for a page
about another rootstock, read "the Arch Wiki" as that rootstock's own
documentation):

- **Write in full** everything specific to Tamlinux: install and recovery,
  the desktop model (tags, sets, monitors), every `tam-*` program, the Lua
  surface, building and packaging, and how Tamlinux differs from plain
  Arch.
- **Teach in depth** what an expert on the workstation must understand,
  as the phase plans require. Explaining how a thing works is teaching,
  not duplication.
- **Link, do not restate,** generic configuration recipes that the Arch
  Wiki or a program's own manual covers: link the page, and say in a
  sentence what Tamlinux changes, if anything. Mark an Arch Wiki link
  with `data-doc-source="archwiki"` so it works offline when the local
  copy is installed (see "Optional host documentation" below).
- **Summarise locally anyway** what a reader needs when the network is
  down: install, recovery, networking and backup or restore. The local
  Arch Wiki is optional and may be absent.

## Writing so pages can be translated later

The Guide is English until after 1.0.0, but pages are written so a
translation could be made from them without rewriting:

- Put words in the page text, never only inside an image or diagram.
- Do not point by position ("above", "below", "on the left"). Name the
  section or link it.
- Write link text that makes sense on its own; never "click here" or
  "this page".
- Use one term for one concept, the one the glossary uses.

## Where facts live

| Claim | Authority | Not |
| --- | --- | --- |
| `tam` subcommands, options, aliases | `tam --help` from the dev build; `tam-bud/src/tam.c` | older pages, the README |
| Planned or stub `tam` verbs, `check` IDs | `tam-bud/src/install.c` and its help text | |
| Command and corpus versions | `tam-bud/src/version.h` (`TAM_COMMAND_VERSION`); `knowledge/version` in either repository | remembered numbers |
| Make targets, compiler flags | `Makefile` in the repository that owns the target | |
| Example output | run the command and paste what it prints | output written from memory |
| Keybindings | `tam-idol/keys/keybindings.md` for the shared standard, and the owning program's `keys/keybindings.md`, for example `tam-twig/keys/keybindings.md` | the live desktop (personal overrides), Hyprland, Quickshell, Omarchy defaults, or retired `session/hypr/...` paths |
| `tam-*` commands and their options | `src/commands/<name>/` in the owning component repository, for example `tam-stem/src/commands/` or `tam-twig/src/commands/`; `tam-bud/src/` for `tam` itself | the old `commands/<name>/` path, or an assumed single repository |
| Bootloader, initramfs and rescue-media behavior | The UEFI specification and the relevant bootloader, image-generator or live-media manual; Tamlinux-specific configuration in `tam-bud/grow/` and `tamlinux/deliveries/` | menu labels, another distribution's defaults |
| Login, session entry | In the `tamlinux` repository's component repos: `tam-twig/src/desktop/` and `tam-twig/tests/`; `tamlinux/deliveries/` for recorded session components | the old `desktop/native/integration/`, `src/desktop/session/` and `docs/sddm-cutover.md` paths |
| Tamlinux versions, candidate letters, stages | `tamlinux` repository: `VERSIONING.md`, `VERSION`, `deliveries/` | remembered numbers |
| Packaging, pins, deployment | `tamlinux/components.lock`, `tamlinux/deliveries/`, `tam-bud/grow/` and its contracts; pinned Git sources built with `make` and `make install` | Nix, Home Manager, `tam-bundle`, `flake.nix`, `tamlinux-packages` paths |
| Installed package versions | `pacman -Q <package>`; say which system you checked | |
| Base-system and compositor direction | In the `tamlinux` repository: `README` (Desktop line), `plans/P33-northern-torch.md` (complete), `plans/P34-bear-swamp.md` and `ROADMAP.md`; the desktop is `tam-pane` and `tam-dock` on Alpine (preferred), Arch, Gentoo and Void, while Hyprland and Quickshell are retired | calling `tam-pane` a trial, naming Hyprland as the released compositor, or naming Sway/wlroots as a Tamlinux plan |
| Compositor-owned window and workspace state | In the `tam-pane` repository: `include/tam-pane/tags.h`, `arch/data-structures.md`, `include/tam-pane/workspace.h`, `src/workspace.c`, `arch/wire-desktop-shell.md` and `arch/native-cutover.md`; read-only state with `tam-pane msg tags` | the live desktop's personal layout, Hyprland or Sway internals, or another distribution's workspace model |
| Base-system trials on other rootstocks | `tamlinux/rootstocks.json` and `tamlinux/plans/P03-base-operating-system.md`; the four supported ones are Alpine, Arch, Gentoo and Void, and there is no plan for a fifth | remembered roles, an outside project's claims about Tamlinux, or microkernel research with no public source |
| Third-party tool flags | the tool's `--help` or manual page; if the tool is not installed, say it is optional and name its package | |
| How agents work on Tamlinux | each repository's `AGENTS.md`; `tam-work --help` | |

If a claim you need is not in this table, find its source the same way and
add a row here in the same change.

Where a list on a page can be produced or checked from its authority
(command options from `--help`, keybindings from `keys/keybindings.md`,
configuration defaults from the shipped files), generate it or add a
check that compares the two. A hand-copied list with no check will drift
from the program; treat one as a defect to fix, not a page to maintain.
Hand-write what the source cannot say: concepts, reasons, trade-offs and
how to learn the thing.

## The public boundary

Never put these in a page:

- home-directory paths or real account names; use `alex` and `/home/alex`;
- names of private repositories, or "the user's own configuration repository"
  described in a way that identifies it;
- conversation or session identifiers;
- internal decision or principle identifiers of the form `Dnnn` or `Vnn`; state
  the reasoning in words instead.

Naming the developer:

- His only title is **developer**. Never invent another, such as creator,
  maintainer or author.
- At the first mention on a page, give his full name with that title, for
  example "Fred Horch is the Tamlinux developer" or "Fred Horch develops
  Tamlinux for his personal and business work". Call him "Fred" afterwards.
- Where a page describes the release process, use the title as a role: "on
  the developer's Test instruction".
- Example accounts are never his: write `alex`.

## Terms

- A **level** is Novice (1), Learner (2) or Expert (3); All (0) shows
  every level. The reader's chosen level is their lens. Do not call levels
  "depths" or "routes", and do not use the superseded terms "beginner" or
  "intermediate". Every page has text for a general audience, shown at
  every level. A page may then add `novice`, `learner` and `expert`
  sections that give progressively more difficult and detailed
  explanations of the same material; add the ones the topic needs.
- A **path** is a topic-centered reading order defined by a hub page in
  `paths/<id>.html` (`kind="path"`) and `<meta name="paths" content="<id>:<step>, ...">`
  on its step pages. The pager builds path navigation dynamically from `index.paths.tsv`
  so a single page can belong to several paths. Boot pages keep "fallback route"
  and "rescue route" for their own, separate meaning.
- The desktop modifier is **Meta** (chords `Meta + K`; Hyprland tokens
  `META + …`). Do not write `SUPER + …` or “the SUPER key” in living pages.
  Historical Super/SUPER belongs only on `desktop/navigation/meta-key.html` and
  `glossary/m/meta.html` (D217). `lint-corpus.lua` rule `SUPER-MOD`
  enforces this.
- Canonical Tamlinux desktop terms:
  - **Display** (`glossary/d/display.html`) — a physical screen that your
    computer can use to show images. A laptop by itself usually has one
    display; connected to a separate monitor, it has two displays.
  - **Desktop** (`glossary/d/desktop.html`) — the set of displays together
    and everything they can show.
  - **Workspace** (`glossary/w/workspace.html`) — what is showing on one
    display. A workspace consists of a **dock** (bar) at the top or bottom of
    the display (movable to top or bottom to suit your preference), zero or
    more **windows** in which programs show information, and a **backdrop**
    (what shows on a display behind the windows; it may show the Tamlinux
    wallpaper and may also show menus).
  - **Tag** (`glossary/t/window-tag.html`) — a number from 1 to 9 assigned
    to windows and workspaces. Each workspace is set to a tag number and
    shows windows matching that tag; if no windows match, it shows just the
    dock and backdrop. Windows move from workspace to workspace by changing
    their tag number or changing the tag number of the workspace.

## How a page teaches

Every page starts after its navigation lines with one or two plain,
unformatted sentences introducing the page to a reader without specialized
technical knowledge. Do not add a heading that repeats the breadcrumb title;
the pager already shows it. Define or link unfamiliar terms. See
`corpus-pedagogy.md` for the complete opening rule.

Before you write or restructure a page, read
[`corpus-style.md`](corpus-style.md) (how it reads; example policy) and
[`corpus-pedagogy.md`](corpus-pedagogy.md) (level definitions, personas, the
novice on-ramp, page patterns, section anatomy, quizzes and paths). Start a
new page from the matching file in [`templates/`](templates/). The
authoritative plan is tam-bud's learning levels, goal paths and self-quizzes
plan, `tam-bud/docs/plans/learning-levels.md`.

### Learning metadata and references

Pages may declare `<meta name="kind">` as `tutorial`, `how-to`, `reference`,
`explanation`, `path`, `hub`, `glossary` or `bibliography`. Missing metadata
remains valid during migration. Supplied kinds must be valid. Declare skills
as comma-separated IDs in `<meta name="skills">`, for example
`shell.novice, shell.learner`. IDs come from the skills registry in
tam-bud, `tam-bud/knowledge/skills/skills.json`; a skill's level must be
offered by the page. A new skill ID is a tam-bud edit.
Topic paths may name skills at the levels they visit; their level metadata
states the starting level. Declare path membership on step pages with
`<meta name="paths" content="<id>:<step>, ...">`, where `<id>` is the `topic`
of a `paths/*.html` page (`kind="path"`) and `<step>` is a unique 1-based
step number within that path. Do not write static `<nav class="learning-path">`
blocks; the pager synthesizes path navigation dynamically and preserves the
reader's active path across multi-path pages. The skills map publishes the same
can-do statements for readers.

A path page also declares `<meta name="path-category">` and
`<meta name="path-order">`. The category is one of `start-here`,
`understand-computer`, `keep-running`, `connect`, `stay-safe`, `write-software`
or `improve-work`; the order is a positive integer unique within that category.
Keep the page's opening **Outcome**, **Prerequisites** and **Time** paragraphs
in that order: the builder projects all three into `index.paths.tsv` after the
`skills` column, turning links to other path pages into `tam:path` links. The
reader uses these fields for the path menu, summary and detail view. When
adding a path, choose the category by the outcome a reader wants, not by the
track of its first step.

Every page declares `<meta name="topic">` and `<meta name="summary">`. The
topic is the page's permanent stable ID: it does not change when the page
moves or its title changes, and retiring an ID needs an explicit alias
decision. The summary is the canonical one-line description, written by the
author rather than copied from the opening paragraph. It is plain text on one
line, at most 160 characters, and the build rejects missing, empty, duplicate,
multi-line or overlong values. `tam show <topic>` resolves that stable ID
before guide-path suffixes.

Topic IDs are slugs: lowercase letters, digits, and hyphens only
(`^[a-z0-9][a-z0-9-]*$`). When a topic name contains `/`, replace each `/`
with `-` in the `<meta name="topic">` value and filename, collapse repeated
hyphens, and keep the `/` in visible titles and text. For example, X/Open uses
topic `glossary-x-open` and filename `knowledge/glossary/x/x-open.html`.
Apply the same slug treatment to any other character that cannot appear in a
topic slug.

Mark a term's first use with a glossary link, optionally inside `<dfn>`.
Every `<dfn>` on a content page must contain a working link under
`glossary/`; a glossary page's own definition is the exception, because
the page must not link to itself. Definitions
themselves can use ordinary headings and paragraphs. The linter's
`FIRST-MENTION` rule (`make lint`) enforces this for the curated terms in
`tam-bud/tools/first-mention-terms.tsv`: each term's first prose mention
on a content page must link to its glossary page. Index, glossary and
bibliography pages are not content pages. Keep the curated list short: add
a term only when every page that uses it can meet the rule. A second,
broader list in `tam-bud/tools/first-mention-terms-extended.tsv` is checked
only in review mode (`make lint-review`, `lua tools/lint-corpus.lua
--review`): the long list is the union of both files, and review findings
name the file that lists the term. When review flags a term used in a
different sense (such as tape-format LTO on a storage page), spell the
intended meaning out in prose instead of linking it to the wrong page.
When the first
mention sits inside a citation, link the term to its glossary page and keep
the exact entry link on the spec number:

```html
<cite data-ref="spec-3gpp-23-040"><a href="glossary/numeric/3gpp.html">3GPP</a> <a href="bibliography/spec-3gpp-23-040.html">TS 23.040</a></cite>
```

A single-volume build strips a link whose target is declared in the other
volume's manifest. The linter treats that absent target as unavailable, so
the build does not require the projected plain-text mention to link.

A glossary page whose title is only an acronym must read
`ACRONYM (Meaning)`, unless
`tam-bud/tools/glossary-title-allowlist.tsv` records it as a product, format
or standard name. The linter's `GLOSSARY-TITLE` rule enforces this; the
audit script `tools/audit-glossary.sh` reports the same gap read-only
across the assembled Guide. A citation uses a stable bibliography ID and
its exact entry link:

```html
<dfn><a href="glossary/s/stream.html">stream</a></dfn>
<cite data-ref="bash"><a href="bibliography/bash.html">Bash manual</a></cite>
```

Bibliography entries use `<section class="reference" id="bash">` and annotate
level, availability, cost and license. The builder rejects missing glossary
targets, unknown citation IDs and absent bibliography links.

Every `href` is read from the Guide root, whatever folder the page sits in:
no leading `/` and no `../`. A page at `desktop/graphics/png.html` links
`glossary/p/png.html`, not `../../glossary/p/png.html`. Give each entry its
own page: current readers support same-page anchors but do not resolve
cross-page fragments. Glossary links likewise name a complete term page.

A page path lives in exactly one repository; the assembler rejects a
duplicate. Check both `knowledge/` trees before creating a page, and
glossary terms especially, which are spread over both. Record a new link
between the volumes in `knowledge/volume0-pages.tsv` (Volume 0 pages that
tam-alot links to) or `tam-bud/knowledge/volume1-pages.tsv` (the reverse),
classification `neutral-keep`. tam-bud's `tools/check-volume-manifests.lua`
enforces both manifests (tam-alot `make check`, target `manifests`;
tam-bud `make corpus-check` with `TAM_ALOT_SRC`): each row must name real
pages in the right volumes and, for `neutral-keep`, a real link, and each
actual cross-volume link needs a row. Links to targets a standalone
Volume 1 build provides itself — the synthesized `index.html` and the
generated glossary indexes — need no row. A `remove-link` row records a
link that must stay absent.

Search and navigation are derived from the pages at build time. The builder
reads body text, headings and explicit `id` / `name` anchors from each page's
HTML sections. `index.search.tsv` holds weighted single terms for the reader;
`index.anchors.tsv` holds the validated anchor graph. Term tokenisation is
CLI-aware: ordinary words are stemmed, while flags (`--pipe`, `-h`), dotted
IDs (`shell.novice`), versions (`0.71.0`), paths and hyphenated IDs keep their
punctuation. `tam-bud/tools/search_tokens.lua` defines the rules that
`tam-bud/src/index.c` mirrors; change both together, in tam-bud.

Use `<meta name="search-boost" content="...">` and
`<meta name="search-exclude" content="...">` with comma-separated single
terms when the derived weights need correction. Each value must be exactly one
CLI term already present on the page; a boost raises its weight, an exclude
removes it entirely, and a page may not exclude all of its terms. A boost is
not a way to add a word the page never says: edit the prose instead. Reader
navigation follows the generated parent/path graph and same-page anchors; a
cross-page `#fragment` is rejected because the reader does not resolve it.

`index.json` adds `kind`, `skills`, `paths` and a per-entry `search` block.
`index.kinds.tsv`, `index.skills.tsv`, `index.paths.tsv`, `index.search.tsv`
and `index.anchors.tsv` project them without altering the established
ten-column `index.tsv`.
These optional sidecars omit pages with no supplied kind/skills/paths; absence means
unclassified/unmapped, as the JSON and coverage report also show.
`coverage.json` reports every skill cell's page/path coverage, explicit gaps,
unclassified/unmapped pages and anatomy warnings. These files are generated
into `build/guide/` by `make corpus` and are not committed. A mapped
page is a coverage claim, not learner validation or proof of mastery.

`component-coverage.json` maps each product component
(`tamlinux/src/commands/*`, `tamlinux/src/desktop/plugins/fred.*`, Hyprland
binding `.lua` files, and `tamlinux-tools/src/*` tools) to corpus
pages that mention its exact name, or to an exemption in
`tam-bud/tools/component-coverage-exemptions.tsv`. tam-bud's
`tam-bud/tools/report-component-coverage.lua` produces it, and
`make corpus-check` here runs it as part of the full check.
Style and teaching quality remain under [`corpus-style.md`](corpus-style.md).
The unmapped list includes navigation and reference pages that may not need
skill mappings; the per-cell page/path gaps identify missing teaching coverage.
Anatomy and quiz gaps are warnings during migration; reference, glossary,
hub, bibliography and path jobs are not forced into tutorial anatomy.
The skills registry's optional `enforce_tracks` list promotes instructional
section anatomy/quiz gaps to errors for completed parts. It currently includes
`use`; other parts retain warnings until their migration is complete.

## Markup the renderer can show

Readers see the text that `tam show` renders, not the HTML.

- Use only the named HTML entities the reader decodes: the table in
  `libtam/src/render/html_entities.inc`, pinned by tam-bud. `make lint` reports any
  other entity (rule `ENTITY`). For anything else, write the character in
  UTF-8 or use plain words.
- No LaTeX or `$...$` math. The renderer has no math support.
- Read your page as a reader will:

  ```sh
  make preview PAGE=desktop/graphics/png
  ```

  For plain text without the pager, run `make corpus` and then
  `env TAM_KNOWLEDGE_DIR=build/guide tam show --pipe <page>`.

- Start a new page from a template in `docs/templates/`. The index builder
  (`tam-bud/tools/build-index.lua`, run by `make corpus-check`) requires a
  unique stable `topic` and a one-line `summary` of at most 160 characters,
  and validates the `keywords`, `level`, `track` and `prereqs` metadata, the
  `data-level` sections and blocks, and the breadcrumb.
- In the All view the first heading of each tagged section receives its level
  label automatically. Do not hand-type `Novice:`, `Learner:`, `Beginner:`,
  `Intermediate:` or `Expert:` prefixes; the linter rejects them.
- `details.q` requires a `summary` question and a nonempty answer body, and the
  question must be italicized: `<summary><i>Question?</i></summary>` (rule
  `QUIZ-STYLE`). Answers start folded in the pager; pipe output collects them
  under `Answers` at the enclosing section's end. See the pedagogy contract for
  other fold classes.
- No page links to itself (rule `SELF-LINK`). Link another page, or write the
  name as plain text.
- `pre[data-risk]` renders the risk labels from the pedagogy contract. The
  linter requires `system` or `boot` for privileged commands, package installs
  and removals, and boot tools. These labels describe examples; no command is
  executed by the renderer.
- Named asides render a bold label, `dfn` uses italics and `cite` is plain text.
  Links inside them behave like other links.

## Adding a page

1. Find which repository owns each path you will touch (`AGENTS.md`, "Two
   repositories, one Guide"). Claim the page, its section `index.html` (in
   tam-bud if it lives there), any `volume0-pages.tsv` rows, `VERSION`,
   `knowledge/version`, `ROADMAP.md`, `work/WHATNOW` and your `work/` record.
2. Write the page from its sources. Keep a list of what you checked.
3. Link it from its canonical subject hub and appropriate learning/task routes.
   The Guide root offers Browse subjects, Learn step by step, Search, and
   Sources; it does not list every chapter. Keep cross-links contextual
   without changing a page's home.
4. Run `make lint` and fix every line it prints. Read the page with
   `make preview PAGE=<topic>`.
5. If a note in `docs/plans/corpus/` asked for the page, confirm each query it
   records now finds the intended page (`tam explain <query>`), and close the
   note with version/commit and verification evidence.
6. Set the version in the same commit: minor for a new page, patch for a
   correction (`AGENTS.md`, "Versions").
7. Run `make corpus-check`. It assembles the whole Guide with tam-bud and
   checks links, indexes, paths, coverage and rendering; fix every line it
   prints. Corpus pages have no snapshots.
8. Write the session record under `work/README-work` and commit only your
   paths. Installation is a separately instructed workflow; a content change
   or closed plan does not authorize a deployment.

## Moving, merging or retiring a page

An outdated page misleads readers more than a missing one. When a page is
superseded, retire it rather than leave it to go stale:

1. Move what is still true into the surviving page, and add the old title
   and the names readers used for it to that page's keywords, so Search
   still finds it.
2. Repoint every inbound link, including manifest rows in both volumes.
3. Say in the session record which path went where. The reader has no
   redirects yet, so an old path stops resolving once the page is gone.

## Rebuilding after commits

tam-alot commits no indexes. `make corpus` writes the assembled Guide, its
indexes (`index.tsv`, `index.json` and the sidecars), `coverage.json` and
`.build_id` into `build/guide/`, which Git ignores. It reads every page on
each run and keeps unchanged outputs, so there is no follow-up index commit.

`make corpus-check` rebuilds and checks in one command. It uses the installed
`tam` as the reader and needs the sibling `../tam-bud` checkout. Neither
target installs software or promotes a stage.

## Notes about missing pages

When the developer asks for a note rather than a page, copy
`docs/plans/corpus/TEMPLATE.md` to `docs/plans/corpus/<topic>.md` and fill it
in, in about twenty lines. Do not draft the page itself; the author outlines it
when writing it.
tam-alot keeps no separate index of notes; the folder is the index. Keep
each note's status line true to the developer's request, and do not leave an
implemented note labeled Open.

## Audits

An independent agent reviews the corpus on a cadence; see
`docs/corpus-audit.md`. An audit finds what a checker cannot, so the sourcing
rule above is what keeps a page out of the next audit report.

## Optional host documentation

Use `data-doc-source="info"`, `"tldr"` or `"archwiki"` on an anchor to retain
its label without a link while that collection is absent. Put the fallback
text in `<span data-doc-missing="info"> (not installed)</span>` using the
same identifier. This works on every corpus page. Do not place host-dependent
messages in C code or bake a build machine's availability into HTML.
