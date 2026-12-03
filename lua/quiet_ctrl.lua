-- quiet_ctrl.lua —— 修正 librime-predict 聯想視窗的按鍵體驗
-- 1) 聯想窗開著時按 Esc：立即關閉聯想窗（不讓 predictor 重新彈出）
-- 2) 聯想窗開著時按 BackSpace / Delete：立即關閉聯想窗並放行按鍵，直接刪字
-- 3) 按 Ctrl / Alt 快捷鍵時暫停聯想，避免複製貼上時彈窗干擾
-- 4) 等主人按下下一個英文字母開始打字時，自動恢復聯想功能

local M = {}
local suspended = false

local function has_popup(ctx)
    return ctx.input == '' and (ctx:is_composing() or ctx:has_menu() or not ctx.composition:empty())
end

local function suspend_prediction(ctx)
    if ctx:get_option('prediction') then
        pcall(function()
            ctx:set_option('prediction', false)
        end)
        suspended = true
    end
end

function M.init(env)
    M.env = env
    suspended = false
end

function M.func(key, env)
    -- 忽略按鍵放開事件
    if key:release() then
        return 2
    end

    local ctx = env.engine.context
    local repr = key:repr() or ''

    -- 1. 聯想窗開著時按 Esc：暫停聯想（徹底清除 predictor 狀態）並關窗，攔截 Esc
    if repr == 'Escape' and has_popup(ctx) then
        suspend_prediction(ctx)
        pcall(function()
            ctx:clear()
        end)
        return 1
    end

    -- 2. 聯想窗開著時按 BackSpace / Delete：暫停聯想並關窗，同時放行按鍵讓系統正常刪字
    if (repr == 'BackSpace' or repr == 'Delete') and has_popup(ctx) then
        suspend_prediction(ctx)
        pcall(function()
            ctx:clear()
        end)
        return 2
    end

    -- 3. 按 Ctrl / Alt 修飾鍵時暫停聯想，避免 Ctrl+C / Ctrl+V 彈窗
    if repr:find('Control', 1, true) ~= nil or repr:find('Alt', 1, true) ~= nil then
        suspend_prediction(ctx)
        return 2
    end

    -- 4. 只有當主人開始輸入一般字母鍵時，才恢復先前暫停的聯想功能
    if suspended and repr:match('^[a-zA-Z]$') then
        pcall(function()
            ctx:set_option('prediction', true)
        end)
        suspended = false
    end

    return 2
end

return M
