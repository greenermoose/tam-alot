-- dev/constants.lua: Data tables shared by dev modules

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

return M
