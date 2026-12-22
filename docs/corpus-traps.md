# Corpus traps

Things that have caught earlier sessions, moved out of `work/WHATNOW` on
2026-12-22 (W93). Read the ones that match your work. Add a new trap here,
and delete one when it stops being true.

- Run a page's claim on the live desktop, not only its
  printed commands, and check shortcuts written as plain
  text as well as inside <code> (W89).
- Corpus authors: read AGENTS.md first. Hrefs are
  root-relative, pages and glossary terms are split
  across tam-bud and tam-alot, and the version series
  is shared with tam-bud.
- Another session can bump the shared version and W record
  numbers mid-session (W55/W56 saw later versions at commit time
  than when read). Re-read VERSION, knowledge/version, ROADMAP
  and work/ just before committing, and keep a patch bump above
  the head.
- Do not edit tools/vendor/lint-corpus/ or
  tools/lint/rules.json by hand. Change rules in
  tam-bud, then run make lint-sync.
- In a standalone build, a link to a page that does not
  exist yet is reported as an "undeclared cross-volume
  link". The standalone build itself passes (W65).
- The two assemble-corpus.lua copies have diverged
  (tam-alot's carries the synthesized standalone
  index). The manifest checker reads both source
  trees directly and depends on neither copy.
- Never push dev without Fred's confirmation if
  unrequested.
- The audit still counts S1's 7 bare titles and S3's
  1000+ missing pages mechanically; both rulings stand
  (allowlist, hybrid exemption), so trust make lint
  and the cited-spec check, not zero counts. S2/S4
  counts likewise include non-curated terms, console
  output and key names. S4 document-number fragments
  (TS, SP, T.81, ICC.1, RCC.16) are closed by ruling.
- Bare tool names without a path prefix (e.g.
  `lint-corpus.lua` with no tools/ directory) are
  invisible to the doc_refs check; verify them by
  hand against the tam-bud checkout.
- Standalone `make corpus-check` (no BUD/reader)
  checks links only; the rule gate there is
  `make lint` (W29).
- The anatomy gate matches magic words, not real
  sandboxes: a static transcript under a "Worked
  example" heading passes with zero warnings. Judge
  worked examples against corpus-pedagogy D225, not
  against the warning count (W30).
- A single-volume build replaces a declared cross-volume link
  with its inner text. FIRST-MENTION does not require that
  projected mention to link when the target is absent.
- New bibliography entries need no
  bibliography/index.html rows (established precedent);
  keep each entry's section id equal to its file name.
- Keep tools/dev/ modules acyclic and LuaJIT 2.1
  compliant per the Tamlinux Lua module standard.
- make dev install writes ~/.local, outside the agent
  sandbox: agents run installs outside the sandbox or
  with PREFIX under /tmp (W32).
- A failed make dev run releases its claim with the
  reason; check tam-work status before re-claiming.
- make dev commits carry no AI trailers yet; add them
  only if the loop learns trailers (W32 finding).
- Notifications and the on-screen display need tam-dock 0.4.35,
  which no Tamlinux version includes yet (W91).
