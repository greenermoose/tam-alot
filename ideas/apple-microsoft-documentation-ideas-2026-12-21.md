# How Apple and Microsoft Handle Documentation and User Help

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
Third companion report, after Linux distributions and desktops/programs. Question: what do Apple and Microsoft do, and which ideas are worth taking (for Tamlinux)?

## Executive answer

Apple and Microsoft are opposite documentation philosophies, and each is best at what the other is worst at.

- **Apple: documentation as product design.** One voice, ruthlessly curated, minimal, integrated into the interface itself — the Help menu that searches menus, the Tips app, the user guide that matches your exact OS version, support that ends in a human at a Genius Bar. Superb for ordinary users; thin and secretive for developers and experts, who have complained for years that API documentation is generated, terse, and missing the architectural "why."
- **Microsoft: documentation as an open, industrial-scale product.** Microsoft Learn (training paths, modules, knowledge checks, certification), support articles, Q&A, and developer docs largely written in Markdown in public GitHub repositories that anyone can edit. Superb for developers, administrators, and learners; sprawling and confusing for ordinary users, who face overlapping portals, renaming products, and a support funnel designed to deflect them to a virtual agent.

**For Tamlinux, take Apple's interface integration and Microsoft's learning architecture and openness — and neither company's secrecy, account-gating, or deflection funnel.** Tamlinux's corpus already resembles Microsoft Learn's ambition (paths to expertise) more than Apple's user guide; what it lacks is Apple's last-mile integration into the desktop itself.

## 1. Apple

### User help
- **Help menu in every app, with search.** The Finder and most apps have a Help menu; typing in its search field lists both help topics *and menu items* — hover a result and an arrow points to the actual menu command; press Return and it runs. Shortcut: Command-Shift-/. This is, quietly, one of the best help features in any desktop: it answers "where is that command?" at the moment of confusion, without the user knowing the command's name in advance — search is by approximate words. https://support.apple.com/en-sg/guide/mac-help/hlpvw003/11.0/mac/11.0
- **Contextual help buttons:** a "?" button in preference panes and dialogs opens help about exactly that pane.
- **User guides per product and OS version:** Mac User Guide, iPhone User Guide, etc., readable on the web, in the **Tips app**, and historically as free books in Apple Books. Every app that ships with the Mac includes built-in help via its Help menu. The guide matches the installed OS version — the versioning discipline Linux desktops mostly lack.
- **Tips app:** curated short lessons and "what's new" for the installed version, searchable, also the container for all user guides. Onboarding as a permanent, revisitable app rather than a first-run wizard you can never see again.
- **Apple Support:** support.apple.com articles (short, task-shaped, heavily illustrated, one problem per article), the Apple Support app (knows your devices, guided fixes, chat, booking), Apple Diagnostics and System Report for hardware, AppleCare phone support, Genius Bar in person, Today at Apple classes in stores, short support videos. Support is a *service with humans at the end of it*, funded by hardware margins.
- **Accessibility as a documented feature set:** dedicated accessibility support pages and specialist support lines; VoiceOver etc. documented as first-class features, not afterthoughts.
- **Siri / Apple Intelligence** now answers product questions ("How do I take a screenshot on a Mac?") — help as conversation, grounded (in principle) in the same guides.

### Developer documentation
- **Human Interface Guidelines:** the original and still the reference HIG — design principles, components, patterns, writing, accessibility, per platform, with design resources (templates, SF Symbols). GNOME's HIG is explicitly in this lineage.
- **DocC:** documentation compiler that turns Markdown-based comments in Swift source into API reference, articles, and **interactive step-by-step tutorials**; cross-symbol linking, code listings, asides. Sample code library of hundreds of downloadable projects; WWDC session videos with transcripts; Develop in Swift / SwiftUI Tutorials (build the Landmarks app) as structured beginner tracks. https://developer.apple.com/documentation/docc
- **Availability annotations:** every API page states which OS versions introduced/deprecated it — small feature, huge practical value.

### Weaknesses
- **Developer depth and secrecy.** Long-standing developer complaint: documentation declined as yearly OS releases accelerated; much is generated from inline comments ("Flargles the narg" definitions that repeat the name); architectural/design-intent explanation is missing; good material languishes in an archived library that never migrated to the new system. Internal secrecy means even Apple engineers struggle to get overviews. Hacker News comparisons repeatedly rate Microsoft's .NET documentation far above Apple's API docs. https://news.ycombinator.com/item?id=27492268 ; https://news.ycombinator.com/item?id=21376744
- **Expertise ceiling:** user guides deliberately hide complexity. There is no Apple equivalent of a man page, an Arch Wiki, or a PhD-level corpus; power users are served by third parties.
- **Online dependence and control:** help increasingly assumes connectivity and an Apple Account; community forums were closed (read-only November 2026 per reports), removing the user-to-user layer Apple never much liked.
- **One voice means one viewpoint:** no community correction mechanism; if Apple hasn't documented it, officially it doesn't exist.

**Grades:** ordinary-user help A; design documentation A; developer reference B−; expert/architectural documentation C; openness D.

## 2. Microsoft

### User help
- **support.microsoft.com:** a vast article library for Windows, Microsoft 365, Surface, Xbox — plain language, screenshots, error-code search ("0x80070005"). Articles are the first stop the **Get Help app** (built into Windows) searches; Get Help combines articles, guided fixes, virtual agent, and escalation to chat/callback in one hub. Settings pages carry "Get help" links in context.
- **Tips app** (Windows): short illustrated feature guides — Apple's idea, adopted.
- **Troubleshooters:** automated diagnostic/repair wizards for network, audio, printing, Bluetooth, Windows Update, etc. — documentation that *executes*: instead of telling the user to check ten settings, the troubleshooter checks them. The best idea in Windows help.
- **Quick Assist:** remote help from a trusted person, built in.
- **Microsoft Q&A / Community:** user-to-user answers with accepted-answer marking and Microsoft engineer/MVP participation; answers feed back into articles.
- **Feedback Hub:** structured bug/feature reporting from inside Windows, with categories and upvoting — the support funnel's intake valve.

### Learning and developer documentation — the real strength
- **Microsoft Learn:** free training organised as **learning paths** (collections around a role or technology) → **modules** (one topic) → **units** (short pages with text, video, exercises, knowledge checks), with progress tracking, achievements, and certification exams at the end. This is a curriculum architecture, not a pile of articles — the closest commercial analogue to Tamlinux's learning paths, at enormous scale. (Caveat: the free Azure sandboxes that made exercises hands-on without an account were removed; exercises now need your own subscription.) https://learn.microsoft.com/en-us/answers/questions/5921949/how-to-learn-from-this-site-please-guide-in-detail
- **Docs as open source:** much of Learn's documentation (PowerShell, .NET, Azure, Windows) lives in public GitHub repositories in Markdown; every page has an edit/feedback path ("Was this page helpful?"), community pull requests are reviewed and merged, and content is translated into 17+ languages for PowerShell alone. PowerShell is the exemplar of single-sourcing: the same Markdown source publishes to learn.microsoft.com *and* to the updatable `Get-Help` system on the machine (`Update-Help`), in versioned folders per release. https://learn.microsoft.com/en-us/powershell/scripting/community/contributing/get-started-writing?view=powershell-7.5
- **API reference with examples:** .NET API browser pages carry summaries, code snippets, and member lists — the standard Apple is unfavourably compared against.
- **Microsoft Writing Style Guide, public:** voice principles ("bigger ideas, fewer words; write like you speak; get to the point fast; be brief"), sentence-case headings, contractions, second person, scannable structure — published for anyone to adopt, and widely adopted across the industry. Fluent 2 content-design guidance extends it into UI text: plain language, descriptive link text, no directional terms ("above/below"), alt text. https://learn.microsoft.com/he-il/style-guide/top-10-tips-style-voice ; https://fluent2.microsoft.design/content-design

### Weaknesses
- **Sprawl and naming churn:** docs split across Learn, support, GitHub, old TechNet, blogs, with unclear authority; product renames (Azure AD → Entra ID) leave mixed naming everywhere; tutorials reference outdated UI. Users say so, on Microsoft's own Q&A. https://learn.microsoft.com/en-us/answers/questions/5845988/why-is-the-microsoft-ecosystem-so-sh*t-broken-prod
- **Deflection funnel:** Get Help's virtual agent and account-gated support are experienced as obstacles between the user and a human; support quality is the complaint, not article quality.
- **Gamification and accounts:** points, badges, sign-in to track progress — engagement mechanics that serve Microsoft's funnel, not the learner.
- **Scale without curation:** when everything is documented, finding the authoritative page is the problem. Search quality, not content volume, is the bottleneck.

**Grades:** developer/admin documentation A; learning architecture A; ordinary-user help B; openness A−; curation/findability C+; human support C.

## 3. Ideas worth taking — ranked for Tamlinux

### From Apple
1. **Help search that finds commands and settings, and points at them.** A Tamlinux equivalent: one search (in tam-pane or a help program) over corpus pages, every program's commands, every setting, and every keyboard shortcut — selecting a result opens the page *or runs/opens the thing*. This single feature would do more for usability than another thousand corpus pages. It is also feasible: commands/settings/shortcuts are enumerable from the programs themselves.
2. **Contextual "?" everywhere:** every settings pane, dialog, and error carries a help link to the exact corpus page. (Already proposed in the previous report; Apple proves it at scale.)
3. **Tips / What's New as a permanent app:** short lessons for the installed Tamlinux version, revisitable, searchable — onboarding that doesn't evaporate after first run. For refurbished-laptop recipients, this is the difference between a machine they explore and one they fear.
4. **Version-matched user guide, offline:** the guide for *this* Tamlinux version, on the machine, in the corpus — never "latest" from the web.
5. **Diagnostics bundle:** one command/program that collects system report + relevant logs + a corpus troubleshooting page, producing a file a tester can send Fred. Apple Diagnostics + System Report, minus the Genius Bar. This directly serves the tester programme: better bug reports, less back-and-forth.
6. **HIG with writing guidance:** Tamlinux design guidance that includes words — button labels, error messages, terminology glossary — not just layout. Consistency of language across 21 tam-* programs will not happen by accident.
7. **Availability/version annotations** on corpus reference pages: "since Tamlinux 0.x; changed in 0.y."
8. **Sample projects, not just snippets:** a small number of complete, runnable example setups (a Lua tag layout, a tam-grid workbook, a backup script) that the corpus tutorials build and CI verifies. Apple's sample-code library is why developers forgive its reference docs.

### From Microsoft
9. **Learning-path architecture:** paths → modules → units, with a knowledge check / exercise at the end of each module and visible progress. Tamlinux's 44 paths are the skeleton; Microsoft shows the unit size (minutes, not chapters), the check-for-understanding pattern, and role-based paths ("new Tamlinux user," "refurbisher," "Lua scripter," "compositor hacker"). Skip points/badges; keep progress and checks. This is the single most transferable idea for the PhD-level goal, because it turns a corpus into a curriculum.
10. **Executable documentation — troubleshooters:** corpus troubleshooting pages that can *run* their checks: "Wi-Fi not working" page with a button/command that runs the diagnostic steps and reports results in place. Tamlinux's tam-sandbox is already a step toward this; Microsoft's troubleshooters show the user-facing shape.
11. **Open docs with an edit path on every page:** "Fix this page" linking to the corpus source, "Was this helpful?" feeding a review queue. With AI agents writing the corpus, human correction intake is the quality mechanism — Arch's patrolling, mechanised.
12. **Single-source to the machine:** PowerShell's model — one Markdown source publishing to web *and* to on-machine help — is exactly the corpus/website relationship proposed earlier. Microsoft proves it works at scale, in versioned folders, translated.
13. **A public style guide, enforced by lint:** adopt Microsoft's voice rules wholesale as a starting point (they are free, tested, and better than inventing one), then add Tamlinux terminology. Enforce with Vale in the corpus lint step already planned.
14. **Q&A with accepted answers feeding the corpus:** tester questions answered once, then promoted into corpus pages, with the Q&A thread linking to the page thereafter. The Arch support funnel, with Microsoft's accepted-answer bookkeeping.
15. **Feedback intake inside the desktop:** one "Report a problem / suggest" entry that captures context (program, version, page) automatically — Feedback Hub without the account.

### From both
16. **Search quality as a first-class feature:** both companies learned that volume without findability fails. Corpus search should be tested like code: a fixed set of real questions ("how do I move a window to another monitor") that must return the right page first, run in CI.
17. **Accessibility documentation as features:** document Tamlinux's accessibility story (keyboard-only operation, large text, screen reader status) honestly, including what doesn't work yet. Apple shows it is a selling point; honesty about gaps is the free-software version.

## 4. Ideas not worth taking

- **Apple's secrecy and expertise ceiling.** Tamlinux's whole premise is the opposite: expert depth, inspectable system. Do not hide complexity; layer it (novice/learner/expert already does this).
- **Online-only, account-gated help.** Refurbished laptops, broken Wi-Fi, no account: help must work offline with no sign-in. Both companies' funnels assume the opposite.
- **Microsoft's deflection funnel and virtual agent.** A chatbot between a tester and Fred destroys the tester relationship Tamlinux is trying to build. Direct, human, small-scale is the advantage; keep it.
- **Gamification (points, badges, streaks).** Progress tracking yes; engagement mechanics no. They optimise for the platform, not the learner.
- **Portal sprawl and renaming churn.** One corpus, one website rendering, stable names. Every additional documentation home is a future NixOS-style fragmentation story.
- **Marketing voice in help.** Apple's guide voice is pleasant but evasive about limitations; Microsoft's is better. Tamlinux help should state what doesn't work, plainly — that honesty is what Arch Wiki users trust.

## 5. Synthesis for Tamlinux

| Layer | Apple model | Microsoft model | Tamlinux synthesis |
|---|---|---|---|
| Find help | Help-menu search finds commands | Get Help searches articles | One search over corpus + commands + settings + shortcuts; result opens page or runs command |
| Learn | Tips app, user guide | Learn paths/modules/checks | Corpus paths with module checks + Tips/What's-New app per version |
| Fix | Diagnostics, Genius Bar | Troubleshooters, Q&A | Executable troubleshooting pages + diagnostics bundle sent to Fred |
| Reference | Generated, terse | Generated + examples, open | Generated from code, with tested examples, version-annotated |
| Improve | Closed, one voice | Open repo, edit button, feedback | Open corpus, fix-this-page, helpfulness votes into review queue |
| Style | HIG + house voice | Public style guide + lint | Adopt Microsoft voice rules + Tamlinux glossary, Vale-enforced |

**Bottom line:** Apple teaches that help is part of the interface — searchable commands, contextual links, a Tips app, diagnostics, one consistent voice. Microsoft teaches that documentation is a product with a curriculum architecture, an open repository, a style guide, and a feedback loop. Tamlinux can take both lessons because its corpus is already the single source both companies had to build organisations to approximate. What it must not take is the part both companies share: help as a funnel toward accounts, services, and deflection. For a desktop whose users are testers and refurbished-laptop recipients, help that works offline, tells the truth about limitations, and ends with a human who knows your name is not a limitation — it is the differentiator.

## Sources

- Apple built-in help / Help menu search — https://support.apple.com/en-sg/guide/mac-help/hlpvw003/11.0/mac/11.0
- Apple Mac resources, Tips, diagnostics, support — https://support.apple.com/en-asia/guide/macbook-air/apd7bd1310b3/mac
- Apple DocC — https://developer.apple.com/documentation/docc ; developer documentation portal — https://developer.apple.com/documentation
- Criticism of Apple developer docs — https://news.ycombinator.com/item?id=27492268 ; https://news.ycombinator.com/item?id=21376744
- Microsoft Learn structure — https://learn.microsoft.com/en-us/answers/questions/5921949/how-to-learn-from-this-site-please-guide-in-detail
- PowerShell docs single-sourcing / contributing — https://learn.microsoft.com/en-us/powershell/scripting/community/contributing/get-started-writing?view=powershell-7.5 ; https://devblogs.microsoft.com/powershell/updating-help-for-older-versions-of-powershell/
- Microsoft Writing Style Guide — https://learn.microsoft.com/he-il/style-guide/top-10-tips-style-voice ; Fluent content design — https://fluent2.microsoft.design/content-design
- Windows Get Help / troubleshooters / Tips — https://dev.to/anointed_6b54581b93b80677/how-to-get-help-in-windows-11-10-20-easy-methods-20262027-18ej
- Criticism of Microsoft docs sprawl — https://learn.microsoft.com/en-us/answers/questions/5845988/why-is-the-microsoft-ecosystem-so-sh*t-broken-prod
