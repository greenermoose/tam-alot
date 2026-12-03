# R1: Corpus tooling language benchmark (Python, Shell, Perl, Lua, LuaJIT)

- **Date:** 2026-12-02
- **Reviewer:** Antigravity (Gemini 4 Neon, Medium)
- **Revision:** `tam-alot` `5c91185` + `tam-bud` `654b378`
- **Scope:** Rewrote and benchmarked the `tam-alot` corpus tooling (`build-tldr-index`, `glossary-index`, `lint-corpus`, `build-index` with internal link/anchor validation, `audit-glossary`, `Makefile`, and unit/defect test suite) in Python 3.14.8, Shell (Bash 5.3.20 + GNU CLI: `find`, `gawk`, `grep`, `sed`, `sort`, `jq`), Perl 5.44.0 (core modules only), PUC Lua 5.5.1, and LuaJIT 2.1.1792349434 (Lua 5.1) against an isolated assembled copy of the 2,016-page Guide and 724 tldr Markdown pages. Excludes the C reader rendering pass (`tam show --pipe`) and `tam-bud/tools/corpus_pipeline.py`'s incremental cache layer.

## Summary

Rewriting the corpus build, lint, validation, and audit scripts in **Lua** (LuaJIT 2.1 or PUC Lua 5.5.1) or **Perl 5.44** is consistently faster than Python 3.14 across all 12 cold and post-change scenarios: LuaJIT cuts the full uncached `make check` pipeline nearly in half (**1.96x faster**, `4.04s` vs `7.91s`), Lua 5.5 is **1.76x faster** (`4.48s`), and Perl is **1.44x faster** (`5.51s`). **Shell (Bash + `gawk`/CLI)** beats Python on startup-bound small tasks (`build-tldr-index`, `make test`, single-file `lint`) but is slower on full 2,016-page HTML scans (**0.74x** on `make check`, **0.57x** on `audit-glossary`). For day-to-day small edits, incremental caching remains the biggest win, while moving cold-path linters or `audit-glossary.sh` to Perl or Lua offers a 1.5x–2.3x speedup.

## Benchmark Results

Medians over 5 repetitions (3 repetitions for full multi-second pipelines) after 1 warm-up run on an isolated assembled corpus (2,016 HTML pages, 724 tldr `.md` pages). Speedup is relative to Python 3.14 (`>1.00x` = faster, `<1.00x` = slower).

| Scenario | Python 3.14 (baseline) | Shell (Bash+CLI) | Perl 5.44 | Lua 5.5.1 | LuaJIT 2.1 | Fastest |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 1. `build-tldr-index` (724 `.md`) | `0.113s` (1.00x) | `0.069s` (1.63x) | `0.073s` (1.56x) | **`0.060s` (1.88x)** | `0.062s` (1.82x) | Lua 5.5 |
| 2. `glossary-index` (2,016 HTML) | `0.416s` (1.00x) | `0.400s` (1.04x) | **`0.240s` (1.73x)** | `0.391s` (1.06x) | `0.388s` (1.07x) | Perl |
| 3. `lint-corpus` (2,016 HTML) | `5.634s` (1.00x) | `7.176s` (0.79x) | `3.519s` (1.60x) | `2.936s` (1.92x) | **`2.576s` (2.19x)** | LuaJIT |
| 4. `build-index` + link-check (2,016 HTML) | `1.798s` (1.00x) | `3.070s` (0.59x) | `1.676s` (1.07x) | `1.198s` (1.50x) | **`1.039s` (1.73x)** | LuaJIT |
| 5. `audit-glossary` (full 5-pass) | `1.622s` (1.00x) | `2.850s` (0.57x) | **`1.246s` (1.30x)** | `1.519s` (1.07x) | `1.463s` (1.11x) | Perl |
| 6. `make check` (`tldr`+`glossary`+`lint`+`index`) | `7.913s` (1.00x) | `10.650s` (0.74x) | `5.507s` (1.44x) | `4.484s` (1.76x) | **`4.041s` (1.96x)** | LuaJIT |
| 7. `make test` (unit + defect suite) | `0.632s` (1.00x) | `0.313s` (2.02x) | `0.269s` (2.35x) | **`0.161s` (3.92x)** | `0.162s` (3.89x) | Lua 5.5 |
| 8. Change 1 page -> single-file `lint` | `0.077s` (1.00x) | `0.044s` (1.76x) | `0.029s` (2.69x) | **`0.010s` (7.87x)** | `0.010s` (7.56x) | Lua 5.5 |
| 9. Change 1 page -> full `make check` | `7.967s` (1.00x) | `10.733s` (0.74x) | `5.466s` (1.46x) | `4.598s` (1.73x) | **`4.091s` (1.95x)** | LuaJIT |
| 10. Inject defects in 1 page -> `lint`+`index` fail | `7.327s` (1.00x) | `10.005s` (0.73x) | `4.642s` (1.58x) | `4.052s` (1.81x) | **`3.514s` (2.08x)** | LuaJIT |
| 11. Change 50 pages -> full `make check` | `7.876s` (1.00x) | `10.699s` (0.74x) | `5.512s` (1.43x) | `4.584s` (1.72x) | **`4.037s` (1.95x)** | LuaJIT |
| 12. Change 1 tldr + 1 glossary -> `tldr`+`glossary` | `0.522s` (1.00x) | `0.470s` (1.11x) | **`0.317s` (1.65x)** | `0.450s` (1.16x) | `0.448s` (1.17x) | Perl |

## Equivalence Verification

Before timing, all five runtimes were verified on the same assembled corpus and on a defect-injected fixture:

- All five runtimes passed `make test` and `make check` with exit code `0`.
- Byte-for-byte identical outputs across all five runtimes for `tldr/index.tsv` (725 lines), `glossary/index.html`, `glossary/a/index.html`, `glossary/numeric/index.html`, `index.parents.tsv` (2,017 lines), `index.kinds.tsv` (2,017 lines), and `index.skills.tsv` (336 lines).
- Identical detection of all 13 injected lint defect rules (`DOC-SOURCE`, `ENTITY`, `INTERNAL-ID`, `LATEX`, `LEVEL-PREFIX`, `META`, `PRIVATE`, `QUIZ`, `RISK`, `SANDBOX`, `SUBCOMMAND`, `SUPER-MOD`, `WORKTREE`).
- Identical `audit-glossary` counts (`1372` glossary term pages, `185` bibliography entries, `370` content pages, `18356` link instances, `0` broken, `665` acronym pages, `37` bare titles, `177` sourced, `104` Sources headings).

## Findings

### 1. Lua / LuaJIT delivers the highest raw throughput and lowest startup latency (Informational)

- **Where:** `lint-corpus`, `build-index`, `build-tldr-index`, `make test`, single-file `lint`
- **What:** LuaJIT 2.1 runs the full uncached `make check` in `4.04s` (**1.96x** faster than Python's `7.91s`), and PUC Lua 5.5.1 runs it in `4.48s` (**1.76x** faster). On single-file `lint`, Lua's ~10ms startup makes it **7.87x** faster than Python (`77ms`).
- **Tradeoff:** Neither `lua` nor `luajit` ships with built-in PCRE regexes, JSON encoding/decoding, or recursive directory traversal (`lfs`), so scripts rely on Lua patterns, small hand-written JSON helpers, and `io.popen("find ...")`. LuaJIT also targets Lua 5.1 rather than 5.5.
- **Status:** open (informational benchmark record)

### 2. Perl 5.44 is faster than Python on every workload with full standard library support (Informational)

- **Where:** All 12 scenarios, especially `glossary-index` (`0.240s`, **1.73x**) and `audit-glossary` (`1.246s`, **1.30x** vs Python and **2.29x** vs `tools/audit-glossary.sh`)
- **What:** Perl outperforms Python across the board (`5.51s` vs `7.91s` on full `make check`, `29ms` vs `77ms` on single-file lint) while keeping native regexes, `File::Find`, `JSON::PP`, and `Digest::SHA` in core with zero external dependencies or process spawns.
- **Status:** open (informational benchmark record)

### 3. Shell (Bash + `gawk`/CLI) is slower than Python on full-corpus HTML scans (Informational)

- **Where:** `tools/audit-glossary.sh` (`2.85s`) and full-corpus `lint-corpus` (`7.18s`) / `build-index` (`3.07s`)
- **What:** While Bash + `gawk` beats Python on small startup-bound tasks (`build-tldr-index` at `0.069s`, single-file `lint` at `0.044s`, `make test` at `0.313s`), it trails Python on full 2,016-page HTML scans (**0.74x** on `make check`, **0.57x** on `audit-glossary`) due to `gawk` string slicing in regex loops and temporary-file/pipe/sort overhead.
- **Status:** open (informational benchmark record)

### 4. Incremental caching outweighs language choice for small edits (Informational)

- **Where:** Scenarios 8, 9, and 11 (1-page edit vs 50-page edit)
- **What:** Without incremental caching, editing 1 page (`7.97s` Python / `4.09s` LuaJIT) takes virtually the same time as editing 50 pages (`7.88s` Python / `4.04s` LuaJIT). Retaining `tam-bud/tools/corpus_pipeline.py`'s content-addressed cache remains the primary lever for fast edit-check loops; language rewrites mainly accelerate cold builds, full lint runs, and uncached tools like `tools/audit-glossary.sh`.
- **Status:** open (informational benchmark record)

## Limits

- Benchmarks were run on a single warm-cache Linux workstation with no parallelization across files (`make -j1`).
- `build-index` implemented the core HTML/meta/heading/anchor/search-token/link-validation pipeline identically across all four languages rather than porting legacy migration warnings and path-presentation checks from `tam-bud/tools/build-index.py`.
- The C reader rendering check (`tam show --pipe`) and `tests/guide.sh` were excluded because they spend their time in the compiled `tam` binary regardless of the wrapper language.
