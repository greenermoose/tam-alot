# P10 · PH08 Tamlinux builder core

**Status:** In progress. tam-pane architecture authored at corpus `0.180.0` (W81), Ta toolkit authored at corpus `0.181.0` (W82), tam-last terminal authored at corpus `0.182.0` (W83), the Lua scripting surface authored at corpus `0.183.0` (W85), the plugin API authored at corpus `0.184.0` (W86) and building and debugging Tamlinux authored at corpus `0.185.0` (W87), all reviewed pass with corrections at 0.185.2 (W89) and awaiting Fred acceptance. All six items are now authored; PH08 closes on Fred's acceptance.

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
  **Authored at 0.183.0 (W85):** new Volume 1 `tamlinux/development/lua.html`
  ladder sourced from libtam at `5f2fcec` (0.32.1), tam-pane at `708de55`
  (0.8.47) and tam-moon 0.8.0 — the four interpreters on this workstation
  measured per runner (stock Lua 5.5 here carries `bit`/`ffi`, stock 5.4
  does not), the module standard (inert imports, entry-point
  `package.path`, `-E` for privileged entry points), the seven shared
  `tam.*` modules (two pure Lua, five needing `bit`/`ffi`), tam-pane's
  sandboxed configuration surface (`tp` table, safe libraries only,
  staged commit-or-discard, watchdog budgets), the stale LuaJIT-header
  disagreement named on the page, hub row, a pointer row on
  `programming/lua.html`, and two `neutral-keep` manifest rows.
- **Plugin API.** Beyond the dock-widget page: lifecycle, permissions,
  versions, publishing, and one plugin built end to end.
  **Authored at 0.184.0 (W86):** new Volume 1 `tamlinux/development/plugin-api.html`
  ladder sourced from tam-twig at `844b0d2` (0.4.32) — the fifteen default
  dock widget ids and their native builders in tam-dock, seeded layout and
  settings lifecycle, the helper resolution order (`TAMLINUX_PLUGINS_DIR`
  with no fallback, `TAMLINUX_KEYBOARD_LAYOUTS`), closed-environment helper
  jobs, and the shell-host manifest registry measured as validating Lua
  plugins that nothing in the session path loads yet (the shipped helper
  dirs carry no manifest; the empty `entries` scan is quoted as printed).
  One manifest plugin is built and validated end to end in the learner
  section, with its non-loading stated plainly; the live end-to-end path is
  the helper-data override. Hub row, a pointer row on `plugins.html`, the
  stale Quickshell/QML text in the Plugin glossary entry corrected, and two
  `neutral-keep` manifest rows.
- **Building and debugging Tamlinux.** Grow, `make` and `make install`,
  the Develop loop, logs, diagnosis, and a patch that gets accepted.
  **Authored at 0.185.0 (W87):** new Volume 1 `tamlinux/development/building-debugging.html`
  ladder sourced from tam-bud at `cb85561` (0.96.1) — the two install roads
  decided by `PREFIX`/`DESTDIR` origin (explicit-prefix noninteractive
  install versus guided Grow), the resolved-path `/usr/local` refusal, the
  `check-clean-tree` gate with its index-only follow-up commit, the Develop
  loop measured by dry run, journal reading by `_COMM` filter, the sanitizer
  target, failure catalog, trade-offs, folded answers, and landing a patch;
  quantities measured on bosgame-tamlinux (2026-12-21); hub row and three
  `neutral-keep` manifest rows.

## Acceptance

- Pages for tam-pane, Ta, tam-last, the Lua surface, the plugin API and
  building and debugging Tamlinux meet the P08 depth standard.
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
