# P24 · PH22 Help entry points and program documentation

**Status:** Not started (corpus `0.171.0`). Accepted in principle by
Fred on 2026-12-21 as the middle path (see Decisions): it starts with
`tam` alone, after P09, and reaches other programs one at a time.

## Goal

The Guide is reachable from the moment of confusion: from a program,
an error message or a search, not only from `tam show`. Every `tam-*`
program meets a minimum documentation set, so the Guide's reference
pages can be generated or checked instead of copied.

Source: the 2026-12-21 documentation northstar (sections 4, 6 and 8;
`git show 428bd1e:plans/tamlinux-documentation-northstar.md`) and its
reports in `ideas/`. W70 records what was adopted elsewhere and what
was set aside.

## Versions

Assigned at landing. Work items, in two stages.

**Stage 1: `tam` alone, after P09 (PH07).** The first two items
below, built in tam-bud with a tam-bud claim.

**Stage 2: other programs, one at a time.** The remaining items. Each
program, and each change to the tam-idol standard, is its own slice
that Fred schedules.


- **Stable page names for help links.** One way for a program, an
  error message or a setting to name a Guide page, resolved offline by
  `tam show`. The freedesktop `help:` URI draft (see
  `ideas/synthesis.md`) is one candidate, and `tam` already uses
  `tam:topics`. Renamed pages keep their old names working.
- **Messages that name a page.** Error messages in `tam-*` programs
  state the problem, the reason and the fix, and name the Guide page.
  The list of named pages shows which pages matter most.
- **One search over everything.** `tam search` also finds commands,
  keybindings and settings, from the programs' own data. A result opens
  the page or names the command to run.
- **Contextual help in desktop programs.** A help key in each graphical
  program opens the Guide page for its current window. The key comes
  from the tam-idol keybinding standard.
- **A per-program minimum, in tam-idol.** A command-line program has
  `--help` and a man page from one source, tested examples and a Guide
  page. A configuration file has a section 5 man page with every option,
  its type, default and an example. A library has generated API
  reference plus a hand-written concepts page. A compositor has man
  pages for the program, its configuration and its control protocol.
- **Diagnostics bundle.** One command gathers `tam inspect` output,
  versions, the relevant journal lines and the matching troubleshooting
  page into one file a tester can send. It runs no shell, writes a
  private file, bounds what it reads, and shows the tester what the file
  holds before it is sent.
- **Report a problem from the desktop.** It records the program,
  version and page automatically and needs no account.
- **What's new for readers.** Each corpus milestone gets a short page in
  readers' words: what changed for them and what now works.

## Set aside, with reasons

- Vale for prose lint. Decided by Fred, 2026-12-21: new style rules go
  in the existing Lua linter; no new tools or dependencies (P07).
- Microsoft's style guide as the base voice: `docs/corpus-style.md` is
  approved and changes only on Fred's word. It already names Microsoft
  and Google as inputs to read.
- GitLab Pages, and GitLab as the home for tester questions: the GitLab
  move is at 0.10 and the website at 1.0, and neither form is decided.
- Reserved corpus versions per stage: P07 forbids them.
- Help menus that open a web page: help stays offline and
  version-matched.

## Acceptance

- Stage 1: a Guide page can be named by a stable name that `tam show`
  opens offline, and `tam search` finds commands and keybindings as well
  as pages, both covered by tests in tam-bud.
- Stage 2: set for each program when Fred schedules it.

## Dependencies

None added (P07: no new tools or dependencies). Each accepted item is built in its owning
repository in C or Lua 5.5, with no new runtime dependency.

## Risks

- The work spreads across many repositories at once. Take one item and
  one program at a time, starting with `tam` itself.
- Generated reference that nobody reads. Generate only what a Guide page
  or a help key actually shows.

## Decisions

- Decided by Fred, 2026-12-21: the middle path. Help reaches into the
  programs in principle, but late: start with `tam` alone (page names
  that `tam show` opens, and one search that also finds commands and
  keys) after the Tamlinux pages in P09 exist, then extend it one
  program at a time.
- Decided by Fred, 2026-12-21: no translation before 1.0.0; pages are
  translation-ready only (P07).

## Open points

Fred left both open on 2026-12-21, to be decided when their work starts.

- How a help link is spelled: a freedesktop `help:` URI, `tam:` names
  like `tam:topics`, or plain Guide paths. (The middle path settled that
  `tam` opens them and that the one search lives in `tam` first.)
  Decide when stage 1 starts.
- Where do tester questions go, so that answers become pages? Decide
  with the GitLab move and public beta at 0.10.
