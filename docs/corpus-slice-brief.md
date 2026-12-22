# Corpus slice brief

The template every corpus slice is planned, authored, and reviewed
against. One filled copy lives in the slice's `work/W<n>-<name>`
record; this file is the blank form and the checklists. It does not
replace the guides: `docs/corpus-authoring.md` says how a page is
written, `docs/corpus-style.md` how it reads, and
`docs/corpus-pedagogy.md` what an expert section must carry.
`plans/P07-expert-corpus-program.md` holds the rules every slice
shares. Where this brief and a guide disagree, the guide wins and
the brief is wrong — fix the brief in the same change.

## How to use it

1. Copy the Slice header and the Author checks into the new work
   record. Fill the header before writing any page.
2. Tick the Author checks yourself before committing. An item left
   out because the topic honestly cannot carry it says so in the
   record, with the reason.
3. A reviewer who is not the author fills the Reviewer block in the
   same record. A slice is not done until that block exists.
4. Public files never contain session ids, home-directory paths, or
   private repository names. Name the claim by its scopes, not by
   the session that holds it.

## Slice header

- **Goal:** one sentence — what a reader can do or know when this
  slice lands.
- **Plan item:** phase plan and item name (for example `P09,
  Keybindings and configuration reference`), with a link to the
  plan file.
- **Claim:** `tam-work begin` scopes in every repository touched,
  with a one-line note. Claim only the paths this slice edits. If
  part of the slice lives in the other volume, claim there too.
- **Owning volume:** tam-bud (Volume 0) or tam-alot (Volume 1) for
  each page, checked before creating anything. Find the owner
  first; a page path exists in exactly one volume. Editing a
  parent hub or a new skill id in `skills.json` is tam-bud work.
- **Pages:** the paths created or deepened, listed one per line.
  One slice is 3–8 new pages or one deepened cluster. Split bigger
  work before starting. A ready slice (CS number) lists its pages in
  its plan.
- **Acceptance items:** what must be true for this slice to be
  done, beyond the checklists below — the phase plan's acceptance
  list for this item, carried into the record.
- **Templates:** the `docs/templates/` starting point per page
  (`ladder`, `layered`, `single`, `path`), or the existing page of
  the same kind it copies. Declare only the levels the page needs;
  do not pad.
- **Sources:** the owning component and named commit for every
  Tamlinux claim; the primary sources for expert claims, cited in
  place. End the record with a `Checked against:` line naming what
  was actually read or run.
- **Links:** new cross-volume links each get a `neutral-keep` row
  in the right manifest (`knowledge/volume0-pages.tsv` here,
  `tam-bud/knowledge/volume1-pages.tsv` there). Hrefs are
  root-relative, with no leading `/`, no `../`, and no `#fragment`
  to another page.
- **Terms:** every new term links an existing glossary page or
  adds one. The glossary grows only for terms this slice uses.
- **Version:** minor step for new pages, patch step for fixes, set
  by hand in the same commit (`VERSION`, `knowledge/version`, and
  the ROADMAP current-version line plus milestone row). Re-read
  both version files and `work/` just before committing: another
  session may have bumped first, and the step goes above the head.

## Author checks

Tick each item, or record why it does not apply.

Expert standard (`docs/corpus-pedagogy.md`, "Expert (3)"):

- [ ] **Reference:** precise semantics and option/flag/descriptor
      tables.
- [ ] **Mechanism:** how it works, step by step, including where
      it runs on the workstation — the hardware, kernel interface,
      library, or Tamlinux component that does the work — with a
      read-only command that shows it on the reader's machine.
- [ ] **Quantities:** sizes, counts, costs, and limits as numbers;
      predicted from the mechanism where possible, then measured
      with a repeatable command, dated with host and version, and
      any gap explained.
- [ ] **Trade-offs:** the real alternatives, what each costs, when
      each wins, and the choice Tamlinux made if any.
- [ ] **Failure catalog:** symptom, cause, and the check that
      separates them, including limits and concurrency where they
      belong.
- [ ] **Advanced usage examples:** shown for reference, not framed
      as student practice.
- [ ] **Check yourself:** deep questions with folded model answers
      that give one sound line of reasoning, not the only one.
- [ ] **Close:** Sources, open problems & Improve it. At least two
      primary sources (specification, standard, original paper,
      manual, or owning source file), each cited where its claim
      is made, not only in the closing list. Open problems only
      where genuinely open; otherwise name the practical frontier.

Honesty rules (same section of the pedagogy guide):

- [ ] Substance is judged, never length. Word counts are
      indicators a reviewer reads, never targets.
- [ ] Every number and command is checked: run each command
      exactly as printed, after decoding entities, and compare
      with the page; recompute each number from the page's own
      figures or find it in the cited source. An example that can
      fail silently prints a self-check.
- [ ] Teaching examples run as shown and print what the page
      says, in shell or Lua 5.5. Invented data is labelled
      invented. No Python, including in tests and generators.

Checks the linter cannot make (documentation northstar, W70):

- [ ] The page's kind and declared levels fit what it does.
- [ ] Title and keywords use the words a reader would search
      for. (`search-boost` only corrects words already on the
      page; adding a missing word means editing the prose.)
- [ ] Claims carry `planned`, `proposed`, `untested`, or
      `measured` (with host and date) where they are not plain
      fact. State what does not work in the page itself.
- [ ] Generic configuration is linked, not restated: link the
      Arch Wiki or manual page with `data-doc-source="archwiki"`
      and say what Tamlinux changes. Offline-critical material
      (install, recovery, networking, backup) is summarised
      locally anyway.
- [ ] Warnings come before the steps they guard, and each step
      says what the reader should now see.
- [ ] A superseded page is retired, not left to go stale: move
      what is still true into the surviving page with the old
      title among its keywords, repoint every inbound link
      including manifest rows, and say in the record which path
      went where (`docs/corpus-authoring.md`, "Moving, merging
      or retiring a page").

## Reviewer block

The reviewer is a fresh session that has not seen the author's
reasoning, preferably a different model, or Fred. Name them in
the record by tool and model, or as Fred.

- **Reviewer:** name, tool and model, date, machine.
- [ ] Every printed command rerun as printed; output compared
      with the page. Commands that bind Wayland sockets run
      outside the agent sandbox from the first attempt.
- [ ] Every number recomputed from the page's own figures or
      checked in the cited primary source.
- [ ] Primary sources listed, and each checked where its claim
      is made. Tamlinux claims traced to the owning component at
      the named commit.
- [ ] Expert-missing pass: what would an expert expect to find
      on this topic that is not here? Note gaps even when they
      do not change the verdict.
- **Verdict:** pass, pass with corrections, or fail. Corrections
  are applied and recorded, with the corpus version they landed
  in. A slice is done when its review passes. Fred reads one page per
  phase as a reader; do not ask him to accept each slice (P07, rule 10).

## Done when

- [ ] `make lint` passes (limit with `PAGES=knowledge/<page>.html`
      while writing; full run before committing).
- [ ] `make corpus-check` passes in every volume touched.
- [ ] `make check` passes when tools or rule data changed; rule
      terms change in tam-bud's `tools/*.tsv`, then
      `make lint-sync` here. Never edit
      `tools/vendor/lint-corpus/` or `tools/lint/rules.json`.
- [ ] Version files and the ROADMAP line agree (`make check-repo`).
- [ ] The work record is written and WHATNOW revised: finished
      items out of NEXT, waiting-on-Fred items kept visible.
- [ ] Commit carries only the claimed paths, on `dev` or a
      feature branch, with `Co-authored-by`, `AI-Tool`, and
      `AI-Model` trailers. No stage word, tag, or push to `test`
      or `main` is part of a slice.
