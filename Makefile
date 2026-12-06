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

LUAJIT  ?= luajit
PREFIX  ?= $(HOME)/.local
DATADIR ?= $(PREFIX)/share/tamlinux/knowledge
BUILD   ?= build
BUD     ?= $(wildcard ../tam-bud)

ASSEMBLE_CMD = $(if $(and $(BUD),$(wildcard $(BUD)/tools/assemble-corpus.lua)),\
	$(LUAJIT) "$(BUD)/tools/assemble-corpus.lua" --alot "$(CURDIR)",\
	$(LUAJIT) tools/assemble-corpus.lua)

.DEFAULT_GOAL := help

.PHONY: help check test check-repo corpus build corpus-check tldr-index \
        audit-glossary install clean dev update

help:
	@printf 'tam-alot - Tamlinux Guide Volume 1\n\n'
	@printf 'Targets:\n'
	@printf '  help            Show this help (default)\n'
	@printf '  check           Run check-repo and all automated tests\n'
	@printf '  test            Run unit tests (tests/ and tools/lib/)\n'
	@printf '  check-repo      Validate VERSION, knowledge/version, ROADMAP.md, layout\n'
	@printf '  corpus          Assemble Guide into $(BUILD)/guide (alias: build)\n'
	@printf '  corpus-check    Assemble Guide and validate all internal links\n'
	@printf '  tldr-index      Rebuild knowledge/tldr/index.tsv\n'
	@printf '  audit-glossary  Run read-only glossary audit (tools/audit-glossary.sh)\n'
	@printf '  install         Install assembled corpus to $$(DESTDIR)$$(DATADIR)\n'
	@printf '  clean           Remove $(BUILD)/\n'
	@printf '  dev             Run interactive developer loop (tools/dev.lua)\n'
	@printf '  update          Bump and commit corpus version (tools/update.lua)\n\n'
	@printf 'Variables:\n'
	@printf '  PREFIX=$(PREFIX)   BUD=$(or $(BUD),(none))   BUILD=$(BUILD)\n'
	@printf '  DRY_RUN=1  MINOR=1  MAJOR=1  SUMMARY="..."  PUSH=1  NO_PUSH=1\n'

check: check-repo test

test:
	@$(LUAJIT) tests/vendor/tam_test/run.lua \
		tests/test_archwiki_preprocess.lua \
		tests/test_version_sync.lua \
		tests/test_dev_tools.lua
	@$(LUAJIT) tools/lib/test_lib.lua

check-repo:
	@$(LUAJIT) tools/check-repo.lua

corpus build:
	@$(ASSEMBLE_CMD) --output "$(BUILD)/guide"

corpus-check: corpus
	@$(LUAJIT) -e 'package.path = "tools/?.lua;tools/lib/?.lua;" .. package.path; require("dev.corpus").validate_links("$(BUILD)/guide")'

tldr-index:
	@$(LUAJIT) tools/build-tldr-index.lua

audit-glossary:
	@bash tools/audit-glossary.sh $(if $(BUD),--bud "$(BUD)")

install:
	@resolved=$$(realpath -m "$(PREFIX)"); \
	if [ "$$resolved" = "/usr/local" ]; then \
		echo "install: refusing to install to /usr/local (use PREFIX=\$$HOME/.local or /usr)" >&2; \
		exit 1; \
	fi
	@mkdir -p "$(DESTDIR)$(DATADIR)"
	@$(ASSEMBLE_CMD) --output "$(DESTDIR)$(DATADIR)"

clean:
	@rm -rf "$(BUILD)"

dev:
	@$(LUAJIT) tools/dev.lua $(if $(DRY_RUN),--dry-run) $(if $(PREFIX),--prefix "$(PREFIX)") $(if $(BUD),--bud "$(BUD)")

update:
	@$(LUAJIT) tools/update.lua $(if $(DRY_RUN),--dry-run) $(if $(PUSH),--push) $(if $(NO_PUSH),--no-push) $(if $(BUD),--bud "$(BUD)") $(if $(MINOR),--minor) $(if $(MAJOR),--major) $(if $(SUMMARY),--summary "$(SUMMARY)")
