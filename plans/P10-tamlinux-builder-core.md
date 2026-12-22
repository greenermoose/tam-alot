# P10 · PH08 Tamlinux builder core

**Status:** In progress. tam-pane architecture authored at corpus `0.180.0` (W81), Ta toolkit authored at corpus `0.181.0` (W82) and tam-last terminal authored at corpus `0.182.0` (W83), all awaiting non-author review and Fred acceptance. Remaining items: the Lua scripting surface, the plugin API, and building and debugging Tamlinux.

## Goal

A reader can build, extend and debug Tamlinux itself.

## Versions

Assigned at landing. Work items, each checked against its repository at a
named commit:

- **tam-pane architecture.** Protocols implemented and planned, surface
  and tag internals, input and output paths, failure modes.
  **Authored at 0.180.0 (W81):** new Volume 1 `tamlinux/development/tam-pane.html`
  ladder sourced from tam-pane at `b2214e4` — explicit backend selection
  with retired-name refusals, native protocol groups with advertised
  versions and the fail-closed classification, tag/slot/scene state,
  input/output paths, measured quantities, failure catalog, trade-offs,
  folded answers, and one named disagreement (`wl_drm` and syncobj are
  classified but no advertisement was found in `src/wire/`).
- **Ta (tam-atom) toolkit.** Widget model, layout, rendering, text,
  accessibility hooks, and one complete example application.
  **Authored at 0.181.0 (W82):** new Volume 1 `tamlinux/development/tam-atom.html`
  ladder sourced from tam-atom at `2fa2412` (0.6.4) — the seven layers
  in one static archive, thirteen bound Wayland globals with version
  caps, parent-owned widgets, measure-then-allocate layout, damage-only
  drawing, own TrueType text, recomputed quantities with measured PPM
  sizes, failure catalog, trade-offs, folded answers, and the learner
  example compiled and run as printed; accessibility hooks remain in
  the toolkit's planned 0.7.x work and are named as such on the page.
- **tam-last terminal.** Architecture, keys, configuration, control
  surface. This creates the topic (no page names it today).
  **Authored at 0.182.0 (W83):** new Volume 1 `tamlinux/development/tam-last.html`
  ladder sourced from tam-last at `605ce22` (0.3.21) — own Wayland wire
  and TrueType rasterizer, ten bound globals with version caps, seven
  compiled layouts and key encoding including the kitty keyboard
  protocol, the pty path, INI configuration, server mode with a shared
  font cache and the OSC 7777 footer row, quantities recomputed
  (cells measured at 28 bytes with `sizeof`) and measured headless
  under tam-pane (six windows mapped, exit statuses propagated,
  footer row reserved and released), failure catalog, trade-offs,
  folded answers, and three stale-record disagreements named in the
  tam-last tree (README 0.0.2 sections, the 16-byte cell, the grapheme
  open point).
- **Lua scripting surface.** Lua 5.5 written to run unchanged on 5.4
  where the module standard says so, the API, errors and sandboxing.
- **Plugin API.** Beyond the dock-widget page: lifecycle, permissions,
  versions, publishing, and one plugin built end to end.
- **Building and debugging Tamlinux.** Grow, `make` and `make install`,
  the Develop loop, logs, diagnosis, and a patch that gets accepted.

## Acceptance

- Pages for tam-pane, Ta, tam-last, the Lua surface and the plugin API
  meet the P08 depth standard.
- Every named API or configuration surface matches the code at the named
  commit; differences are fixed in the code or the page.
- The example application and the example plugin build by following the
  page.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added.

## Risks

- Fast-moving components (tam-pane, tam-atom). Pin each page to a commit
  and say so on the page.

## Open points

- Whether component pages live here or in each component's own repo
  with the Guide linking to them.
