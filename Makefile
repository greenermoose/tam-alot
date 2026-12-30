# TAM-ALOT - TAMLINUX GUIDE VOLUME 1
#
# Volume 1 pages and curated tldr for the offline Tamlinux Guide.
# Run `make` (or `make help`) to list targets and variables.
#
# When a sibling tam-bud checkout exists (BUD=../tam-bud), `make corpus`,
# `make corpus-check`, `make install`, and `make dev` assemble both volumes
# together via tam-bud's assemble-corpus.lua. Without tam-bud, standalone
# targets fall back to tam-alot/tools/assemble-corpus.lua.
#
# `make lint` checks tam-alot's pages with tam-alot's own linter
# (tools/lint.lua: a vendored copy of tam-bud's engine plus a rules snapshot);
# it needs no tam-bud checkout. `make lint-sync` refreshes the copy from BUD.
#
# `make see` copies edited pages into the installed Guide so `tam` shows them
# at once. It builds, commits and bumps nothing (tools/see.lua).
#
# `make update` bumps and commits tam-alot's corpus version (reading
# tam-bud/knowledge/version read-only when present).
#
# `make dev` runs the interactive developer loop (tools/dev.lua):
#   1. Preflight
#   2. Collect changes
#   3. Claim paths with tam-work
#   4. Versions (knowledge/version, VERSION, ROADMAP.md)
#   5. Build and test (assemble corpus + link validation)
#   6. Commit
#   7. Index follow-up
#   8. Install corpus to $(DATADIR)
#   9. Push to origin/dev
#  10. Finish

LUA     ?= lua5.5
CORPUS_LUA ?= $(or $(shell command -v tam-moon 2>/dev/null),$(LUA))
TIMING  ?= 1
export TIMING

# The timer needs Lua 5.5 with the bit and ffi modules that tam-moon installs.
# Without them, or with "make MAKE_TIMER=", the same stages run without
# progress lines, times, stall checks or the block on sudo and pkexec in tests.
ifneq ($(origin MAKE_TIMER),command line)
MAKE_TIMER  := $(LUA) $(CURDIR)/tools/make-timer.lua
ifneq ($(shell TAM_MAKE_STAGE_WAIT_FILE= $(MAKE_TIMER) wait true >/dev/null 2>&1 && echo yes),yes)
MAKE_TIMER  :=
ifeq ($(MAKELEVEL),0)
$(warning no timing, stall checks or root block: $(LUA) cannot load bit and ffi; install tam-moon)
endif
endif
endif
RUN_SESSION  = $(if $(MAKE_TIMER),$(MAKE_TIMER) session,sh -c 'shift; exec "$$@"' _)
RUN_STAGE    = $(if $(MAKE_TIMER),$(MAKE_TIMER) run,sh -c 'shift; exec "$$@"' _)
RUN_EACH     = $(if $(MAKE_TIMER),$(MAKE_TIMER) each,sh -c 'shift; for c; do sh -c "$$c" || exit 1; done' _)
# Build stages use every CPU, or share the jobs of an outer "make -j".
JOBS        ?= $(shell nproc)
PAR          = $(if $(findstring jobserver,$(MAKEFLAGS)),,-j$(JOBS))

PREFIX  ?= $(HOME)/.local
DATADIR ?= $(PREFIX)/share/doc/tamlinux/knowledge
BUILD   ?= build
BUD     ?= $(wildcard ../tam-bud)
TWIG    ?= $(wildcard ../tam-twig)
BASE_KNOWLEDGE ?= $(if $(BUD),,$(if $(wildcard /usr/share/doc/tamlinux/knowledge/index.html),/usr/share/doc/tamlinux/knowledge))
CACHE_MODE = $(if $(BUD),combined,$(if $(BASE_KNOWLEDGE),packaged-base,alot))
CACHE_DIR = $(BUILD)/corpus-cache/$(CACHE_MODE)
TAM_READER ?=
PREVIEW_READER = $(or $(TAM_READER),$(shell command -v tam 2>/dev/null))

ASSEMBLE_CMD = $(if $(and $(BUD),$(wildcard $(BUD)/tools/assemble-corpus.lua)),\
	$(CORPUS_LUA) "$(BUD)/tools/assemble-corpus.lua" --alot "$(CURDIR)" --cache-dir "$(CACHE_DIR)",\
	$(CORPUS_LUA) tools/assemble-corpus.lua --cache-dir "$(CACHE_DIR)" $(if $(BASE_KNOWLEDGE),--base-knowledge "$(BASE_KNOWLEDGE)"))

.DEFAULT_GOAL := help

.PHONY: help check _check test _test check-repo _check-repo corpus build _corpus \
        corpus-check _corpus-check corpus-check-all _corpus-check-all preview \
        tldr-index _tldr-index audit-glossary _audit-glossary \
        install _install install-corpus-dev _install-corpus-dev \
        uninstall-corpus _uninstall-corpus clean _clean see dev update \
        lint _lint lint-review _lint-review lint-sync _lint-sync \
        lint-sync-check _lint-sync-check manifests _manifests \
        keybindings _keybindings

help:
	@printf 'tam-alot - Tamlinux Guide Volume 1\n\n'
	@printf 'Targets:\n'
	@printf '  see             Show edited pages in tam at once, without a build (PAGES=<page> ... to limit)\n'
	@printf '  help            Show this help (default)\n'
	@printf '  check           Run check-repo, unit tests, lint, manifest and keybinding checks\n'
	@printf '  manifests       Check volume0-pages.tsv against Volume 0 (needs $$BUD)\n'
	@printf '  keybindings     Check hotkeys page chords/counts against shipped tam-twig defaults (needs $$BUD, $$TWIG)\n'
	@printf '  test            Run unit tests (tests/ and tools/lib/)\n'
	@printf '  check-repo      Validate versions, layout and doc references\n'
	@printf '  lint            Lint tam-alot pages (PAGES=<page> ... to limit)\n'
	@printf '  lint-review     Lint with the extended first-mention list (full-corpus review)\n'
	@printf '  lint-sync       Refresh the vendored linter and rules from $$(BUD)\n'
	@printf '  lint-sync-check Report whether the vendored linter matches $$(BUD)\n'
	@printf '  corpus              Assemble Guide into $(BUILD)/guide (alias: build)\n'
	@printf '  corpus-check        Assemble Guide and run incremental corpus/link checks (PAGES=<rel>...)\n'
	@printf '  corpus-check-all    Re-examine every page from scratch (uncached) + check-repo\n'
	@printf '  preview             Open a corpus page (PAGE=<path-or-topic>)\n'
	@printf '  tldr-index          Rebuild knowledge/tldr/index.tsv\n'
	@printf '  audit-glossary      Run read-only glossary audit (tools/audit-glossary.sh)\n'
	@printf '  install             Install assembled corpus to $$(DESTDIR)$$(DATADIR)\n'
	@printf '  install-corpus-dev  Install uncommitted combined corpus to $$(DESTDIR)$$(DATADIR) (no C build)\n'
	@printf '  uninstall-corpus    Remove installed corpus from $$(DESTDIR)$$(DATADIR)\n'
	@printf '  clean               Remove $(BUILD)/\n'
	@printf '  dev             Run interactive developer loop (tools/dev.lua)\n'
	@printf '  update          Bump and commit corpus version (tools/update.lua)\n\n'
	@printf 'Variables:\n'
	@printf '  PREFIX=$(PREFIX)   BUD=$(or $(BUD),(none))   BUILD=$(BUILD)   TIMING=$(TIMING)\n'
	@printf '  DRY_RUN=1  MINOR=1  MAJOR=1  SUMMARY="..."  PUSH=1  NO_PUSH=1\n'

check:
	+@$(RUN_SESSION) "tam-alot: check" $(MAKE) --no-print-directory _check

_check: _check-repo _test _lint _manifests _keybindings

manifests:
	+@$(RUN_SESSION) "tam-alot: manifests" $(MAKE) --no-print-directory _manifests

_manifests:
	@if [ -n "$(BUD)" ] && [ -f "$(BUD)/tools/check-volume-manifests.lua" ]; then \
		$(RUN_STAGE) "Cross-volume manifests" $(CORPUS_LUA) "$(BUD)/tools/check-volume-manifests.lua" --bud "$(abspath $(BUD))" --alot "$(CURDIR)"; \
	else \
		printf '%s\n' 'tam-alot: cross-volume manifest check skipped (no tam-bud checkout)'; \
	fi

keybindings:
	+@$(RUN_SESSION) "tam-alot: keybindings" $(MAKE) --no-print-directory _keybindings

_keybindings:
	@if [ -n "$(BUD)" ] && [ -n "$(TWIG)" ] && [ -f "$(BUD)/tools/check-keybinding-reference.lua" ] && [ -f "$(TWIG)/src/desktop/session/tam-pane.lua" ]; then \
		$(RUN_STAGE) "Keybinding reference" $(CORPUS_LUA) "$(BUD)/tools/check-keybinding-reference.lua" --defaults "$(TWIG)/src/desktop/session/tam-pane.lua" --page "$(BUD)/knowledge/desktop/navigation/hotkeys.html"; \
	else \
		printf '%s\n' 'tam-alot: keybinding reference check skipped (no tam-bud or tam-twig checkout)'; \
	fi

test:
	+@$(RUN_SESSION) "tam-alot: test" $(MAKE) --no-print-directory _test

_test:
	@$(RUN_STAGE) "Unit tests (tests/)" $(LUA) tests/vendor/tam_test/run.lua \
		tests/test_archwiki_preprocess.lua \
		tests/test_version_sync.lua \
		tests/test_dev_tools.lua \
		tests/test_see.lua \
		tests/test_lint.lua \
		tests/test_doc_refs.lua
	@$(RUN_STAGE) "Library tests (tools/lib/)" $(LUA) tools/lib/test_lib.lua

check-repo:
	+@$(RUN_SESSION) "tam-alot: check-repo" $(MAKE) --no-print-directory _check-repo

_check-repo:
	@$(RUN_STAGE) "Check repo" $(LUA) tools/check-repo.lua $(if $(BUD),--bud "$(BUD)")

lint:
	+@$(RUN_SESSION) "tam-alot: lint" $(MAKE) --no-print-directory _lint

_lint:
	@$(RUN_STAGE) "Lint pages" $(CORPUS_LUA) tools/lint.lua $(PAGES)

lint-review:
	+@$(RUN_SESSION) "tam-alot: lint-review" $(MAKE) --no-print-directory _lint-review

_lint-review:
	@$(RUN_STAGE) "Lint pages (review)" $(CORPUS_LUA) tools/lint.lua --review $(PAGES)

lint-sync:
	+@$(RUN_SESSION) "tam-alot: lint-sync" $(MAKE) --no-print-directory _lint-sync

_lint-sync:
	@$(RUN_STAGE) "Sync vendored linter" $(LUA) tools/lint/sync.lua --bud "$(BUD)"

lint-sync-check:
	+@$(RUN_SESSION) "tam-alot: lint-sync-check" $(MAKE) --no-print-directory _lint-sync-check

_lint-sync-check:
	@$(RUN_STAGE) "Check vendored linter sync" $(LUA) tools/lint/sync.lua --check --bud "$(BUD)"

corpus build:
	+@$(RUN_SESSION) "tam-alot: corpus" $(MAKE) --no-print-directory _corpus

_corpus:
	@$(RUN_STAGE) "Assemble corpus" $(ASSEMBLE_CMD) --output "$(BUILD)/guide"

corpus-check:
	+@$(RUN_SESSION) "tam-alot: corpus-check" $(MAKE) --no-print-directory _corpus-check

_corpus-check:
	@if [ -n "$(PREVIEW_READER)" ]; then \
		$(RUN_STAGE) "Assemble and check corpus" env SKIP_COVERAGE_CHECK=1 $(ASSEMBLE_CMD) $(foreach p,$(PAGES),--only "$(p)") --check --reader "$(PREVIEW_READER)" --output "$(BUILD)/guide"; \
	else \
		$(RUN_STAGE) "Assemble corpus" $(ASSEMBLE_CMD) --output "$(BUILD)/guide" && \
		$(RUN_STAGE) "Validate links" $(LUA) -e 'package.path = "tools/?.lua;tools/lib/?.lua;" .. package.path; require("dev.corpus").validate_links("$(BUILD)/guide")'; \
	fi

corpus-check-all:
	+@$(RUN_SESSION) "tam-alot: corpus-check-all" $(MAKE) --no-print-directory _corpus-check-all

_corpus-check-all:
	@if [ -n "$(PREVIEW_READER)" ]; then \
		$(RUN_STAGE) "Assemble and check corpus (uncached)" env CORPUS_CACHE=0 SKIP_COVERAGE_CHECK=1 $(ASSEMBLE_CMD) --check --reader "$(PREVIEW_READER)" --output "$(BUILD)/guide"; \
	else \
		$(RUN_STAGE) "Assemble corpus (uncached)" env CORPUS_CACHE=0 $(ASSEMBLE_CMD) --output "$(BUILD)/guide" && \
		$(RUN_STAGE) "Validate links" $(LUA) -e 'package.path = "tools/?.lua;tools/lib/?.lua;" .. package.path; require("dev.corpus").validate_links("$(BUILD)/guide")'; \
	fi
	@$(RUN_STAGE) "Check repo" $(LUA) tools/check-repo.lua $(if $(BUD),--bud "$(BUD)")

preview: corpus
	@test -n "$(PAGE)" || { printf '%s\n' 'Usage: make preview PAGE=<path-or-topic>' >&2; exit 1; }
	@test -n "$(PREVIEW_READER)" || { printf '%s\n' 'preview: no tam binary found on PATH (set TAM_READER=/path/to/tam)' >&2; exit 1; }
	@TAM_KNOWLEDGE_DIR="$(abspath $(BUILD)/guide)" "$(PREVIEW_READER)" show "$(PAGE)"

tldr-index:
	+@$(RUN_SESSION) "tam-alot: tldr-index" $(MAKE) --no-print-directory _tldr-index

_tldr-index:
	@$(RUN_STAGE) "Rebuild tldr index" $(LUA) tools/build-tldr-index.lua

audit-glossary:
	+@$(RUN_SESSION) "tam-alot: audit-glossary" $(MAKE) --no-print-directory _audit-glossary

_audit-glossary:
	@$(RUN_STAGE) "Audit glossary" bash tools/audit-glossary.sh $(if $(BUD),--bud "$(BUD)")

install:
	+@$(RUN_SESSION) "tam-alot: install" $(MAKE) --no-print-directory _install

_install:
	@if [ -z "$(DESTDIR)" ]; then \
		resolved=$$(realpath -m "$(PREFIX)"); \
		if [ "$$resolved" = "/usr/local" ]; then \
			echo "install: refusing to install to /usr/local (use PREFIX=\$$HOME/.local or /usr)" >&2; \
			exit 1; \
		fi; \
	fi
	@mkdir -p "$(DESTDIR)$(DATADIR)"
	@$(RUN_STAGE) "Install corpus" $(ASSEMBLE_CMD) --output "$(DESTDIR)$(DATADIR)"

install-corpus-dev:
	+@$(RUN_SESSION) "tam-alot: install-corpus-dev" $(MAKE) --no-print-directory _install-corpus-dev

_install-corpus-dev:
	@if [ -z "$(DESTDIR)" ]; then \
		resolved=$$(realpath -m "$(PREFIX)"); \
		if [ "$$resolved" = "/usr/local" ]; then \
			echo "install-corpus-dev: refusing to install to /usr/local (use PREFIX=\$$HOME/.local or /usr)" >&2; \
			exit 1; \
		fi; \
	fi
	@mkdir -p "$(DESTDIR)$(DATADIR)"
	@$(RUN_STAGE) "Install dev corpus" $(ASSEMBLE_CMD) --output "$(DESTDIR)$(DATADIR)"
	@if [ -z "$(DESTDIR)" ]; then \
		tam_bin=$$(command -v tam 2>/dev/null || true); \
		if [ -n "$$tam_bin" ]; then \
			TAM_KNOWLEDGE_DIR="$(DATADIR)" "$$tam_bin" --version; \
			bid=$$(tr -d '[:space:]' < "$(DATADIR)/.build_id" 2>/dev/null || true); \
			plain=$$("$$tam_bin" --version 2>/dev/null || true); \
			if [ -n "$$bid" ] && ! printf '%s\n' "$$plain" | grep -qF "$$bid"; then \
				printf 'Note: active %s reads a different corpus; to use this dev corpus run:\n  export TAM_KNOWLEDGE_DIR="%s"\n' "$$tam_bin" "$(DATADIR)"; \
			fi; \
		fi; \
	fi

uninstall-corpus:
	+@$(RUN_SESSION) "tam-alot: uninstall-corpus" $(MAKE) --no-print-directory _uninstall-corpus

_uninstall-corpus:
	@if [ -z "$(DESTDIR)" ]; then \
		resolved=$$(realpath -m "$(PREFIX)"); \
		if [ "$$resolved" = "/usr/local" ]; then \
			echo "uninstall-corpus: refusing to remove under /usr/local" >&2; \
			exit 1; \
		fi; \
	fi
	@$(RUN_STAGE) "Uninstall corpus" rm -rf "$(DESTDIR)$(DATADIR)"

clean:
	+@$(RUN_SESSION) "tam-alot: clean" $(MAKE) --no-print-directory _clean

_clean:
	@$(RUN_STAGE) "Remove build output" rm -rf "$(BUILD)"

see:
	@$(CORPUS_LUA) tools/see.lua --dest "$(DESTDIR)$(DATADIR)" $(if $(BUD),--bud "$(BUD)") $(foreach p,$(PAGES),--only "$(p)")

dev:
	@$(LUA) tools/dev.lua $(if $(DRY_RUN),--dry-run) $(if $(PREFIX),--prefix "$(PREFIX)") $(if $(BUD),--bud "$(BUD)")

update:
	@$(LUA) tools/update.lua $(if $(DRY_RUN),--dry-run) $(if $(PUSH),--push) $(if $(NO_PUSH),--no-push) $(if $(BUD),--bud "$(BUD)") $(if $(MINOR),--minor) $(if $(MAJOR),--major) $(if $(SUMMARY),--summary "$(SUMMARY)")
