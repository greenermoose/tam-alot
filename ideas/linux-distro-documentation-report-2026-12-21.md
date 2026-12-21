# Linux Distribution Documentation: Wikis, Handbooks, and Built-In Help

> Research report received 2026-12-21 and kept unchanged below this note.
> Its verdicts are research judgments, not Tamlinux decisions: what was
> adopted is in docs/corpus-authoring.md, P07-P09, P21, P22 and the P24
> proposal (W70). Some sources are aggregators or AI-written summaries,
> so recheck a claim at its primary source before relying on it. Its
> Tamlinux figures are approximate: on 2026-12-21 there were 24 tam-*
> repositories, two with no program (tam-alot, tam-idol), and 45 path
> pages in Volume 1. GitLab Pages and a 0.170.0 documentation stage are
> not Tamlinux decisions.

**Prepared for Fred — 2026-12-21**
**Question:** Which Linux distributions have good documentation, how is it received, and is there a consensus "gold standard" by which others are measured?

## Executive answer

**Yes. For a wiki / how-to / troubleshooting corpus, the consensus gold standard is the Arch Wiki.** That phrase — "gold standard" — is used literally and repeatedly in reviews, distro comparisons, other distributions' own documentation, and community discussion. It is the documentation other distributions' users consult, other distributions point to, and at least one major distribution (Debian) has formally studied in order to imitate.

But "documentation" is not one job. Split by job, there are four gold standards, and no single distribution wins all four:

| Job | Gold standard | Why |
|---|---|---|
| **Wiki: configure / fix almost anything** | **Arch Wiki** | Breadth, currency, distro-agnostic usefulness, editorial discipline |
| **Book: guided install-to-competence** | **Gentoo Handbook** (Debian Administrator's Handbook close) | One coherent, hand-holding, end-to-end narrative |
| **Enterprise task documentation** | **RHEL and SUSE** (modular, jobs-to-be-done) | Professional technical writers, versioned, task-shaped, reviewed |
| **Built-in reference matching the installed system** | **man pages** (with Info for GNU tools) | Ships with the package, matches the installed version, works offline |
| **Beginner desktop manual** | **MX Linux Users Manual** (Mint's guide similar in intent) | A real printed-book-style manual for non-technical users |

The practical lesson, especially for Tamlinux: **do not try to beat the Arch Wiki at being the Arch Wiki.** Win a different job — the guided book / learning path (Gentoo/Debian model) plus exact built-in reference (man model) — and link out to Arch for generic Linux configuration, as Void, Manjaro derivatives, and others already do openly.

## Method and limits — read this first

- **Scope:** "All" distributions is not literally possible (600+ active). This report covers every major family and the derivatives people actually compare: Arch, Gentoo, Debian, Ubuntu, Fedora, openSUSE/SUSE, RHEL and clones, NixOS, Guix System, Alpine, Void, Slackware, Manjaro/EndeavourOS/Garuda, Linux Mint, Pop!_OS, MX/antiX. Derivatives mostly inherit their parent's documentation plus a thin layer of their own; where that is the story, it is stated.
- **Evidence:** distro documentation sites themselves, LWN reporting, Hacker News discussion, published reviews and comparisons, distributions' own admissions about their docs, and Reddit/HN sentiment aggregations. There is **no formal market survey** of documentation satisfaction across distros — no J.D. Power for wikis. Sentiment aggregators that summarise Reddit with AI are treated here as weak corroboration, never as sole proof. Where a claim rests only on community lore, it is labelled as such.
- **Currency:** Checked 2026-12-21. Several sources are dated; dates are given where they matter. Documentation quality moves — Ubuntu and Debian are both mid-revamp, SUSE and Red Hat both recently restructured.

## 1. The consensus: Arch Wiki

### What it is
MediaWiki since shortly after its 2004 founding; maintenance and translation teams since about 2010. More than 4,000 topic pages, close to 30,000 pages counting talk/redirect/help pages; 840,000+ edits by 86,000+ editors since 2006, averaging 2,000+ edits by about 300 active contributors a month (LWN, reporting the ArchWiki maintainers' DebConf25 talk). Offline packages exist in two forms Fred already knows: `arch-wiki-docs` (full HTML) and `arch-wiki-lite` (plain text, ~1/9 the size, `wiki-search`).

### Reception — the evidence for "gold standard"
- LWN: Arch is "especially well-known in the Linux community for two things: its rolling-release model and the quality of the documentation in the ArchWiki. No matter which Linux distribution one uses, the odds are that eventually the ArchWiki's documentation will prove useful." Debian invited the ArchWiki maintainers to DebConf25 to explain how they run it, and launched a Debian wiki revamp as a result. https://lwn.net/Articles/1032604/
- Hacker News, "best maintained how-to sites for Linux": top answers are the Arch Wiki, with comments such as "the helpfulness of the ArchWiki for people who don't use Arch can't be stated enough… It's (almost) like the MDN of Linux." Gentoo's wiki is named in the same thread as the other exemplar. https://news.ycombinator.com/item?id=26997498
- Distro comparisons routinely state it flatly: "The Arch Wiki is the best documentation in the Linux ecosystem… Users of other distributions consult it regularly." https://news.thetempleofdoom.com/article/linux/arch-vs-fedora-vs-ubuntu-choosing-your-daily-driver-in-2026
- Other distributions say it themselves. Vostok Linux (Void-based) tells its users: "ArchWiki is the gold standard of Linux documentation — period… useful for every Linux distribution, not just Arch." https://vostoklinux.org/wiki/about
- Void's own Handbook — itself well regarded — explicitly defers: "the Arch Wiki provides a fairly comprehensive outline of common Linux software configuration" and points readers there rather than duplicating it. http://mirror.accum.se/mirror/voidlinux/docs/print.html
- Reddit/HN sentiment aggregation (weak evidence, consistent direction): ArchWiki mentions ~93% positive; users of Debian, Fedora and Gentoo report using it as primary reference because it is largely distro-agnostic and explains *why*, in cookbook form.

### Why it wins — the maintainers' own account (via LWN)
1. **Comprehensive coverage**, not just Arch but important software running on it.
2. **Currency forced by rolling release:** every page must track the latest package, so staleness is visible and punished.
3. **Editorial discipline:** atomic edits with explanatory summaries; major rewrites announced on talk pages; DRY (a topic lives in exactly one place); "simple, but not stupid" — no excessive hand-holding, reader expected to follow links and learn; Arch-centric scope rule (if it doesn't work on Arch as-is, it isn't hosted), which keeps maintenance tractable.
4. **Patrolling:** watchers review changes, accuracy/dead-link templates flag problems, bots assist; maintainers mediate rather than write everything.
5. **Support funnel:** forums/IRC point askers to the wiki; if the answer isn't there, the asker is invited to add it. Documentation is the support system, not an adjunct.

### Weaknesses, also from the maintainers
- Contributing is hard to learn: DRY, page-splitting, style conventions, and MediaWiki markup ("antiquated… very weird and hard to understand both for humans and machines," no formal spec).
- Popularity-driven coverage: some pages untouched for years; reader cannot easily tell stale from current.
- Solutions found in forums may never reach the wiki.
- New threats: low-quality AI-generated contributions and scraper bots (the wiki sat behind Anubis for ~two months in early 2025).
- It assumes a willing, technical reader. It is a poor first document for a frightened beginner, and installation coverage is terse by design.

**Verdict: A+ for its job. The gold standard, uncontested in the wiki category.**

## 2. The book model: Gentoo and Debian

### Gentoo Handbook + Gentoo Wiki
Gentoo is the only distribution that routinely gets ranked **at or above** Arch — but for a different thing. The Handbook is a single, protected, official book that takes the reader by the hand from installation through Portage, USE flags, profiles, and daily administration. Handbook pages are not publicly editable; a Handbook project oversees them, non-trivial changes are changelogged and should be tested. The wider wiki (9,600+ pages, 766,000+ edits) covers everything else.

Reception:
- "Its documentation (the Handbook) is a course in itself." https://pablo.fail/theres-a-taste-for-everything
- "No other Linux Distribution has a centralized 'book' that takes you 'by the hand' from the installation process all the way to working with native software tools… that can compare to the Gentoo Handbook." The same reviewer contrasts Arch Wiki as generic "Linux wiki" with Gentoo's distro-specific depth. https://thanosapollo.org/posts/gentoo-beginning/
- Review aggregation: "widely rated among the best distro documentation anywhere… exceptionally thorough; favorably compared to Arch Wiki," with density/steepness for newcomers as the main con. https://shouldiuse.io/r/wiki-2
- Historical note: long-time users remember the pre-2008 Gentoo wiki as *the* gold standard, lost in a disk-array failure; "The Arch wiki is today's Gentoo wiki" is a recurring community line. Current opinion is split between "still great" and "surpassed by Arch," with Arch improving faster.

**Verdict: A for guided learning and distro-specific depth; dense, not for beginners. Co-gold-standard with Arch, different job.**

### Debian: great book, tired wiki, revamp underway
Debian's documentation is three things: the Installation Guide and Debian Reference (official manuals), the Debian Administrator's Handbook (Hertzog & Mas, free under CC BY-SA/GPL, case-study driven, "a masterpiece of clarity, detail and depth" per reader reviews; It's FOSS called it the best book for familiarising yourself with Debian or running it in production), and wiki.debian.org.

Reception is split exactly along those lines:
- Handbook: consistently praised, cohesive, book-shaped context that wikis lack. https://itsfoss.com/debian-administrators-handbook/ and https://debian-handbook.info/reviews
- Wiki: repeatedly called outdated and far behind Arch Wiki; "documentation kind of sucks for new users" in older comparisons; a 2023 review: "While the official Debian Administrator Handbook is good, the Debian Wiki is outdated and far lacking in comparison to the Arch Wiki." https://njcstudios.substack.com/p/open-source-saturday-linux
- Debian itself recognised this: hence inviting ArchWiki maintainers to DebConf25 and launching a wiki revamp (LWN, above). Debian's own "DontBreakDebian" page points new users to the manuals and Handbook first, plus man/apropos and `/usr/share/doc/<package>/README.Debian` — a sign the wiki is not the front door. https://wiki.debian.org/DontBreakDebian

**Verdict: Handbook A−; wiki C+ and being rebuilt. Best example of a distribution measuring itself against Arch and admitting the gap.**

## 3. The big mainstream distros

### Ubuntu / Canonical
Ubuntu has the largest *volume* of help in the ecosystem — official docs, Community Help Wiki, Tutorials, Ask Ubuntu, Discourse — and for years "documentation for everything" was a reason to choose it. But Canonical's own people now describe the desktop documentation as scattered across too many sites with no clear boundaries, much of it severely outdated, with unmaintained tooling: Ubuntu Help is a fork of GNOME's Mallard docs (19 Ubuntu pages merged into 307 GNOME pages), the Mallard/Yelp toolchain is unmaintained, and publishing required converting deb packages to HTML and committing them to a Bazaar repo. Result, in their words: documentation "moves very slowly, becomes outdated and misleading." https://discourse.ubuntu.com/t/desktop-docs-taking-a-new-direction/66580

The fix in progress is the most intellectually serious in the industry: Canonical adopted **Diátaxis** (tutorials / how-to guides / reference / explanation as four separate kinds of document) as the framework for all its documentation, with Sphinx/Read the Docs, CI checks for spelling/lint/broken links, and a deliberate split — official docs (engineering-maintained, supported use cases only) vs wiki (community, broad, low barrier). https://ubuntu.com/blog/diataxis-a-new-foundation-for-canonical-documentation and http://wiki.ubuntu.com/Ubuntu_documentation

**Verdict: B today, rising. Largest support community; docs historically fragmented, now the Diátaxis exemplar. Watch this space — if Canonical finishes, Ubuntu becomes the model for structure, not content.**

### Fedora
Fedora Docs (docs.fedoraproject.org) is a proper docs-as-code system: ~60 git repositories, AsciiDoc, Antora static generation, a four-eyes review policy (second reviewer required), style/accuracy/completeness checks, aim to respond to PRs within seven days. https://docs.fedoraproject.org/en-US/fedora-docs/contributing Reception is solidly positive but rarely superlative — comparisons typically place Fedora between Arch (best docs) and Ubuntu (largest community). Fedora also inherits Red Hat's documentation culture (below) without RHEL's paywall-adjacent portal.

**Verdict: B+. Professional, current, well-run; narrower and less deep than Arch/Gentoo, less beginner-shaped than Mint/MX.**

### openSUSE / SUSE
openSUSE documentation (doc.opensuse.org) plus the wiki has long been rated just behind Fedora (one comparison scored Fedora documentation 5/5, openSUSE 4.5/5). The interesting movement is on the enterprise side: SUSE Linux Enterprise 16 replaced monolithic hundreds-of-pages manuals with modular, topic-based "Smart Docs" articles — each self-contained with context, prerequisites, steps, examples, expected outcomes, and "what can go wrong" sections — driven by documentation surveys and usage data. https://www.suse.com/blog/sle-16-modular-documentation/

**Verdict: B+ (openSUSE), A− for enterprise task docs (SLE). SUSE/Red Hat modular-docs model is the enterprise gold standard.**

### RHEL, AlmaLinux, Rocky Linux
Red Hat's documentation is the professional benchmark: dedicated technical writers, peer-review and style guides published openly, modular documentation, and now a shift from monolithic guides to "Jobs To Be Done" organisation, unified TOC, version switching on the page, and better search — explicitly because users called the old docs a "wall of text." Customers rate the writing helpful, well-written and thorough; presentation was the complaint. https://www.redhat.com/en/blog/next-evolution-red-hat-documentation-here Alma and Rocky largely point to RHEL docs plus their own wikis/forums, which works because they are bug-compatible rebuilds.

**Verdict: A− for enterprise administration; not a learning environment, and some content sits in the Customer Portal.**

## 4. Declarative distros: powerful systems, weak documentation reputation

### NixOS
The cautionary tale. Nix/NixOS is widely admired as technology and widely criticised for documentation — "famously awful documentation," "actively hostile to new contributors/users," cryptic errors, and at least five documentation homes (Nix Pills, official wiki, unofficial wiki, Nix Manual, nix.dev) that critics say should be consolidated. https://nsf.name/blog/nixos-considered-harmful/ A two-year user: "to understand how a service or an option works, it is very often necessary to read the source code… The wiki is rarely up to date, mixes versions without specifying which." https://remy.grunblatt.org/nix-and-nixos-my-pain-points.html Recent Discourse threads show the same pattern continuing: official docs get people started, then gaps, pre-flake vs flake incompatibilities, and undocumented architectural patterns force users to blogs, Discourse, or LLMs. The searchable NixOS options reference is genuinely good as *reference*; it is the learning path that fails.

**Verdict: C. The clearest proof that a brilliant system with fragmented docs loses users to a simpler system with great docs.**

### GNU Guix System
Better than Nix, same family of problem. One big Reference Manual (Texinfo, so also an Info manual on the system), plus a Cookbook with tutorials/how-tos in six languages, added after DistroWatch criticised limited documentation. Reception: "much much better than Nix's" but ~90% reference, reference lacking detail (return values, what a boolean does when off), concepts mixed into reference, fundamental concepts unexplained. https://rendaw.gitlab.io/blog/3c38052a1eb3.html Community sentiment: extensive but hard to navigate, overwhelming for quick how-tos.

**Verdict: C+. Single-source manual is the right instinct; needs Diátaxis separation — tutorials and explanation pulled out of the reference.**

## 5. Minimal / independent distros

### Void Linux
The Void Handbook is a model of scope discipline: it states plainly that it is *not* an extensive guide to common Linux software, only how Void differs, links to man pages wherever possible instead of copy-paste configuration, and defers generic configuration to the Arch Wiki. A local copy installs via the `void-docs` package. Reviewers note Void and Arch share "strong documentation cultures" with different structures. http://mirror.accum.se/mirror/voidlinux/docs/print.html

**Verdict: A− within its declared scope. The best example of "document only your delta, link to the gold standard for the rest." Directly relevant to Tamlinux on an Arch rootstock.**

### Alpine Linux
Wiki-based, container/embedded-focused. Reception: documentation "isn't the best for desktop usage… missing a bit of stuff but still pretty good"; desktop is not the priority and the docs reflect that. https://jesse.lawton.nz/articles/alpine-linux-review.html For its core jobs (apk, OpenRC, diskless mode, containers) the wiki is adequate and terse in a way its audience likes.

**Verdict: B− for its niche, C for desktop. Honest reflection of priorities.**

### Slackware
Good-quality documentation, scattered: SlackBook (Revised edition effectively untouched for ~21 years, now being converted to Markdown), SlackDocs wiki (docs.slackware.com, DokuWiki, staff-reviewed submissions, core namespaces editor-only), plus material on the installation DVD. The documentation project's founding motivation, in 2012, was explicitly that "having a centralized source of documentation much like the ArchWiki would be very beneficial." https://blog.slackware.nl/slackware-documentation-project/

**Verdict: B− content, C discoverability. Another data point for Arch as the measuring stick.**

## 6. Beginner and derivative distros

### Linux Mint
User Guide (book-style, ~100 pages historically, now web docs), documentation site, and a famously helpful forum. Weakness found by its own users: offline help. If networking breaks, a beginner has man pages (which beginners don't know exist) and little else; the Welcome screen documentation link needs a connection. https://forums.linuxmint.com/viewtopic.php?p=1492853

**Verdict: B+ online for beginners; offline story weak — exactly the failure mode Tamlinux's on-machine corpus can beat.**

### MX Linux / antiX
The MX Users Manual is the standout beginner document in Linux: a large volunteer-written, versioned, translated manual that walks new users through obtaining, installing, configuring for their hardware, and daily use, preferring graphical tools, with a glossary, and the wiki/forum for detail. https://raw.githubusercontent.com/MX-Linux/mx-docs/master/mxum_en.pdf

**Verdict: A− for beginner desktop manual. The model if Tamlinux ever needs a "first week" book.**

### Manjaro, EndeavourOS, Garuda (Arch derivatives)
Each has its own wiki (Manjaro's is the largest; EndeavourOS wiki is well liked; Garuda's is smaller), but all three effectively inherit the Arch Wiki for anything generic, and their users are routinely sent there. Their documentation problem is the opposite of NixOS: not fragmentation of their own making, but the seam between "Manjaro-specific" and "Arch-generic," plus forum friction when Arch users decline to support derivatives.

**Verdict: B as a layer; A by inheritance. Proof that grafting onto Arch grafts you onto its documentation too — Tamlinux's rootstock advantage.**

### Pop!_OS
System76 support docs: clean, task-shaped articles (drivers, encryption, recovery), well received for the hardware it ships on, thin beyond it. **Verdict: B, narrow scope done well.**

### Everyone else
Elementary, Zorin, Solus, elementary-style curated distros: polished help centres, small scope. Hundreds of small distros: a wiki page, a forum, and links to their parent. The pattern is universal — **documentation quality tracks community size and editorial discipline, not technical merit.** NixOS and Guix are the exceptions that prove it from the other direction.

## 7. Built-in documentation systems (on the machine)

Every distro ships the same layered system, inherited from Unix/GNU/freedesktop. Reception differs by layer:

| Layer | What it is | Reception |
|---|---|---|
| `cmd --help` | Built-in option summary | Universally used to *recall*; inconsistent format |
| **man pages** (`/usr/share/man`, sections 1–9) | Reference for commands, config files, syscalls, formats; ships with package, matches installed version, offline | **Gold standard for reference.** Terse, complete, standard structure since the 1970s; "always match the version installed on your system — unlike random web pages." Weakness: bury the example you need under fifty options; no learning path |
| **GNU Info** (`/usr/share/info`, Texinfo) | Book-style hyperlinked manuals for GNU tools | Deepest content for coreutils/bash/Guix etc.; navigation "feels awkward," widely disliked UI, many distros don't install `info` by default on minimal images |
| `help` (shell builtin) | Bash builtins (`cd`, `export`…) | Necessary, invisible to beginners |
| `/usr/share/doc/<package>/` | READMEs, changelogs, example configs, `README.Debian`-style distro notes | Under-discovered gold; where distro-vs-upstream differences live |
| `apropos` / `whatis` | Search man page descriptions | The discovery layer; depends on `mandb` index being built |
| **tldr / tealdeer, cheat** | Community example-first cheat sheets | Loved for examples; explicitly not official, not exhaustive; "shows how, man explains why" |
| **GNOME Help (Yelp, Mallard)** | Graphical help browser, `/usr/share/help`, F1 in apps; reads Mallard, DocBook, man, info, HTML | Good idea, decaying toolchain — Canonical calls Mallard/Yelp tooling unmaintained and unsuitable for the containerised ecosystem |
| **KDE Help Center** | KDE equivalent, DocBook-based, searchable index of app help + man/info | Similar story: works, rarely the reason anyone chooses a distro |
| Offline wiki packages | `arch-wiki-docs` / `arch-wiki-lite`, `void-docs`, Debian doc packages | Rare and prized; Arch is the only major distro whose full wiki is a first-class offline package in two sizes |

Two structural observations:
1. **The built-in system is reference-only.** Nothing on a stock Linux machine teaches — no tutorials, no explanation layer, no learning path. That gap is precisely what wikis (Arch), handbooks (Gentoo), and Tamlinux's knowledge corpus exist to fill.
2. **Minimal/container images strip documentation** (Ubuntu minimized images need `unminimize`; minimal Alma/Fedora may lack `info` and `man-pages`). The trend in cloud images is anti-documentation; a desktop for old computers with no guaranteed network should trend the other way.

## 8. Rankings summary

Grades are for documentation only, judged against the job each distro claims to do, weighted by reception evidence above. They are judgement, not measurement.

| Tier | Distros | Documentation character |
|---|---|---|
| **S — gold standard** | Arch (wiki), Gentoo (handbook+wiki) | Measured against by everyone else |
| **A — excellent** | RHEL/SUSE (enterprise), MX (beginner manual), Void (scoped handbook), Debian Handbook alone | Best in a defined job |
| **B — good** | Fedora, openSUSE, Ubuntu (rising), Mint, Manjaro/Endeavour (by inheritance), Pop!_OS, Alpine (in niche), Slackware content | Solid, with a named weakness |
| **C — weak for their ambition** | Debian wiki (revamping), NixOS, Guix, Alpine desktop, Slackware discoverability, Mint offline | Fragmented, outdated, or reference-only |

## 9. What this means for Tamlinux

Fred's stated goal for the Tamlinux knowledge corpus — empower a reader to become a PhD-level expert about anything on their Tamlinux workstation — is **more ambitious than any distribution's documentation**. Arch Wiki is a superb cookbook/reference; Gentoo Handbook is a superb course to competence; neither attempts expert depth across the whole workstation. That is open territory, and also a warning: the two failure modes that destroy documentation reputations are both visible in this survey.

1. **Fragmentation (NixOS, old Ubuntu, Slackware).** Five homes, mixed versions, no front door. Tamlinux already has the antidote in hand: one corpus, on the machine, in a text browser, with learning paths. Keep it one corpus. Every additional documentation home (website, wiki, GitLab pages) must be a *view* of the corpus, never a second source.
2. **Reference-only (Guix, man pages).** Depth without a path overwhelms. Diátaxis is the proven sorting tool: tutorials, how-tos, reference, explanation kept separate. Tamlinux's novice/learner/expert sections are a different, compatible axis (depth); Diátaxis is about purpose. A page can be expert-depth *and* clearly one of the four kinds.
3. **Document the delta, link to Arch (Void model).** Tamlinux is grafted on Arch. Generic Linux configuration is already documented to gold standard; duplicating it creates a maintenance debt that will go stale. Tamlinux's own pages (tam-pane, tags, Ta, Lua surface, install) are where the corpus must be complete and current — the current gap analysis shows that is exactly where it is thinnest.
4. **Currency is a system, not a virtue (Arch model).** Arch stays current because rolling release punishes staleness and because patrolling, accuracy templates, DRY, and atomic edits are process, not hope. For an AI-agent-written corpus, the equivalents are: dated/version-pinned claims, primary sources, a staleness flag a reader can see, and a review gate before a milestone version is declared — most of which the 0.170.0 plan already specifies.
5. **Offline is a differentiator (Mint's weakness, Arch's strength).** A refurbished laptop with broken Wi-Fi and a complete on-machine corpus is a story no mainstream distro can tell. `arch-wiki-lite` proves readers value a small, searchable, console-readable corpus; Tam Guide in a text browser is the same bet, with teaching added.
6. **The beginner book is a separate artefact (MX/Gentoo model).** If Tamlinux wants non-technical testers, a short, linear, hand-holding "first week" manual will do more than another thousand expert pages. It can be generated from / linked into the corpus, but its shape is a book, not a wiki.

**Bottom line:** Yes, there is a consensus gold standard — the Arch Wiki for wiki-style documentation, with the Gentoo Handbook as co-standard for guided learning. Every other distribution is, explicitly or implicitly, measured against one of those two. Tamlinux should not compete with either on their ground; it should stand on Arch's documentation, borrow Gentoo's book shape and Canonical's Diátaxis sorting, keep man-page exactness for its own reference, and win the one job nobody else is attempting: expert depth, offline, on the machine.

## Sources

- LWN, "Arch shares its wiki strategy with Debian" — https://lwn.net/Articles/1032604/
- Hacker News, best maintained how-to sites for Linux — https://news.ycombinator.com/item?id=26997498
- Arch vs Fedora vs Ubuntu comparison — https://news.thetempleofdoom.com/article/linux/arch-vs-fedora-vs-ubuntu-choosing-your-daily-driver-in-2026
- Vostok Linux on ArchWiki — https://vostoklinux.org/wiki/about
- Void Handbook — http://mirror.accum.se/mirror/voidlinux/docs/print.html
- Gentoo Handbook praise — https://thanosapollo.org/posts/gentoo-beginning/ ; https://pablo.fail/theres-a-taste-for-everything ; https://shouldiuse.io/r/wiki-2
- Debian Administrator's Handbook reviews — https://itsfoss.com/debian-administrators-handbook/ ; https://debian-handbook.info/reviews ; Debian wiki criticism — https://njcstudios.substack.com/p/open-source-saturday-linux ; https://wiki.debian.org/DontBreakDebian
- Ubuntu desktop docs direction — https://discourse.ubuntu.com/t/desktop-docs-taking-a-new-direction/66580 ; Diátaxis at Canonical — https://ubuntu.com/blog/diataxis-a-new-foundation-for-canonical-documentation ; docs vs wiki — http://wiki.ubuntu.com/Ubuntu_documentation
- Fedora Docs contributing — https://docs.fedoraproject.org/en-US/fedora-docs/contributing
- SUSE modular docs — https://www.suse.com/blog/sle-16-modular-documentation/
- Red Hat documentation evolution — https://www.redhat.com/en/blog/next-evolution-red-hat-documentation-here
- NixOS documentation criticism — https://nsf.name/blog/nixos-considered-harmful/ ; https://remy.grunblatt.org/nix-and-nixos-my-pain-points.html
- Guix documentation review — https://rendaw.gitlab.io/blog/3c38052a1eb3.html
- Alpine review — https://jesse.lawton.nz/articles/alpine-linux-review.html
- Slackware documentation project — https://blog.slackware.nl/slackware-documentation-project/
- Linux Mint offline help — https://forums.linuxmint.com/viewtopic.php?p=1492853
- MX Linux Users Manual — https://raw.githubusercontent.com/MX-Linux/mx-docs/master/mxum_en.pdf
- Built-in help layers — https://enterprisecampus.net/courses/linux/02-02-getting-help-and-documentation ; https://jayanthappalla.com/linux-handbook/chapters/00-first-steps/04-getting-help/
- Yelp — https://en.wikipedia.org/wiki/Yelp_(software)
