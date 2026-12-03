-- user_predict.lua —— 輕量級個人聯想詞自動學習（不干涉正常打字排序）
-- 記錄「上一個上屏詞 -> 下一個上屏詞」的頻率到 user_predict.txt
-- 當聯想窗彈出（ctx.input == ""）時，把主人最常用的下一個詞排到最前面（標記 ★）

local M = {}

local PAIRS = {}
local LOADED = false
local LAST_WORD = nil
local DB_PATH = nil

local function get_db_path()
    if DB_PATH then return DB_PATH end
    local ok, dir = pcall(function() return rime_api.get_user_data_dir() end)
    if not ok or not dir or dir == '' then
        dir = (os.getenv('APPDATA') or '.') .. '\\Rime'
    end
    DB_PATH = dir .. '\\user_predict.txt'
    return DB_PATH
end

local function is_cjk_word(s)
    if not s or s == '' then return false end
    local n = 0
    for _, cp in utf8.codes(s) do
        if cp < 0x3400 or cp > 0x9FFF then
            return false
        end
        n = n + 1
    end
    return n >= 1 and n <= 8
end

local function load_pairs()
    if LOADED then return end
    LOADED = true
    local f = io.open(get_db_path(), 'r')
    if not f then return end
    for line in f:lines() do
        local prev, nxt, cnt = line:match('^([^\t]+)\t([^\t]+)\t(%d+)$')
        if prev and nxt and cnt then
            PAIRS[prev] = PAIRS[prev] or {}
            PAIRS[prev][nxt] = tonumber(cnt) or 1
        end
    end
    f:close()
end

local function save_pairs()
    local f = io.open(get_db_path(), 'w')
    if not f then return end
    for prev, nexts in pairs(PAIRS) do
        for nxt, cnt in pairs(nexts) do
            f:write(prev .. '\t' .. nxt .. '\t' .. tostring(cnt) .. '\n')
        end
    end
    f:close()
end

function M.init(env)
    pcall(load_pairs)
    env.commit_conn = env.engine.context.commit_notifier:connect(function(ctx)
        pcall(function()
            local text = ctx:get_commit_text()
            if is_cjk_word(text) then
                if LAST_WORD and LAST_WORD ~= text then
                    PAIRS[LAST_WORD] = PAIRS[LAST_WORD] or {}
                    PAIRS[LAST_WORD][text] = (PAIRS[LAST_WORD][text] or 0) + 1
                    save_pairs()
                end
                LAST_WORD = text
            else
                LAST_WORD = nil
            end
        end)
    end)
end

function M.fini(env)
    if env.commit_conn then
        pcall(function() env.commit_conn:disconnect() end)
        env.commit_conn = nil
    end
end

function M.func(input, env)
    local ctx = env.engine.context
    -- 只有在「純聯想窗」（無輸入碼且聯想開啟）時才介入；正常打字完全不動
    if ctx.input ~= '' or not ctx:get_option('prediction') or not LAST_WORD then
        for cand in input:iter() do
            yield(cand)
        end
        return
    end

    local nexts = PAIRS[LAST_WORD]
    if not nexts then
        for cand in input:iter() do
            yield(cand)
        end
        return
    end

    -- 取出前 3 個最常用搭配
    local list = {}
    for w, c in pairs(nexts) do
        table.insert(list, { word = w, count = c })
    end
    table.sort(list, function(a, b) return a.count > b.count end)

    local seen = {}
    local limit = math.min(#list, 3)
    for i = 1, limit do
        local w = list[i].word
        seen[w] = true
        yield(Candidate('prediction', 0, 0, w, '★'))
    end

    -- 接著輸出原本 predict.db 的候選詞（去掉重複）
    for cand in input:iter() do
        if not seen[cand.text] then
            yield(cand)
        end
    end
end

return M
