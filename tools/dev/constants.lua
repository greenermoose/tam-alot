-- dev/constants.lua: Data tables and compiled regexes shared by dev modules
local re = require("re")

local M = {}

M.GENERATED_EXACT = {
    ["knowledge/index.tsv"] = true,
    ["knowledge/index.json"] = true,
    ["knowledge/index.parents.tsv"] = true,
    ["knowledge/index.kinds.tsv"] = true,
    ["knowledge/index.skills.tsv"] = true,
    ["knowledge/index.paths.tsv"] = true,
    ["knowledge/index.search.tsv"] = true,
    ["knowledge/index.anchors.tsv"] = true,
    ["knowledge/coverage.json"] = true,
    ["knowledge/component-coverage.json"] = true,
    ["knowledge/.build_id"] = true,
}

M.INDEX_PATHS = {
    "knowledge/index.tsv",
    "knowledge/index.json",
    "knowledge/index.parents.tsv",
    "knowledge/index.kinds.tsv",
    "knowledge/index.skills.tsv",
    "knowledge/index.paths.tsv",
    "knowledge/index.search.tsv",
    "knowledge/index.anchors.tsv",
    "knowledge/coverage.json",
    "knowledge/component-coverage.json",
}

M.CATEGORIES = {
    "you edit",
    "script edits",
    "generated, never edit",
    "history, read-only",
}

-- Minimum required tam command version for corpus checks
M.MIN_TAM_VERSION = { 0, 79, 0 }

-- Git commands that count as network operations
M.NETWORK_GIT_CMDS = { push = true, fetch = true, ["ls-remote"] = true }

M.PAGE_CHECKS = {
    "tools/corpus_pipeline.lua check",
    "tools/corpus_pipeline.py check",
    "tools/build-index.lua",
    "tools/build-index.py",
    "tools/lint-corpus.lua",
    "tools/lint-corpus.py",
    "tests/test_lint_corpus.lua",
    "tests/test_lint_corpus.py",
    "tests/test_build_index.lua",
    "tests/test_build_index.py",
    "tests/guide.sh",
}
M.RECIPE_RE = re.compile("^(tests/\\S+|luajit |python3 |TAM_TEST_SKIP_OLLAMA=)")
M.TIMED_RECIPE_RE = re.compile("^==> \\[start\\] [^:]+: (.+)$")
M.PAGE_ONLY_OTHER = { ["ROADMAP.md"] = true }

return M