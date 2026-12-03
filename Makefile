# TAM-ALOT - TAMLINUX GUIDE VOLUME 1
#
# This repository holds Volume 1 pages; the build lives in the sibling
# tam-bud checkout. `make update` delegates there: edit knowledge/, run
# one command, and tools/update.lua versions, checks, commits and installs
# both volumes. MINOR=1, SUMMARY=, NO_PUSH=1 and DRY_RUN=1 pass through.

LUAJIT ?= luajit

.PHONY: update test

update:
	@$(MAKE) -C ../tam-bud update $(if $(MINOR),MINOR=$(MINOR)) $(if $(SUMMARY),SUMMARY=$(SUMMARY)) $(if $(PREFIX),PREFIX=$(PREFIX)) $(if $(NO_PUSH),NO_PUSH=$(NO_PUSH)) $(if $(DRY_RUN),DRY_RUN=$(DRY_RUN)) $(if $(TAM_ALOT_SRC),TAM_ALOT_SRC=$(TAM_ALOT_SRC))

test:
	@$(LUAJIT) tests/vendor/tam_test/run.lua tests/test_archwiki_preprocess.lua
