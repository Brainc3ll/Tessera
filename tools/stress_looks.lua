-- Stress test of styles and layouts (2.3): saving, sharing, applying and undoing them in
-- many combinations, with every ready-made layout and every built-in style, random series of
-- actions and damaged saved data. Loads the addon through the mock (tools/mock_run.lua), like
-- tools/fuzz_blocks.lua. Prints each problem; the exit code is 1 if there is one.
-- Run from the addon folder:   lua5.1 tools/stress_looks.lua . [seed]
local dir = arg[1] or "."
local seed = tonumber(arg[2]) or 2300
local rawArgs = { arg[1], arg[2], arg[3] }
arg = { [0] = "tools/mock_run.lua", dir, "enUS" }
local realPrint = print
print = function() end
os.getenv = (function(get) return function(k) if k == "TESSERA_EXPORT_NS" then return "1" end return get(k) end end)(os.getenv)
dofile(dir .. "/tools/mock_run.lua")
local ns = assert(TESSERA_NS, "the mock did not export the addon")
local function RunTimers() -- the mock keeps C_Timer.After callbacks in a list
    for _ = 1, 3 do
        local list = _G.__timers or {}
        _G.__timers = {}
        for _, fn in ipairs(list) do pcall(fn) end
    end
end

local problems = 0
local function Problem(fmt, ...)
    problems = problems + 1
    realPrint("PROBLEM: " .. fmt:format(...))
end

-- deep comparison; returns nil when equal, else the first path that differs
local function Diff(a, b, path)
    path = path or ""
    if type(a) ~= type(b) then return path .. " (" .. type(a) .. " / " .. type(b) .. ")" end
    if type(a) ~= "table" then
        if a == b or (type(a) == "number" and math.abs(a - b) < 0.011) then return nil end
        return path .. " (" .. tostring(a) .. " / " .. tostring(b) .. ")"
    end
    for k, v in pairs(a) do
        local d = Diff(v, b[k], path .. "." .. tostring(k))
        if d then return d end
    end
    for k, v in pairs(b) do
        if a[k] == nil then return path .. "." .. tostring(k) .. " (nil / " .. tostring(v) .. ")" end
    end
    return nil
end

local LAYOUT = { "point", "dock", "anchor", "edges", "stretch", "look", "pinH", "pinV", "pinAt", "pinIgnore" }
local function Pick(fields, onlyShown)
    local out = {}
    for key, cfg in pairs(ns.db.blocks) do
        if not onlyShown or cfg.enabled ~= false then
            local t = {}
            for _, f in ipairs(fields) do t[f] = ns.DeepCopy(cfg[f]) end
            t.enabled = cfg.enabled ~= false
            out[key] = t
        end
    end
    return out
end
-- An anchored group's place is its saved anchor point (pinAt): its head's point is worked out
-- again after each layout pass from the blocks' sizes (Core/GroupPin.lua), so it is left out
local function LayoutOf()
    local out = Pick(LAYOUT, true)
    for key, t in pairs(out) do
        if (t.pinH or t.pinV) and t.pinAt and not t.anchor and not t.stretch then t.point = nil end
        out[key] = t
    end
    return out
end
local function StyleOf()
    local out = Pick(ns.STYLE_KEYS)
    for key in pairs(out) do
        if ns.IsSpacerKey(key) then out[key] = nil end -- a layout carries its spacers whole
    end
    for _, t in pairs(out) do t.enabled, t.height = nil, nil end -- a layout carries the heights too
    out.__theme, out.__groupLook, out.__gap = ns.db.theme, ns.DeepCopy(ns.db.groupLook), ns.db.jointGap
    return out
end

local function Try(what, fn, ...)
    local ok, a, b = pcall(fn, ...)
    if not ok then Problem("%s: Lua error %s", what, tostring(a)) end
    RunTimers()
    return ok and a, b
end

-- one anchored group and a block left out of it, so the 2.2 anchor is in every text
local function AddAnchor()
    for key, cfg in pairs(ns.db.blocks) do
        if cfg.enabled ~= false and not cfg.dock and not (cfg.anchor and (cfg.anchor.below or cfg.anchor.above)) then
            -- the way the player sets it: the point is saved where the group is now
            ns:SetGroupPin(key, "center", "bottom")
            ns:RefreshAllBlocks()
            RunTimers()
            return key
        end
    end
end

local themes = {}
for _, t in ipairs(ns.themes) do themes[#themes + 1] = t.key end
local sv = ns.sv
local savedStyles, savedLayouts = sv.myStyles, sv.myLayouts
sv.myStyles, sv.myLayouts = {}, {}

---------------------------------------------------------------------------
-- 1. every ready-made layout x every built-in style: round trips
---------------------------------------------------------------------------
local count = 0
for _, preset in ipairs(ns.PRESETS) do
    for ti, theme in ipairs(themes) do
        Try("reset " .. preset, ns.ResetProfile, ns, preset)
        Try("theme " .. theme, ns.ApplyTheme, ns, theme)
        local root = AddAnchor()
        if ti % 2 == 0 and root then ns.db.blocks[root].pinIgnore = true end
        local layout, style = LayoutOf(), StyleOf()
        local tl, ts = ns:ExportLayout(), ns:ExportStyle()
        -- the texts of the active profile give the same profile back
        Try("layout onto itself", ns.ImportLayout, ns, tl)
        local d = Diff(layout, LayoutOf())
        if d then Problem("%s/%s: layout onto itself changes %s", preset, theme, d) end
        Try("style onto itself", ns.ImportStyle, ns, ts)
        d = Diff(style, StyleOf())
        if d then Problem("%s/%s: style onto itself changes %s", preset, theme, d) end
        -- onto another layout and style, the placement and the look come back
        local other = ns.PRESETS[(count % #ns.PRESETS) + 1]
        Try("reset other", ns.ResetProfile, ns, other)
        Try("theme other", ns.ApplyTheme, ns, themes[((ti + 3) % #themes) + 1])
        local otherStyle = StyleOf()
        Try("layout", ns.ImportLayout, ns, tl)
        d = Diff(layout, LayoutOf())
        if d then Problem("%s/%s onto %s: layout differs at %s", preset, theme, other, d) end
        d = Diff(otherStyle, StyleOf())
        if d then Problem("%s/%s onto %s: a layout changed the look at %s", preset, theme, other, d) end
        local placed = LayoutOf()
        Try("style", ns.ImportStyle, ns, ts)
        d = Diff(placed, LayoutOf())
        if d then Problem("%s/%s: a style moved blocks at %s", preset, theme, d) end
        -- applying twice is the same as once
        local once = LayoutOf()
        Try("layout twice", ns.ImportLayout, ns, tl)
        d = Diff(once, LayoutOf())
        if d then Problem("%s/%s: layout applied twice differs at %s", preset, theme, d) end
        -- the export of the result is the same text again (no drift)
        if ns:ExportLayout() ~= tl and Diff(layout, LayoutOf()) == nil then
            local again = ns:ExportLayout()
            Try("layout re-export", ns.ImportLayout, ns, again)
            d = Diff(layout, LayoutOf())
            if d then Problem("%s/%s: re-exported layout drifts at %s", preset, theme, d) end
        end
        count = count + 1
    end
end
realPrint(("1. %d layout x style combinations"):format(count))

---------------------------------------------------------------------------
-- 2. saved under a name: apply / undo give exactly the profile back, in every order
---------------------------------------------------------------------------
-- The active profile, without what is worked out again at each load or layout pass: an
-- anchored group's head point (from pinAt) and the "seen" note of a style's font
local function Snapshot()
    local p = ns.DeepCopy(sv.profiles[ns.profileName])
    p.flareFontSeen = nil
    for _, c in pairs(p.blocks or {}) do
        if (c.pinH or c.pinV) and c.pinAt and not c.anchor and not c.stretch then c.point = nil end
    end
    return p
end
local ORDERS = {
    { "style", "layout" }, { "layout", "style" }, { "style", "style" }, { "layout", "layout" },
}
local cases = 0
for pi, preset in ipairs(ns.PRESETS) do
    Try("reset", ns.ResetProfile, ns, preset)
    Try("theme", ns.ApplyTheme, ns, themes[(pi % #themes) + 1])
    AddAnchor()
    sv.myStyles, sv.myLayouts = {}, {}
    ns:SaveMyLook("style", "S")
    ns:SaveMyLook("layout", "L")
    for _, order in ipairs(ORDERS) do
        Try("reset 2", ns.ResetProfile, ns, ns.PRESETS[((pi + 2) % #ns.PRESETS) + 1])
        local before = Snapshot()
        for _, kind in ipairs(order) do
            local snap = Snapshot()
            if not Try("apply", ns.ApplyMyLook, ns, kind, kind == "style" and "S" or "L") then
                Problem("%s: apply %s failed", preset, kind)
            end
            if not ns:CanUndoMyLook(kind) then Problem("%s: no undo after applying %s", preset, kind) end
            Try("undo", ns.UndoMyLook, ns, kind)
            local d = Diff(snap, Snapshot())
            if d then Problem("%s: undo of %s does not give the profile back at %s", preset, kind, d) end
            Try("apply again", ns.ApplyMyLook, ns, kind, kind == "style" and "S" or "L")
        end
        cases = cases + 1
        -- Ctrl+Z (placement undo) after applying a layout puts the placement back
        Try("reset 3", ns.ResetProfile, ns, preset)
        AddAnchor()
        local placed = LayoutOf()
        Try("apply L", ns.ApplyMyLook, ns, "layout", "L")
        Try("ctrl z", ns.Undo, ns)
        local d = Diff(placed, LayoutOf())
        if d then Problem("%s: Ctrl+Z after applying a layout differs at %s", preset, d) end
        if ns:CanUndoMyLook("layout") and Diff(before, Snapshot()) == nil then
            Problem("%s: undo still offered after Ctrl+Z", preset)
        end
    end
end
realPrint(("2. %d apply / undo orders"):format(cases))

---------------------------------------------------------------------------
-- 3. undo never overwrites a profile replaced since (demo, preset, profile switch)
---------------------------------------------------------------------------
do
    Try("reset", ns.ResetProfile, ns, "top")
    sv.myLayouts = {}
    ns:SaveMyLook("layout", "L")
    local real = Snapshot()
    local name = ns.profileName
    -- demo
    if ns.StartDemo then
        Try("demo", ns.StartDemo, ns)
        Try("apply in demo", ns.ApplyMyLook, ns, "layout", "L")
        Try("stop demo", ns.StopDemo, ns)
        if ns:CanUndoMyLook("layout") then Problem("demo: undo still offered after the demo") end
        Try("undo after demo", ns.UndoMyLook, ns, "layout")
        local d = Diff(real, ns.DeepCopy(sv.profiles[name]))
        if d then Problem("demo: the real profile changed at %s", d) end
    end
    -- profile switch A -> B -> A
    Try("apply", ns.ApplyMyLook, ns, "layout", "L")
    Try("create B", ns.CreateProfile, ns, "Stress B")
    Try("back to A", ns.SetProfile, ns, name)
    if ns:CanUndoMyLook("layout") then Problem("switch: undo still offered after A -> B -> A") end
    Try("delete B", ns.DeleteProfile, ns, "Stress B")
    -- ready-made layout replaces the table
    Try("apply", ns.ApplyMyLook, ns, "layout", "L")
    Try("preset", ns.ResetProfile, ns, "left")
    local afterPreset = Snapshot()
    Try("undo after preset", ns.UndoMyLook, ns, "layout")
    local d = Diff(afterPreset, Snapshot())
    if d then Problem("preset: undo after a ready-made layout changed %s", d) end
    -- per-character profiles
    if ns.SetUseGlobal then
        local was = sv.useGlobal
        Try("per character", ns.SetUseGlobal, ns, not was)
        Try("apply per char", ns.ApplyMyLook, ns, "layout", "L")
        Try("undo per char", ns.UndoMyLook, ns, "layout")
        Try("back", ns.SetUseGlobal, ns, was)
    end
end
realPrint("3. demo, profile switch, ready-made layout, per-character mode")

---------------------------------------------------------------------------
-- 4. damaged saved lists and texts: no error, nothing deleted
---------------------------------------------------------------------------
do
    local junkTexts = { "", " ", "TESSERA2:", "TESSERA2:!!!!", "TESSERA:abc", string.rep("A", 20000),
        "|cffff0000red|r", ns:ExportProfile(), ns:ExportStyle():sub(1, 40) }
    for i, t in ipairs(junkTexts) do
        for _, kind in ipairs({ "style", "layout" }) do
            local ok = Try("save junk " .. i, ns.SaveMyLook, ns, kind, "junk" .. i, t)
            if ok and i ~= 8 then Problem("junk text %d kept as a %s", i, kind) end
            if ok and i == 8 then Problem("a profile text kept as a %s", kind) end
        end
    end
    local lists = { "x", 5, true, { 1, 2, 3 }, { { name = "a" } }, { { text = "b" } },
        { [1] = { name = "ok", text = ns:ExportStyle() }, [3] = { name = "hole", text = ns:ExportStyle() } },
        { { name = { }, text = "t" }, { name = "n", text = { } } } }
    for i, list in ipairs(lists) do
        sv.myStyles = list
        Try("list " .. i, ns.GetMyLooks, ns, "style")
        Try("find " .. i, ns.FindMyLook, ns, "style", "ok")
        Try("apply " .. i, ns.ApplyMyLook, ns, "style", "ok")
        Try("save " .. i, ns.SaveMyLook, ns, "style", "new")
        Try("rename " .. i, ns.RenameMyLook, ns, "style", "ok", "ok2")
        Try("delete " .. i, ns.DeleteMyLook, ns, "style", "nope")
    end
    -- names
    sv.myStyles = {}
    local names = { "|cffff0000Red|r", "||", "a\nb", string.rep("é", 40), "  x  ", "X", "x", "%s %d", "\0" }
    for _, n in ipairs(names) do Try("name", ns.SaveMyLook, ns, "style", n) end
    if not ns:FindMyLook("style", "x") then Problem("name '  x  ' not trimmed to 'x'") end
    for _, e in ipairs(ns:GetMyLooks("style")) do
        if #e.name > 48 then Problem("name longer than 48 bytes: %d", #e.name) end
    end
    -- many entries
    sv.myLayouts = {}
    local t = ns:ExportLayout()
    for i = 1, 500 do ns:SaveMyLook("layout", "L" .. i, t) end
    if #ns:GetMyLooks("layout") ~= 500 then Problem("500 layouts: %d kept", #ns:GetMyLooks("layout")) end
    Try("apply 500th", ns.ApplyMyLook, ns, "layout", "L500")
end
realPrint("4. damaged lists, texts and names")

---------------------------------------------------------------------------
-- 5. random series of actions, with a check after each
---------------------------------------------------------------------------
math.randomseed(seed)
sv.myStyles, sv.myLayouts = {}, {}
local ACTIONS = {
    function() ns:ResetProfile(ns.PRESETS[math.random(#ns.PRESETS)]) end,
    function() ns:ApplyTheme(themes[math.random(#themes)]) end,
    function() local k = math.random(2) == 1 and "style" or "layout"; ns:SaveMyLook(k, "R" .. math.random(6)) end,
    function()
        local k = math.random(2) == 1 and "style" or "layout"
        local before = Snapshot()
        if ns:ApplyMyLook(k, "R" .. math.random(6)) then
            if math.random(2) == 1 then
                ns:UndoMyLook(k)
                local d = Diff(before, Snapshot())
                if d then Problem("random: undo differs at %s", d) end
            end
        end
    end,
    function() ns:UpdateMyLook(math.random(2) == 1 and "style" or "layout", "R" .. math.random(6)) end,
    function() ns:RenameMyLook(math.random(2) == 1 and "style" or "layout", "R" .. math.random(6), "R" .. math.random(6)) end,
    function() ns:DeleteMyLook(math.random(2) == 1 and "style" or "layout", "R" .. math.random(6)) end,
    function()
        local c = ns.db.blocks.gold
        if c and c.enabled ~= false and not c.dock then
            c.point = { "CENTER", "CENTER", math.random(-400, 400), math.random(-300, 300) }
            ns:RefreshAllBlocks()
        end
    end,
    function() AddAnchor() end,
    function() if ns.CanUndo and ns:CanUndo() then ns:Undo() end end,
    function()
        local k = math.random(2) == 1 and "style" or "layout"
        local e = ns:GetMyLooks(k)[1]
        if e then ns:SaveMyLook(k, "copy" .. math.random(3), e.text) end
    end,
}
for step = 1, 1500 do
    local i = math.random(#ACTIONS)
    Try("random step " .. step .. " action " .. i, ACTIONS[i])
    -- names stay unique and entries well formed
    for _, k in ipairs({ "style", "layout" }) do
        local seen = {}
        for _, e in ipairs(ns:GetMyLooks(k)) do
            if seen[e.name] then Problem("random step %d: name %s twice", step, e.name) end
            seen[e.name] = true
            if ns:GetExportKind(e.text) ~= k then Problem("random step %d: %s entry with a wrong text", step, k) end
        end
    end
    if problems > 40 then break end
end
realPrint(("5. random series (seed %d)"):format(seed))

---------------------------------------------------------------------------
-- 6. cases that went wrong once (tools/looks_cases.lua)
---------------------------------------------------------------------------
do
    local verbose = false
    for _, v in ipairs(rawArgs) do if v == "verbose" then verbose = true end end
    local function Upvalue(fn, wanted)
        for i = 1, 40 do
            local name, v = debug.getupvalue(fn, i)
            if not name then break end
            if name == wanted then return v end
        end
    end
    local DecodeRaw = assert(Upvalue(ns.GetExportKind, "DecodeRaw"), "DecodeRaw not found")
    local Encode = assert(Upvalue(ns.ExportLayout, "Encode"), "Encode not found")
    local function Ser(v)
        if type(v) ~= "table" then return tostring(v) end
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        local out = {}
        for _, k in ipairs(keys) do out[#out + 1] = tostring(k) .. "=" .. Ser(v[k]) end
        return "{" .. table.concat(out, ",") .. "}"
    end
    local function DiffList(a, b, path, out, skip)
        out = out or {}
        if type(a) == "table" and type(b) == "table" then
            local seen = {}
            for k, v in pairs(a) do
                seen[k] = true
                if not (skip and skip[k]) then DiffList(v, b[k], path .. "." .. tostring(k), out, nil) end
            end
            for k, v in pairs(b) do
                if not seen[k] and not (skip and skip[k]) then DiffList(nil, v, path .. "." .. tostring(k), out, nil) end
            end
        elseif a ~= b and not (type(a) == "number" and type(b) == "number" and math.abs(a - b) < 1e-6) then
            out[#out + 1] = path .. ": " .. Ser(a) .. " ~= " .. Ser(b)
        end
        return out
    end
    local function T(name, fn)
        local ok, err = xpcall(fn, debug.traceback)
        if not ok then Problem("case %s: Lua error %s", name, tostring(err)) end
    end
    local function Report(tag, name, lines)
        if tag == "BUG" then
            Problem("case %s%s", name, lines and lines[1] and (": " .. tostring(lines[1])) or "")
        elseif verbose and tag ~= "ok" then
            realPrint(("[%s] %s"):format(tag, name))
            for i, l in ipairs(lines or {}) do if i <= 25 then realPrint("    " .. l) end end
        end
    end
    local function Fresh(preset)
        if ns:IsDemoActive() then ns:StopDemo() end
        ns.sv.useGlobal = true
        ns:SetProfile(ns.DEFAULT_PROFILE)
        for _, name in ipairs(ns:GetProfileNames()) do
            if name ~= ns.DEFAULT_PROFILE then ns:DeleteProfile(name) end
        end
        ns:ResetProfile(preset or "top")
        RunTimers()
        ns:UpdateLayout()
        RunTimers()
    end
    local function Rects()
        local r = {}
        for key, f in pairs(ns.frames) do
            if f:IsShown() and ns.db.blocks[key] then
                local l, b, rr, t = ns:GetRectUI(f)
                if l then r[key] = { math.floor(l + 0.5), math.floor(b + 0.5), math.floor(rr + 0.5), math.floor(t + 0.5) } end
            end
        end
        return r
    end
    TesseraDB = ns.sv
    local cases = dofile(dir .. "/tools/looks_cases.lua")
    cases(ns, { Flush = RunTimers, DecodeRaw = DecodeRaw, Encode = Encode, Diff = DiffList, Ser = Ser, T = T, Report = Report,
        Fresh = Fresh, Rects = Rects })
end
realPrint("6. cases that went wrong once")

sv.myStyles, sv.myLayouts = savedStyles, savedLayouts
realPrint(("Styles and layouts stress: %d problem(s)"):format(problems))
os.exit(problems > 0 and 1 or 0)
