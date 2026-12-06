-- dev/version.lua: Version parsing, prompts, and versions step
local utils = require("dev.utils")
local git = require("dev.git")
local claim = require("dev.claim")
local roadmap = require("dev.roadmap")
local posix = require("posix")
local re = require("re")

local M = {}

-- ---------------------------------------------------------------------------
-- 4. Versions (corpus only)
-- ---------------------------------------------------------------------------

function M.parse_semver(ver_str, label)
    local a, b, c = utils.trim(ver_str):match("^(%d+)%.(%d+)%.(%d+)$")
    if not a then
        utils.dev_error(string.format("invalid %s version %q (expected X.Y.Z)", label, tostring(ver_str)))
    end
    return tonumber(a), tonumber(b), tonumber(c)
end

function M.next_versions(ver_str, label)
    local major, minor, patch = M.parse_semver(ver_str, label)
    return string.format("%d.%d.%d", major, minor, patch + 1),
           string.format("%d.%d.0", major, minor + 1)
end

function M.read_corpus_version(root, from_head)
    if from_head then
        local res = git.run_git(root, "show", "HEAD:knowledge/version", { check = false })
        if res.code == 0 then
            return utils.trim(res.stdout)
        else
            -- Version file is new (not in HEAD), return nil to indicate this
            return nil
        end
    end
    local path = posix.join(tostring(root), "knowledge", "version")
    if not posix.is_file(path) then
        utils.dev_error("knowledge/version not found")
    end
    return utils.trim(posix.read_file(path))
end

function M.prompt_bump_choice(lane_label, current_ver, patch_ver, minor_ver)
    while true do
        local prompt = string.format(
            "%s version (%s -> patch %s or minor %s) [p]atch (default) / [m]inor: ",
            lane_label, current_ver, patch_ver, minor_ver
        )
        local ans = utils.trim(utils.read_answer(prompt)):lower()
        if ans == "" or ans == "p" or ans == "patch" then
            return "patch", patch_ver
        end
        if ans == "m" or ans == "minor" then
            return "minor", minor_ver
        end
        print("Please answer 'p' (patch) or 'm' (minor).")
    end
end

function M.prompt_coverage_gap_check()
    while true do
        local ans = utils.trim(utils.read_answer("Run the component coverage gap check? [y/N]: ")):lower()
        if ans == "" or ans == "n" or ans == "no" then
            return false
        end
        if ans == "y" or ans == "yes" then
            return true
        end
        print("Please answer 'y' (yes) or 'n' (no).")
    end
end

function M.prompt_unit_tests()
    while true do
        local ans = utils.trim(utils.read_answer("Run tooling unit tests (test_build_index, etc.)? [y/N]: ")):lower()
        if ans == "" or ans == "n" or ans == "no" then
            return false
        end
        if ans == "y" or ans == "yes" then
            return true
        end
        print("Please answer 'y' (yes) or 'n' (no).")
    end
end

function M.read_command_version(root, from_head)
    if from_head then
        local res = git.run_git(root, "show", "HEAD:src/version.h", { check = false })
        if res.code ~= 0 then return "0.0.0" end
        local m = re.search('^#define\\s+TAM_COMMAND_VERSION\\s+"([^"]+)"', res.stdout, re.M)
        if not m then return "0.0.0" end
        return utils.trim(m:group(1))
    end
    local path = posix.join(tostring(root), "src", "version.h")
    if not posix.is_file(path) then
        return "0.0.0"
    end
    local text = posix.read_file(path)
    local m = re.search('^#define\\s+TAM_COMMAND_VERSION\\s+"([^"]+)"', text, re.M)
    if not m then return "0.0.0" end
    return utils.trim(m:group(1))
end

function M.step_versions(root, changes, claim_state, dry_run, today)
    print("== 4. Versions ==")
    today = today or os.date("%Y-%m-%d")
    local has_corpus = #changes.corpus > 0

    local result = {
        corpus_version = nil,
        summary = nil,
    }

    if not has_corpus then
        print("No corpus changes; version file unchanged.")
        if not dry_run then
            while not result.summary or result.summary == "" do
                result.summary = utils.trim(utils.read_answer("One-line summary: "))
            end
        end
        return result
    end

    local already_bumped = {}
    local need_corpus_bump = false
    local corpus_old, corpus_patch, corpus_minor
    if has_corpus then
        local wt_corpus = M.read_corpus_version(root, false)
        local head_corpus = M.read_corpus_version(root, true)
        if head_corpus == nil then
            -- Version file is new (not in HEAD), treat as needing bump from wt_corpus
            print("Corpus: new version file at " .. wt_corpus)
            need_corpus_bump = true
            corpus_old = wt_corpus
            corpus_patch, corpus_minor = M.next_versions(wt_corpus, "corpus")
            if dry_run then
                print(string.format(
                    "Corpus version (new): %s -> %s (patch, default) or %s (minor)",
                    wt_corpus, corpus_patch, corpus_minor
                ))
            end
        elseif wt_corpus ~= head_corpus then
            print("Corpus: already bumped to " .. wt_corpus)
            already_bumped[#already_bumped + 1] = { wt_corpus, "corpus" }
            result.corpus_version = wt_corpus
            result.summary = roadmap.recover_existing_summary(root, wt_corpus, "corpus")
        else
            need_corpus_bump = true
            corpus_old = head_corpus
            corpus_patch, corpus_minor = M.next_versions(head_corpus, "corpus")
            if dry_run then
                print(string.format(
                    "Corpus version: %s -> %s (patch, default) or %s (minor)",
                    head_corpus, corpus_patch, corpus_minor
                ))
            end
        end
    end

    if dry_run then
        return result
    end

    local corpus_choice_kind, corpus_choice_ver
    if need_corpus_bump then
        corpus_choice_kind, corpus_choice_ver = M.prompt_bump_choice("Corpus", corpus_old, corpus_patch, corpus_minor)
        result.corpus_version = corpus_choice_ver
    end

    if need_corpus_bump or not result.summary then
        while not result.summary or result.summary == "" do
            result.summary = utils.trim(utils.read_answer("One-line summary: "))
        end
    end

    local edited_files = {}
    local texts = {}
    if need_corpus_bump then
        local targets = { "knowledge/version", "ROADMAP.md" }
        claim.step_claim(root, targets, claim_state, false)
        local touched = roadmap.apply_corpus_version_edits(root, corpus_old, corpus_choice_ver, result.summary, today, texts)
        for i = 1, #touched do edited_files[#edited_files + 1] = touched[i] end
    end

    local roadmap_path = posix.join(tostring(root), "ROADMAP.md")
    local missing = {}
    for i = 1, #already_bumped do
        local ver, kind = already_bumped[i][1], already_bumped[i][2]
        if not roadmap.history_row_present(roadmap.staged_text(texts, roadmap_path), ver, kind) then
            missing[#missing + 1] = { ver, kind }
        end
    end
    if #missing > 0 then
        claim.step_claim(root, { "ROADMAP.md" }, claim_state, false)
        for i = 1, #missing do
            local ver, kind = missing[i][1], missing[i][2]
            roadmap.insert_history_row(texts, roadmap_path, ver, kind, result.summary, today)
            print(string.format("Added the missing ROADMAP history row for %s %s.", kind, ver))
        end
        edited_files[#edited_files + 1] = "ROADMAP.md"
    end
    roadmap.write_staged(texts)

    for i = 1, #edited_files do
        local rel = edited_files[i]
        if not utils.is_list_member(changes.paths, rel) then
            changes.paths[#changes.paths + 1] = rel
            if rel:sub(1, 10) == "knowledge/" then
                changes.corpus[#changes.corpus + 1] = rel
            else
                changes.other[#changes.other + 1] = rel
            end
        end
    end

    return result
end

return M
