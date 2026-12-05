# TAM-ALOT - TAMLINUX GUIDE VOLUME 1
#
# This repository holds Volume 1 pages; the build lives in the sibling
# tam-bud checkout. `make update` delegates there: edit knowledge/, run
# one command, and tools/update.lua versions, checks, commits and installs
# both volumes. MINOR=1, SUMMARY=, NO_PUSH=1 and DRY_RUN=1 pass through.
#
# `make dev` runs the interactive developer loop (tools/dev.lua):
#   1. Preflight
#   2. Claim paths with tam-work
#   3. Collect changes
#   4. Versions (bump knowledge/version, update ROADMAP.md)
#   5. Build and test (corpus-check via assemble-corpus.lua)
#   6. Commit
#   7. Index follow-up
#   8. Install corpus to ~/.local/share/tamlinux/knowledge/
#   9. Push to origin/dev
#  10. Finish
# Use DRY_RUN=1 to preview, PREFIX= to override install prefix, BUD= to specify tam-bud path.

LUAJIT ?= luajit

.PHONY: update test dev

update:
	@$(MAKE) -C ../tam-bud update $(if $(MINOR),MINOR=$(MINOR)) $(if $(SUMMARY),SUMMARY=$(SUMMARY)) $(if $(PREFIX),PREFIX=$(PREFIX)) $(if $(NO_PUSH),NO_PUSH=$(NO_PUSH)) $(if $(DRY_RUN),DRY_RUN=$(DRY_RUN)) $(if $(TAM_ALOT_SRC),TAM_ALOT_SRC=$(TAM_ALOT_SRC))

test:
	@$(LUAJIT) tests/vendor/tam_test/run.lua tests/test_archwiki_preprocess.lua

dev:
	@$(LUAJIT) tools/dev.lua $(if $(DRY_RUN),--dry-run) $(if $(PREFIX),--prefix $(PREFIX)) $(if $(BUD),--bud $(BUD))