# P15 · PH13 Accessibility, input methods and locale

**Status:** Not started (corpus `0.169.7`). The Compose key page (0.169.0)
covers one input path.

## Goal

Every reader can use the workstation in their own language and with
their own body.

## Versions

Assigned at landing. Work items:

- Accessibility stack: AT-SPI, screen readers (Orca), magnification,
  contrast, motion, hearing, motor and cognitive access.
- Accessibility practice: a keyboard-only and a screen-reader pass over
  core Tamlinux tasks; fixing what fails; writing accessible pages.
- Input methods: IBus and Fcitx 5, the Wayland text-input and
  input-method protocols in tam-pane, tam-input, emoji entry.
- Locale and language: locales, collation, dates, numbers, time zones,
  spell-checking, translation.
- Writing systems in daily use: shaping, bidirectional text, CJK input
  and fonts.

## Acceptance

- Screen-reader, AT-SPI, IBus/Fcitx, emoji and locale pages exist.
- The keyboard-only and screen-reader passes are recorded, with every
  blocker filed in the owning repository or fixed.
- `make lint` and `make corpus-check` pass.

## Proposed keyboard lesson (Tamlinux P40)

Teach the chord composer, Compose characters and named text macros
with one keyboard-only exercise. Insert a sample signature by held
chord, sequential entry and search. Add abbreviation and cancellation
examples when supported. Compare a native editor, a terminal prompt
and an external engine. Explain clipboard effects and how to inspect
a conflict. Check examples against the tested default catalog and the
actual session map. Keep personal entries local to tam-keys. Publish
only gestures that pass in the documented version.

## Dependencies

None added.

## Risks

- Documenting accessibility Tamlinux does not have. Pages say plainly
  what works today and file what does not.

## Open points

- Who runs the screen-reader pass; it may need a person.
