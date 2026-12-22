# P16 · PH14 Programming craft

**Status:** Ready to start; slices below (corpus `0.169.7`).

## Goal

The reader can build, debug and ship software on the workstation.

## Versions

Assigned at landing. Work items:

- Version control: the Git model, branches, recovering from mistakes,
  collaboration, signing (a Git glossary page exists; no teaching page).
- Debugging and profiling: gdb, strace, perf, sanitizers, core dumps,
  flame graphs, memory debugging.
- Build systems: Make, Meson, CMake, Ninja, reproducible builds; Grow's
  `make` and `make install` as the Tamlinux case.
- Arch packaging: PKGBUILD, makepkg, AUR, signing, maintaining a package,
  self-retiring local patches. The Nix page already says Nix is retired.
- IPC and services: D-Bus, sockets, writing a daemon, systemd user
  services.
- Testing and fuzzing: unit, property and fuzz tests; coverage limits.
- Languages a reader meets: Python, Rust, Go and shell as a full
  subject, and when each earns its place; a compiler-internals primer.

## Slices

Ready to run; the shared rules are in P07, "Ready slices".

### CS02 — Git

- **Status:** done 2026-12-22, 0.187.0 (W95)
- **Who:** agent
- **Needs:** nothing
- **Reader can then:** record work, read history, and get back a commit
  or file they thought was lost.
- **Claim:** the pages below, `knowledge/programming/index.html`, the Git
  glossary entry, new bibliography pages, manifests if needed, version
  files, ROADMAP, this plan and `work/`.
- **Pages (new, under knowledge/programming/version-control/):**
  1. index.html — hub.
  2. git-model.html — objects, commits, branches and the index, seen
     with `git cat-file` and `git log --graph`.
  3. everyday-git.html — status, diff, commit, branch, merge, remote.
  4. recovering-work.html — restore, revert, reset, reflog; which of
     these can destroy uncommitted work.
- **Sources:** gittutorial(7), gitrevisions(7), git-reflog(1) and
  gitcore-tutorial(7) as installed.
- **Exercise (run with Git 2.56.1, W93):** in a scratch repository make
  two commits, `git reset --hard HEAD~1`, find the lost commit in
  `git reflog`, and `git branch rescue 'HEAD@{1}'`. The check is that
  the branch names the original commit hash.
- **Leave out:** hosting services, signing, rebase workflows beyond a
  pointer.
- **Done when:** the exercise runs as printed; every command that can
  lose work carries its warning before the step; lint and corpus-check
  pass; the reviewer block is filled.

### CS04 — Debugging with gdb and a core dump

- **Status:** todo
- **Who:** agent
- **Needs:** nothing
- **Reader can then:** take a crashing C program to the line and the
  bad value that crashed it.
- **Claim:** the pages below, `knowledge/programming/index.html`, the gdb
  glossary entry, version files, ROADMAP, this plan and `work/`.
- **Pages (new, under knowledge/programming/debugging/):**
  1. index.html — hub, and which tool answers which question.
  2. debugger.html — breakpoints, stepping, backtraces and variables.
  3. core-dumps.html — what a core holds, who saves it, limits, and
     debug symbols.
- **Sources:** gdb(1) and the GDB manual, core(5), coredumpctl(1).
- **Exercise (run with GDB 18.1, W93):** compile a small program that
  reads through a null pointer with `gcc -g -O0`; run it in gdb, read
  `bt`, write a core with `generate-core-file`, and open that core
  again. Both backtraces name the same function and line. Do not rest
  the exercise on `coredumpctl`: in the W93 trial it listed no dump for
  the crash. Find out why before the page describes it.
- **Leave out:** perf, eBPF and tracing (P17); strace and valgrind
  are not installed on bosgame, so name them only as pointers.
- **Done when:** both backtraces reproduce; the page says where
  Tamlinux on Arch sends a core, checked on a live desktop; lint and
  corpus-check pass; the reviewer block is filled.

### CS06 — Arch packaging

- **Status:** todo
- **Who:** agent
- **Needs:** nothing
- **Reader can then:** build a small package, inspect it before
  installing, and read someone else's PKGBUILD critically.
- **Claim:** the pages below, `knowledge/systems/packages/index.html`, the
  PKGBUILD and AUR glossary entries, version files, ROADMAP, this plan
  and `work/`.
- **Pages (new, under knowledge/systems/packages/):**
  1. pkgbuild.html — the fields, the functions, fakeroot and the build
     steps.
  2. build-and-inspect.html — build, list and query a package file
     without installing it.
  3. reviewing-aur-recipes.html — what to read before building, and why
     a checksum proves sameness and not safety.
- **Sources:** PKGBUILD(5), makepkg(8), makepkg.conf(5), pacman(8).
- **Exercise (run on bosgame, W93):** package a two-line script; list
  it with `pacman -Qlp`, read it with `pacman -Qip`, then change the
  source and watch `makepkg` refuse it on its checksum. Nothing is
  installed and no step needs root.
- **Leave out:** publishing to the AUR, package signing, other
  distributions. Say plainly that Tamlinux's own programs install with
  `make install` through Grow, not as packages.
- **Done when:** the exercise runs as printed without root; lint and
  corpus-check pass; the reviewer block is filled.

## Acceptance

- Git, debugging, build-system and PKGBUILD pages exist.
- Each craft page has a learner exercise with a result the reader can
  check.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added.

## Risks

- R4 called Python "the workstation's automation language". Tamlinux is
  scripted in Lua 5.5 and its repositories carry no Python; teach Python
  as a language readers meet, with Lua and shell as Tamlinux's own.

## Decisions

- Decided by Fred, 2026-12-21: Python is taught as a language readers meet; Lua 5.5
  and shell are Tamlinux's own scripting languages.

## Open points

- None.
