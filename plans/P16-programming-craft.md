# P16 · PH14 Programming craft

**Status:** Not started (corpus `0.169.7`).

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
