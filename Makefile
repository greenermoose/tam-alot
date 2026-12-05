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
#
# `make check-repo` validates version sync and repository consistency.
# `make update` syncs corpus version with tam-bud (standalone, no tam-bud checkout needed).
# Use DRY_RUN=1 to preview, PREFIX= to override install prefix, BUD= to specify tam-bud path.

LUAJIT ?= luajit

.PHONY: update test dev check-repo

update:
	@$(LUAJIT) tools/update.lua $(if $(DRY_RUN),--dry-run) $(if $(PUSH),--push) $(if $(NO_PUSH),--no-push) $(if $(PREFIX),--prefix $(PREFIX)) $(if $(BUD),--bud $(BUD)) $(if $(MINOR),--minor) $(if $(MAJOR),--major) $(if $(SUMMARY),--summary $(SUMMARY))

test:
	@$(LUAJIT) tests/vendor/tam_test/run.lua tests/test_archwiki_preprocess.lua

dev:
	@$(LUAJIT) tools/dev.lua $(if $(DRY_RUN),--dry-run) $(if $(PREFIX),--prefix $(PREFIX)) $(if $(BUD),--bud $(BUD))

check-repo:
	@$(LUAJIT) tools/check-repo.lua