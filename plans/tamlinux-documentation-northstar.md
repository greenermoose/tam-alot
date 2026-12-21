# Tamlinux Documentation Northstar

**Version 0.1 — 2026-12-21**
**Status:** Governing direction for Tamlinux documentation, synthesised from the
2026-12-21 research in this thread: Linux distribution documentation,
desktop/program documentation, and Apple/Microsoft documentation. Evidence and
sources are in the three companion reports listed in Appendix B. This document
is the decision layer above them: when a documentation question arises, answer
it from here first.

---

## 1. The northstar

> **A person with a Tamlinux workstation — no network, no account, no prior
> Linux knowledge assumed beyond what the page states — can find, understand,
> and verify anything about their machine, from first week to PhD-level
> expertise, in one corpus that lives on the machine and is the same corpus
> the desktop itself points into.**

Fred's formulation of the goal (2026-12-21): *empower a reader to become a
PhD-level expert about anything they want to know about their Tamlinux
workstation.* This document adds the operational half: expertise is worthless
if it cannot be found at the moment of confusion, trusted to match the
installed version, or reached when the Wi-Fi is broken.

Three consequences follow immediately, and they outrank everything else:

1. **One corpus.** Desktop help, program help, learning paths, reference, and
   expert explanation are one system with many entry points — never separate
   documentation homes that can diverge.
2. **On the machine, offline, version-matched.** The corpus shipped with a
   Tamlinux version documents that version. The website is a rendering of
   the corpus, never a second source and never ahead of the machine.
3. **Depth is layered, never hidden.** Novice / learner / expert is a depth
   axis on every topic. We do not adopt Apple's expertise ceiling; we adopt
   its interface integration. We do not adopt Microsoft's funnel; we adopt
   its curriculum architecture and openness.

## 2. Who it is for

Documentation is written for named readers, not "users." Every page declares
its reader.

| Reader | Situation | Documentation must give them |
|---|---|---|
| **New recipient** | Refurbished laptop, possibly first Linux, possibly no network | First-week path, Tips, plain-language how-tos, honest limits |
| **Tester** | Trying Tamlinux on old hardware, reporting back | Install guide, diagnostics bundle, troubleshooting pages keyed to errors, a known human at the end |
| **Daily user** | Competent, mid-task, stuck | Search that finds the command/setting/page; how-to recipes; reference exactness |
| **Learner** | Wants to understand their workstation deeply | Learning paths with modules, exercises, knowledge checks, explanation |
| **Expert / builder** | Scripter (Lua), packager, compositor hacker, contributor | Generated reference, architecture explanation, primary sources, design rationale |
| **Maintainer / AI agent** | Writing or reviewing corpus pages | This northstar, templates, lint, gates, ownership, deletion policy |

Depth (novice/learner/expert) and purpose (tutorial/how-to/reference/
explanation) are independent axes. A page is always one purpose at a stated
depth. Most bad documentation is a good document of the wrong kind, or the
right kind at an undeclared depth.

## 3. Principles

Numbered so they can be cited in reviews and agent prompts. A change that
violates a principle needs Fred's explicit exception, recorded with the change.

**P1. One corpus, many entry points.** If two places can answer the same
question, one of them is a link or a generated view. (NixOS fragmentation and
old-Ubuntu scatter are the failure mode; Arch DRY is the model.)

**P2. Document the delta, link to the gold standard.** Generic Linux
configuration is documented to gold standard by the Arch Wiki. Tamlinux pages
cover Tamlinux — tam-pane, tags, sets, Ta, Lua surface, install, the 21
tam-* programs — completely and currently, and link out for the rest (Void
model). Duplicating Arch content creates stale maintenance debt. The
exception: anything needed offline for install, recovery, networking, or
data survival is summarised locally with a link to the full Arch treatment,
because a broken network cannot follow a link.

**P3. Help lives at the moment of confusion.** F1 opens the page for the
current window; "?" opens the page for the current control; error messages
carry a corpus page ID; one search covers corpus pages, commands, settings,
and shortcuts, and a result can open the page *or run/open the thing*
(Apple Help-menu model). Help that starts at a table of contents makes the
reader do searching the machine could have done.

**P4. Reference is generated; explanation is hand-written.** Anything that
can be generated from code must be: CLI flags, config options, settings
descriptions, keyboard shortcuts, API signatures. Hand-write what code cannot
say: concepts, tutorials, rationale, trade-offs. (GTK/Qt/DocC/PowerShell
model.) A hand-maintained copy of a generated fact is a bug waiting for a
release.

**P5. Examples are tested or they do not ship.** Every feature has a working
example; every example is extracted and run in CI. Commands are pasteable,
output is shown, privilege is marked, placeholders are explained, warnings
come before steps, and each step has a check ("you should now see…").

**P6. Currency is a system, not a virtue.** Dated/version-pinned claims,
primary sources, a reader-visible staleness flag, an owner per section, a
documentation freeze before release, and a milestone gate that fails while
Tamlinux's own pages are flagged stale. Arch stays current by process
(patrolling, accuracy templates, atomic edits); for an AI-agent-written
corpus, the process is mechanised in CI and review gates.

**P7. Search quality is a feature, tested like code.** A fixed set of real
questions ("how do I move a window to another monitor," "Wi-Fi stopped
working," "what is a tag") must return the right page first, in CI. Titles
are written in the words readers search for, not internal names. Zero-result
searches are the documentation roadmap.

**P8. Offline, no account, no funnel.** Help works with no network and no
sign-in, in a text browser, with keyboard only. No virtual agent, no
gamification, no deflection. The end of the help path is a known human.
Progress tracking is local and optional.

**P9. State limitations plainly.** What doesn't work, what is untested, what
is a proposal vs a decision — labelled as such, in the page, not in a
footnote. This honesty is what Arch Wiki users trust and what marketing
voice destroys.

**P10. Boring toolchain, trivial reader.** Authoring formats with many tools
and no single maintainer; the reader is a text browser so help can never be
broken by its viewer. (Mallard/Yelp is the cautionary tale: right idea,
bespoke XML, dormant team, decaying help.)

**P11. Accessibility and translation are start conditions.** Semantic
markup, alt text, no text baked into images, strings externalised, no
directional language ("above/below"), descriptive link text. Screenshots are
script-generated or avoided; they rot fastest and block translation.

**P12. Outdated documentation is worse than none.** Delete or archive
superseded pages with redirects. A page nobody owns is a page on its way to
misleading someone.

## 4. Architecture: one system, layered

```
        Entry points (all resolve into the corpus)
  F1 / Help menu   "?" on a control   error message page ID
  unified search   Tips / What's New  settings search
  man / --help     learning paths     website (rendering)
                        │
                        ▼
              THE CORPUS (on the machine)
   tutorials · how-tos · reference · explanation
   novice / learner / expert depth on every topic
   glossary · bibliography · troubleshooting · paths
                        ▲
                        │ generated at build/release
   program repos: parser, schema, keymap, settings,
   API annotations, examples (tested), metainfo
```

Rules that make the diagram true:

- **One help URI scheme** (e.g. `help:tam-last/shortcuts`,
  `help:tam-pane/suspend`) used by programs, error messages, settings, and
  corpus cross-links. IDs are stable; renamed pages redirect.
- **The website publishes the corpus** (GitLab Pages rendering). It never
  forks it, never documents unreleased features as current, and shows the
  corpus version it renders.
- **Reference material lives with the code** in each tam-* repo and is
  generated into the corpus at build/release; learning paths, tutorials, and
  explanation live in tam-alot. A behaviour change and its documentation
  change land together, or the change is not done.
- **Man pages and `--help` are renderings, not rivals.** `--help` for recall,
  man for reference, corpus for learning and explanation — generated from the
  same source so they cannot list different options. Config files get a
  section-5 man page generated from the schema; a commented sample file alone
  is never sufficient.
- **AppStream metainfo and .desktop files are documentation** — the most-read
  documentation most programs have — and are held to the same completeness
  bar.


## 5. Content model

### 5.1 Purpose × depth

Every page declares one Diátaxis purpose and its depth coverage:

| Purpose | Reader is… | Shape | Tamlinux example |
|---|---|---|---|
| **Tutorial** | Learning by doing | One guaranteed path, no detours, result at the end | "Your first tag set in 15 minutes" |
| **How-to** | Working, has a goal | Recipe: prerequisites, steps, checks, what can go wrong | "Move a window to another monitor" |
| **Reference** | Working, needs a fact | Complete, dry, structured like the program; mostly generated | tam-pane config options; Lua API |
| **Explanation** | Learning, wants to understand | Prose: model, history, trade-offs, primary sources | "Why tags, not workspaces" |

Topic-based, not chapter-based: short pages, one goal, titled by the task.
Long background moves to explanation and is linked, not embedded. (Mallard's
insight, Canonical's Diátaxis, SUSE/Red Hat modular articles all converge
here.)

### 5.2 Required page metadata

No page ships without: title in reader's words · purpose · depth sections
present · reader assumed · Tamlinux/corpus version applicability ·
since/changed-in annotations where relevant · owner section · last-verified
date or version · sources for factual claims · related pages (tutorial ↔
how-to ↔ reference ↔ explanation links) · search synonyms (the other words
readers will type). Metadata completeness is already a corpus strength;
keep it at 100% by lint, not by effort.

### 5.3 Scope: what belongs where

- **In the corpus, complete:** everything Tamlinux-specific; install,
  recovery, networking, backup/restore and data survival; accessibility and
  input methods; the desktop model (tags, sets, monitors); every tam-*
  program; Lua scripting surface; building/packaging Tamlinux.
- **In the corpus, expert depth:** the workstation as a whole — systems,
  programming craft, research method, creation workflows, foundations —
  per the PhD-level goal and the milestone plan. Glossary and bibliography
  support this; they are not a substitute for substantive pages (the
  2026-12-21 gap analysis: glossary+bibliography were ~80% of pages, median
  expert section 97 words — that ratio is the thing to fix).
- **Summarised + linked:** generic Linux configuration where Arch Wiki is
  authoritative, with the offline exception in P2.
- **Not in the corpus:** duplicated Arch content, marketing copy, unlabelled
  proposals presented as decisions, screenshots of old versions, anything
  requiring an account to read.

## 6. Minimum documentation set per program

A tam-* program is not releasable below its row.

| Type | Minimum set |
|---|---|
| **CLI program** | `--help` generated from parser · man page (name, synopsis, description, options, examples, files, exit status, see also) · examples tested in CI · corpus how-to · explanation if the model is non-obvious |
| **GUI program** | Help/F1 to the corpus page for the current window · shortcut overlay generated from keymap · empty states that teach and offer the first action · complete AppStream metainfo + .desktop · first-use tutorial |
| **Library / framework** (Ta, libtam) | API reference generated from source · hand-written concepts + tutorial · examples compiled in CI · version annotations |
| **Daemon / compositor** (tam-pane) | Man pages for program, config format, and control protocol (Sway model) · explanation of the model · troubleshooting pages keyed to error IDs |
| **Config file** | Section-5 man page generated from schema: every option, type, default, example |
| **Sample project** | A few complete runnable setups (Lua tag layout, tam-grid workbook, backup) built by tutorials and verified in CI (Apple sample-code model) |

## 7. The learning system

The corpus becomes a curriculum, following Microsoft Learn's architecture
without its funnel:

- **Paths → modules → units.** A path serves a role (new recipient, tester,
  refurbisher, daily user, Lua scripter, builder). A module is one topic. A
  unit is minutes, not a chapter: read, do, check.
- **Every module ends with a check:** an exercise in tam-sandbox, a knowledge
  check, or a verifiable result on the reader's own machine. Sandboxes live
  in learner sections; expert sections assume the reader can run real
  commands safely — and say so.
- **Progress is local and visible**, never gamified: no points, badges, or
  streaks. A competency map shows what "expert" means per topic, with
  placement (skip what you know) and a capstone (prove it on your machine).
- **First-week book:** a short, linear, hand-holding manual for new
  recipients (MX/Gentoo model), generated from/linked into corpus pages but
  shaped as a book. This does more for non-technical testers than another
  thousand expert pages.
- **Tips / What's New:** a permanent, searchable app/page set for the
  installed version — onboarding that can be revisited, and the changelog
  written for readers, not committers.

## 8. Help inside the desktop

In priority order — this is Apple's last mile, and Tamlinux's biggest gap:

1. **Unified help search** over corpus pages, commands, settings, and
   shortcuts. Selecting a result opens the page or runs/opens the thing.
   Search by approximate words; the reader need not know the name.
2. **Contextual entry:** F1 / Help menu per window; "?" per control/dialog;
   settings descriptions single-sourced (tooltip = search result = corpus
   reference entry).
3. **Error messages carry page IDs** and state problem + reason + fix.
   The list of error IDs is a measurable list of which pages matter.
4. **Executable troubleshooting:** pages that run their own checks
   (Microsoft troubleshooter model, built on tam-sandbox) and report in
   place — Wi-Fi, audio, printing, suspend/resume, displays.
5. **Diagnostics bundle:** one command collects system report, relevant
   logs, versions, and the relevant troubleshooting page into a file a
   tester sends Fred. Better reports, less back-and-forth.
6. **Feedback intake in the desktop:** "Report a problem / fix this page"
   capturing program, version, and page automatically — no account.
   Tester Q&A answers are promoted into corpus pages; the thread then links
   to the page (Arch funnel + accepted-answer bookkeeping).

## 9. Writing and design guidance

- **Voice:** adopt Microsoft's public style rules as the base — bigger ideas,
  fewer words; write like you speak; get to the point fast; be brief;
  contractions; second person; sentence-case headings; scannable structure —
  then add the Tamlinux terminology glossary. One term per concept, enforced
  by prose lint (Vale), because consistency across 21 programs will not
  happen by accident.
- **HIG includes words:** button labels are verbs that predict the result,
  menu items follow one pattern, error messages follow problem/reason/fix,
  empty states teach. Design guidance and writing guidance are one document
  (Apple/GNOME HIG model), and every pattern links to the Ta component that
  implements it.
- **Plain limitations, labelled status:** proposal / decision / measured /
  untested are distinct labels, used in pages and in agent reports alike.
- **Accessibility documented as features,** including honest gaps:
  keyboard-only operation, large text, screen-reader status, IME status.

## 10. Production system

Documentation quality is a process outcome. The process:

1. **Docs as code:** plain-text source, same repo as the behaviour for
   reference; corpus repo for paths/explanation; reviewed in the same change.
2. **CI gates:** corpus builds · links resolve · metadata complete · prose
   lint + spell-check · examples extracted and run · search test questions
   return the right page first · generated reference matches code · no page
   past its staleness date in a release candidate.
3. **Freeze before release** so translators/reviewers can work; strings and
   scripted screenshots frozen with it.
4. **Ownership and patrolling:** every section has an owner; helpfulness
   votes and zero-result searches form the review queue; most-visited pages
   reviewed each release. With AI agents as authors, human correction
   intake ("fix this page") is the quality mechanism — Arch patrolling,
   mechanised.
5. **AI-agent protocol:** claim only assigned paths; dated/version-pinned
   claims with primary sources; sandboxes in learner sections only; a slice
   is done when it passes review and gates, not when it is written; never
   present a proposal as a decision or a stub test as a hardware result.
6. **Deletion is maintenance:** superseded pages archived with redirects;
   renamed things keep old names as search synonyms.

## 11. How we will know it is working

Northstar metric: **the fraction of real questions — from search logs,
tester reports, and support threads — answered correctly by the corpus,
offline, on the first try.** Supporting measures, reviewed per milestone:

- Search: success rate on the fixed question set; zero-result terms (target:
  shrinking, reviewed monthly).
- Currency: % of Tamlinux-own pages verified against the current version;
  stale-flagged pages in a release candidate (target: zero).
- Correctness: example pass rate in CI (target: 100%); generated-reference
  drift (target: zero by construction).
- Coverage: substantive pages vs glossary/bibliography ratio; median expert
  section length on substantive pages; every tam-* program at/above its
  §6 minimum.
- Learning: path completion, module check pass rates, capstone completions.
- Support: tester reports arriving with diagnostics bundle; questions whose
  answer should have been a page (each becomes a page or a search synonym).

Targets are proposals until Fred sets them; the measures themselves are not
optional. Documentation work is prioritised by this evidence, not by what is
fun to write.

## 12. Sequencing

Aligned with the corpus milestone plan (0.170.0 → 1.0.0); documentation
*system* work lands early because every later milestone depends on it:

1. **Foundations (0.170.0):** this northstar adopted; templates + metadata
   lint; style guide + Vale; search test set; staleness/ownership fields;
   help URI scheme defined.
2. **Tamlinux core (0.171.0–0.172.0):** install guide, desktop model,
   every tam-* program to its §6 minimum, generated reference pipeline,
   error-ID convention. The delta documented before the encyclopedia grows.
3. **Help in the desktop:** unified search, F1/"?" wiring, diagnostics
   bundle, Tips/What's New, first-week book. (Order vs milestones is
   Fred's call; value is highest for testers.)
4. **Expert depth pilot, then breadth (0.173.0 → 0.183.0):** deepen top
   pages to true expert level, then the subject milestones, with module
   checks added as paths mature.
5. **Mastery and currency (0.183.0 → 1.0.0):** competency map, placement,
   capstones, translation readiness, release gate: no stale own-pages,
   search tests green, examples green. 1.0.0 only on Fred's instruction.

## 13. Anti-patterns — explicitly not Tamlinux

- A second documentation home (wiki, separate website content, forum FAQ)
  that can diverge from the corpus.
- Help that opens a web page that may not match the installed version, or
  may not load offline.
- Reference with no tutorial; tutorials with no reference; glossary
  breadth masquerading as expert depth.
- Hand-maintained copies of generated facts; `--help`, man, and corpus
  listing different options.
- Screenshots of old versions; text baked into images.
- Secrecy, expertise ceilings, marketing voice, unlabelled proposals.
- Accounts, virtual agents, gamification, deflection funnels.
- Bespoke formats/viewers with one maintainer.
- "Documentation" that is a README, a changelog, and hope.

## 14. Checklist for any documentation change

Copy-paste gate for humans and agents. All boxes, or a recorded exception.

- [ ] Reader and purpose declared; one Diátaxis kind; depth stated
- [ ] Title and synonyms in the reader's words; search test still passes
- [ ] Tamlinux delta documented; generic material linked to Arch (P2)
- [ ] Facts dated/version-pinned, primary sources cited, status labelled
      (proposal / decision / measured / untested)
- [ ] Reference generated from code, or exception recorded (P4)
- [ ] Examples present, pasteable, and run in CI (P5)
- [ ] Warnings before steps; check after each step; what-can-go-wrong covered
- [ ] Metadata complete; owner and last-verified set; staleness flag clear
- [ ] Links resolve; related tutorial/how-to/reference/explanation linked
- [ ] Style lint clean; terminology matches glossary; limitations plain
- [ ] Accessible: semantic markup, alt text, keyboard/text-browser readable
- [ ] Works offline; no account; no network assumption (or stated exception)
- [ ] Superseded material deleted/archived with redirect, synonyms kept

## 15. Open decisions for Fred

Small, numbered, non-blocking — defaults in brackets are what work proceeds
under until decided otherwise.

1. Help URI scheme name and resolver owner: tam-pane, a help program, or
   Tam Guide? [Define scheme now; resolver in Tam Guide first]
2. Unified search location: compositor-level (everywhere) or a program?
   [Program first, compositor binding later]
3. First-week book audience: refurbished-laptop recipients, testers, or
   both with different paths? [Both, shared core]
4. Translation: which languages, if any, before 1.0.0 — or
   translation-ready only? [Ready only]
5. Metrics targets in §11: set numbers now or after one milestone of
   measurement? [Measure first]
6. Q&A home for tester questions that feed the corpus: GitLab issues,
   forum, or email? [GitLab, per migration plan]

---

## Appendix A. Evidence base in one table

| Job | Gold standard | Tamlinux takes |
|---|---|---|
| Wiki / how-to / troubleshooting | Arch Wiki | Link, don't duplicate; DRY, patrolling, currency process |
| Guided book to competence | Gentoo Handbook; Debian Administrator's Handbook | First-week book shape; protected, tested, versioned |
| Enterprise task docs | RHEL / SUSE modular | Self-contained task articles: context, prerequisites, steps, expected outcome, what can go wrong |
| Beginner manual | MX Linux Users Manual | Plain-language, graphical-tools-first, glossary |
| Scoped handbook | Void | Document the delta; defer to Arch openly |
| Structure | Canonical Diátaxis | Purpose axis, separate from depth axis |
| Built-in reference | man pages; Sway config man pages | Generated, version-matched, offline; section-5 config pages |
| Self-documenting program | Emacs / Vim | Help inside the program at the moment of confusion |
| Large GUI manual | Blender | One manual, versioned, offline, indexed, glossary |
| Design guidance | Apple HIG; GNOME HIG | Patterns + writing + accessibility, linked to components |
| Interface help | Apple Help-menu search; KDE What's This? | Unified search that runs things; contextual "?" |
| Learning architecture | Microsoft Learn | Paths/modules/units/checks, local progress, no gamification |
| Open docs production | Microsoft (PowerShell) | One source → web + on-machine; edit path on every page |
| Executable help | Microsoft troubleshooters | Troubleshooting pages that run their checks |
| Cautionary tales | NixOS fragmentation; Guix reference-only; GNOME Mallard/Yelp decay; Slackware scatter; Mint offline gap | One corpus; layered depth; boring toolchain; offline first |

## Appendix B. Companion reports (2026-12-21)

- `linux-distro-documentation-report-2026-12-21.md` — distributions, wikis,
  handbooks, built-in systems, gold-standard consensus.
- `desktop-program-documentation-best-practices-2026-12-21.md` — GNOME, KDE,
  other desktops, program exemplars, 20 best practices, per-program minimums.
- `apple-microsoft-documentation-ideas-2026-12-21.md` — Apple and Microsoft
  systems, ranked ideas to take and not take.
- Corpus state and plan: `tamlinux-knowledge-index-2026-12-21.*`,
  `tamlinux-knowledge-gaps-2026-12-21.md`,
  `tamlinux-knowledge-plan-2026-12-21.md` (milestones 0.170.0 → 1.0.0).

*This northstar is a living document. Amend it by recorded decision, with
the principle or section changed and why — the same discipline it asks of
every other page.*
