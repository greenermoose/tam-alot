# P15 · PH13 Accessibility, input methods and locale

**Status:** In progress (corpus `0.191.0`). The Compose key page (0.169.0)
and the keyboard actions lesson (KB29, 0.191.0) are published.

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

## Keyboard lesson

Publish only gestures that pass in the version the page names. Explain what
replaces the clipboard and how to inspect a conflict.

## Slices

One prompt does one slice. Take the first `todo` slice whose needs are done.
The [slice
order](https://github.com/greenermoose/tamlinux/blob/dev/plans/P40-keyboard-actions.md#slice-order)
covers the other repositories. If other work has taken a version, use the
next free one and keep the KB number.

### KB29 — Teach the keyboard lesson (0.191.0)

- **Status:** done 2026-12-27, 0.191.0 ([W99](../work/W99-keyboard-actions-lesson))
- **Who:** agent
- **Needs:** KB13, KB15, KB22, KT4
- **Claim:** one page under knowledge/desktop/, its hub and manifests
- **Do:** One keyboard-only exercise: reach a sample signature by held
  chord, built chord, sequence, search and :sig, then cancel. Say what works
  in an editor, at a prompt and with an external engine. Point to tam-keys
  for personal entries.
- **Check:** make lint, make corpus-check and make check.
- **Done when:** Every gesture on the page passes in the version the page
  names.

## Dependencies

None added.

## Risks

- Documenting accessibility Tamlinux does not have. Pages say plainly
  what works today and file what does not.

## Open points

- Who runs the screen-reader pass; it may need a person.
