-- Cases of styles and layouts that went wrong once (2.3, found by an independent test pass):
-- each one reports "ok" or "BUG". Run by tools/stress_looks.lua (section 6); DIFF and INFO lines
-- are shown only with: lua5.1 tools/stress_looks.lua . <seed> verbose
return function(ns, H)
local T, Report, Fresh, Flush, Diff, Ser, DecodeRaw, Rects = H.T, H.Report, H.Fresh, H.Flush, H.Diff, H.Ser, H.DecodeRaw, H.Rects

-- 1. Tessera's own launcher (kind "tessera") through profile and layout texts
T("tessera launcher", function()
    Fresh("top")
    local src
    for _, s in ipairs(ns:GetLauncherSources()) do if s.kind == "tessera" then src = s end end
    local key = ns:AddLauncher(src)
    ns.db.blocks[key].dock = { to = "gold", side = "RIGHT" }
    ns:UpdateLayout()
    assert(ns.db.blocks[key].enabled ~= false)
    local raw = DecodeRaw(ns:ExportProfile())
    local inText = raw.blocks[key] ~= nil
    local clean = ns:DecodeProfile(ns:ExportProfile())
    local lines = { "key " .. key .. " in exported text: " .. tostring(inText) .. "; after DecodeProfile: " .. tostring(clean.blocks[key] ~= nil) }
    -- my layout saved then applied on the same profile
    assert(ns:SaveMyLook("layout", "WithTessera"))
    assert(ns:ApplyMyLook("layout", "WithTessera"))
    lines[#lines + 1] = "after ApplyMyLook(own layout): enabled=" .. tostring(ns.db.blocks[key].enabled) .. " dock=" .. Ser(ns.db.blocks[key].dock)
    ns:DeleteMyLook("layout", "WithTessera")
    Report((clean.blocks[key] and ns.db.blocks[key].enabled) and "ok" or "BUG", "Tessera's own launcher survives export/import", lines)
end)

-- 2. A launcher's own look in a style text
T("launcher style", function()
    Fresh("top")
    local src = ns:GetLauncherSources()[1]
    local key = ns:AddLauncher(src)
    ns.db.blocks[key].dock = { to = "gold", side = "RIGHT" }
    ns.db.blocks[key].fontSize = 20
    ns.db.blocks[key].iconSize = 30
    ns.db.blocks.gold.fontSize = 11
    local raw = DecodeRaw(ns:ExportStyle())
    assert(ns:SaveMyLook("style", "LauncherBig"))
    ns.db.blocks[key].fontSize = 8
    ns.db.blocks[key].iconSize = 0
    assert(ns:ApplyMyLook("style", "LauncherBig"))
    local c = ns.db.blocks[key]
    Report((c.fontSize == 20 and c.iconSize == 30) and "ok" or "BUG", "launcher keeps its own look through My styles (" .. src.kind .. ")", {
        "style text has launcher block: " .. tostring(raw.blocks[key] ~= nil) .. ", base = " .. tostring(raw.base),
        "after apply: fontSize=" .. tostring(c.fontSize) .. " (saved 20) iconSize=" .. tostring(c.iconSize) .. " (saved 30)" })
    ns:DeleteMyLook("style", "LauncherBig")
    -- the same with a DataBroker block
    local bsrc = ns:GetBrokerSources()[1]
    if bsrc then
        local bkey = ns:AddBroker(bsrc)
        ns.db.blocks[bkey].fontSize = 19
        assert(ns:SaveMyLook("style", "BrokerBig"))
        ns.db.blocks[bkey].fontSize = 7
        assert(ns:ApplyMyLook("style", "BrokerBig"))
        Report(ns.db.blocks[bkey].fontSize == 19 and "ok" or "BUG", "DataBroker block keeps its own look through My styles", {
            "after apply: fontSize=" .. tostring(ns.db.blocks[bkey].fontSize) .. " (saved 19)" })
        ns:DeleteMyLook("style", "BrokerBig")
    end
end)

-- 3. A group's scale in a layout
T("group scale", function()
    Fresh("top")
    ns:UpdateLayout()
    local root = ns:GetRoot("gold")
    local rc = ns.db.blocks[root]
    ns:SetGroupScale(root, 1.5)
    local saved = { scale = rc.scale, point = Ser(rc.point) }
    assert(ns:SaveMyLook("layout", "Scaled"))
    ns:SetGroupScale(root, 1)
    assert(ns:ApplyMyLook("layout", "Scaled"))
    rc = ns.db.blocks[root]
    local raw = DecodeRaw(ns:GetMyLooks("layout")[#ns:GetMyLooks("layout")].text)
    Report(rc.scale == saved.scale and "ok" or "BUG", "group scale follows a layout", {
        "root " .. root .. " saved: scale=" .. tostring(saved.scale) .. " point=" .. saved.point,
        "after apply: scale=" .. tostring(rc.scale) .. " point=" .. Ser(rc.point),
        "text carries scale: " .. tostring(raw.blocks[root].scale) })
    ns:DeleteMyLook("layout", "Scaled")
end)

-- 4. Frozen state
T("frozen", function()
    Fresh("top")
    local root = ns:GetRoot("gold")
    assert(not ns:IsFrozen(root))
    assert(ns:SaveMyLook("layout", "Unfrozen"))
    ns:SetFrozen(root, true)
    assert(ns:ApplyMyLook("layout", "Unfrozen"))
    Report(ns:IsFrozen(root) and "BUG" or "ok", "a layout saved unfrozen unfreezes the group", {
        "frozen after apply: " .. tostring(ns.db.blocks[root].frozen) })
    ns:DeleteMyLook("layout", "Unfrozen")
end)

-- 5. Missing DataBroker block in the middle of a row
T("broker gap", function()
    Fresh("top")
    local bsrc = ns:GetBrokerSources()[1]
    local bkey = ns:AddBroker(bsrc)
    -- put it in the row: gold -> broker -> (what was after gold)
    local after
    for k, c in pairs(ns.db.blocks) do if c.dock and c.dock.to == "gold" and c.dock.side == "RIGHT" then after = k end end
    ns.db.blocks[bkey].dock = { to = "gold", side = "RIGHT" }
    if after then ns.db.blocks[after].dock = { to = bkey, side = "RIGHT" } end
    ns:UpdateLayout()
    local text = ns:ExportLayout()
    -- the other player has not this addon
    local lib = LibStub("LibDataBroker-1.1")
    local obj = lib:GetDataObjectByName(bsrc.name)
    local real = lib.GetDataObjectByName
    lib.GetDataObjectByName = function(self, name) if name == bsrc.name then return nil end return real(self, name) end
    ns:RemoveBroker(bkey)
    ns:ResetProfile("left")
    Flush()
    assert(ns:ImportLayout(text))
    ns:UpdateLayout()
    local c = after and ns.db.blocks[after]
    Report((not c or c.dock or c.point) and "ok" or "BUG", "a row keeps together when a DataBroker block in it is missing", {
        "block after the broker: " .. tostring(after) .. " dock=" .. Ser(c and c.dock) .. " point=" .. Ser(c and c.point) .. " anchor=" .. Ser(c and c.anchor) })
    lib.GetDataObjectByName = real
    local _ = obj
end)

-- 6. Unknown (Forever-only / newer) block in the middle of a row
T("unknown gap", function()
    Fresh("top")
    local text = ns:ExportLayout()
    local raw = DecodeRaw(text)
    raw.blocks.futureBlock = { enabled = true, dock = { to = "gold", side = "RIGHT" } }
    local after
    for k, c in pairs(raw.blocks) do if k ~= "futureBlock" and type(c.dock) == "table" and c.dock.to == "gold" and c.dock.side == "RIGHT" then after = k end end
    if after then raw.blocks[after].dock = { to = "futureBlock", side = "RIGHT" } end
    local t2 = H.Encode(raw)
    ns:ResetProfile("left")
    Flush()
    assert(ns:ImportLayout(t2))
    local c = after and ns.db.blocks[after]
    Report((not c or c.dock or c.point) and "ok" or "BUG", "a row keeps together when a block in it does not exist here", {
        "block after the unknown block: " .. tostring(after) .. " dock=" .. Ser(c and c.dock) .. " point=" .. Ser(c and c.point) })
end)

-- 2b. a minimap launcher's (libdbicon / frame) own look in a style text
T("launcher style 2", function()
    Fresh("top")
    for _, src in ipairs(ns:GetLauncherSources()) do
        if src.kind ~= "tessera" then
            local key = ns:AddLauncher(src)
            ns.db.blocks[key].dock = { to = "gold", side = "RIGHT" }
            ns.db.blocks[key].fontSize = 20
            assert(ns:SaveMyLook("style", "L2"))
            ns.db.blocks[key].fontSize = 8
            assert(ns:ApplyMyLook("style", "L2"))
            Report(ns.db.blocks[key].fontSize == 20 and "ok" or "BUG", "launcher (" .. src.kind .. ") keeps its own look through My styles",
                { "after apply: fontSize=" .. tostring(ns.db.blocks[key].fontSize) .. " (saved 20), base block fontSize=" .. tostring(ns.db.blocks.ammo and ns.db.blocks.ammo.fontSize) })
            ns:DeleteMyLook("style", "L2")
            break
        end
    end
end)

-- 5b. geometry of the split row
T("broker gap geometry", function()
    MOCK_GEOMETRY = true
    Fresh("top")
    local src
    for _, s in ipairs(ns:GetLauncherSources()) do if s.kind == "libdbicon" then src = s end end
    if not src then Report("skip", "no libdbicon launcher") MOCK_GEOMETRY = false return end
    local key = ns:AddLauncher(src)
    local after
    for k, c in pairs(ns.db.blocks) do if c.dock and c.dock.to == "gold" and c.dock.side == "RIGHT" then after = k end end
    ns.db.blocks[key].dock = { to = "gold", side = "RIGHT" }
    ns.db.blocks[after].dock = { to = key, side = "RIGHT" }
    ns:UpdateLayout() Flush() ns:UpdateLayout()
    local before = Rects()
    local text = ns:ExportLayout()
    -- the receiving player has not this minimap button
    local real = ns.IsLauncherAvailable
    ns.IsLauncherAvailable = function(self, cfg) if cfg.launcher and cfg.launcher.source == src.source then return false end return real(self, cfg) end
    ns:RemoveLauncher(key)
    assert(ns:ImportLayout(text))
    ns:UpdateLayout() Flush() ns:UpdateLayout()
    local now = Rects()
    local lines = {}
    lines[1] = "gold before " .. Ser(before.gold) .. " now " .. Ser(now.gold)
    lines[2] = after .. " before " .. Ser(before[after]) .. " now " .. Ser(now[after])
    -- overlaps between shown blocks
    local keys = {}
    for k in pairs(now) do keys[#keys + 1] = k end
    table.sort(keys)
    local overlaps = 0
    for i = 1, #keys do for j = i + 1, #keys do
        local a, b = now[keys[i]], now[keys[j]]
        if a[1] < b[3] - 1 and b[1] < a[3] - 1 and a[2] < b[4] - 1 and b[2] < a[4] - 1 then
            overlaps = overlaps + 1
            if overlaps <= 4 then lines[#lines + 1] = "overlap " .. keys[i] .. " " .. Ser(a) .. " / " .. keys[j] .. " " .. Ser(b) end
        end
    end end
    lines[#lines + 1] = "overlapping pairs: " .. overlaps .. ", root of " .. after .. ": " .. ns:GetRoot(after)
    Report(ns:GetRoot(after) == ns:GetRoot("gold") and "ok" or "BUG", "minimap launcher missing on the receiving side: the bar stays one group", lines)
    ns.IsLauncherAvailable = real
    MOCK_GEOMETRY = false
end)

-- 7. profile round trip, each ready-made layout
T("profile round trip", function()
    for _, preset in ipairs(ns.PRESETS) do
        Fresh(preset)
        local orig = ns.DeepCopy(ns.db)
        local t1 = ns:ExportProfile()
        assert(ns:ImportProfile(t1, "RT"))
        Flush()
        local d = Diff(orig, ns.db, "db", nil, { styleTrial = true })
        local t2 = ns:ExportProfile()
        local d2 = Diff(DecodeRaw(t1), DecodeRaw(t2), "text")
        for _, l in ipairs(d2) do d[#d + 1] = l end
        Report(#d == 0 and "ok" or "DIFF", "profile round trip " .. preset, d)
        ns:SetProfile(ns.DEFAULT_PROFILE)
        ns:DeleteProfile("RT")
    end
end)

-- 8. layout round trip: each ready-made layout exported, another one applied, then the text
T("layout round trip", function()
    MOCK_GEOMETRY = true
    local FIELDS = { "point", "dock", "anchor", "enabled", "edges", "stretch", "look", "width", "autoWidth", "height", "frozen", "pinH", "pinV", "pinAt", "pinIgnore", "scale" }
    for i, preset in ipairs(ns.PRESETS) do
        Fresh(preset)
        ns:UpdateLayout() Flush() ns:UpdateLayout()
        local fields = {}
        for k, c in pairs(ns.db.blocks) do
            if c.enabled ~= false then
                fields[k] = {}
                for _, f in ipairs(FIELDS) do fields[k][f] = ns.DeepCopy(c[f]) end
            end
        end
        local rects = Rects()
        local text = ns:ExportLayout()
        ns:ResetProfile(ns.PRESETS[i % #ns.PRESETS + 1]) Flush()
        ns:UpdateLayout() Flush()
        assert(ns:ImportLayout(text))
        ns:UpdateLayout() Flush() ns:UpdateLayout() Flush()
        local now = {}
        for k in pairs(fields) do
            local c = ns.db.blocks[k]
            now[k] = {}
            for _, f in ipairs(FIELDS) do now[k][f] = c and ns.DeepCopy(c[f]) end
        end
        local d = Diff(fields, now, "blocks")
        local r2 = Rects()
        local moved = {}
        for k, r in pairs(rects) do
            local q = r2[k]
            if not q or math.abs(q[1] - r[1]) > 1 or math.abs(q[2] - r[2]) > 1 or math.abs(q[3] - r[3]) > 1 or math.abs(q[4] - r[4]) > 1 then
                moved[#moved + 1] = k .. " " .. Ser(r) .. " -> " .. Ser(q)
            end
        end
        for k in pairs(r2) do if not rects[k] then moved[#moved + 1] = k .. " shown now, was hidden" end end
        table.sort(moved)
        for _, l in ipairs(moved) do d[#d + 1] = "RECT " .. l end
        Report(#d == 0 and "ok" or "DIFF", "layout round trip " .. preset .. " (applied over " .. ns.PRESETS[i % #ns.PRESETS + 1] .. ")", d)
    end
    MOCK_GEOMETRY = false
end)

-- 9. style round trip, every style of the list
T("style round trip", function()
    local PLACE = {}
    for _, f in ipairs(ns.POSITION_FIELDS) do PLACE[f] = true end
    for _, f in ipairs({ "pinH", "pinV", "pinAt", "pinIgnore", "width", "autoWidth", "keepLook" }) do PLACE[f] = true end
    local themes = ns:GetAvailableThemes()
    local count = {}
    for i, t in ipairs(themes) do
        Fresh("top")
        ns:ApplyTheme(t.key) Flush()
        local snap = {}
        for k, c in pairs(ns.db.blocks) do
            snap[k] = {}
            for f, v in pairs(c) do if not PLACE[f] then snap[k][f] = ns.DeepCopy(v) end end
        end
        local prof = { theme = ns.db.theme, groupLook = ns.db.groupLook, jointGap = ns.db.jointGap, groupDefaults = ns.DeepCopy(ns.db.groupDefaults), launcherDefaults = ns.DeepCopy(ns.db.launcherDefaults) }
        local text = ns:ExportStyle()
        local other = themes[(i % #themes) + 1].key
        ns:ApplyTheme(other) Flush()
        assert(ns:ImportStyle(text)) Flush()
        local now = {}
        for k, c in pairs(ns.db.blocks) do
            now[k] = {}
            for f, v in pairs(c) do if not PLACE[f] then now[k][f] = ns.DeepCopy(v) end end
        end
        local d = Diff(snap, now, "blocks")
        local p2 = { theme = ns.db.theme, groupLook = ns.db.groupLook, jointGap = ns.db.jointGap, groupDefaults = ns.DeepCopy(ns.db.groupDefaults), launcherDefaults = ns.DeepCopy(ns.db.launcherDefaults) }
        for _, l in ipairs(Diff(prof, p2, "db")) do d[#d + 1] = l end
        -- summarise by field
        local byField = {}
        for _, l in ipairs(d) do
            local f = l:match("^blocks%.[^.]+%.([^.:]+)") or l:match("^(db%.[^.:]+)") or l
            byField[f] = (byField[f] or 0) + 1
            count[f] = (count[f] or 0) + 1
        end
        local lines = {}
        for f, n in pairs(byField) do lines[#lines + 1] = f .. " x" .. n end
        table.sort(lines)
        if #d > 0 then lines[#lines + 1] = "e.g. " .. d[1] end
        Report(#d == 0 and "ok" or "DIFF", "style round trip " .. t.key .. " (applied over " .. other .. ")", lines)
    end
end)

T("hidden after layout", function()
    MOCK_GEOMETRY = true
    for _, pair in ipairs({ { "essentials", "top", "talents" }, { "compact", "gryphons", "friends" }, { "rampart", "essentials", "mail" }, { "forever", "bottom", "legacy" } }) do
        Fresh(pair[1])
        ns:UpdateLayout() Flush() ns:UpdateLayout()
        local before = ns.DeepCopy(ns.db.blocks[pair[3]])
        local shownBefore = ns.frames[pair[3]] and ns.frames[pair[3]]:IsShown()
        local text = ns:ExportLayout()
        ns:ResetProfile(pair[2]) Flush() ns:UpdateLayout() Flush()
        assert(ns:ImportLayout(text))
        ns:UpdateLayout() Flush() ns:UpdateLayout() Flush()
        local after = ns.db.blocks[pair[3]]
        local d = Diff(before, after, pair[3])
        d[#d + 1] = "shown before " .. tostring(shownBefore) .. ", after " .. tostring(ns.frames[pair[3]] and ns.frames[pair[3]]:IsShown()) .. ", ShouldShow " .. tostring(ns:ShouldShow(pair[3]))
        Report("INFO", pair[1] .. " over " .. pair[2] .. ": " .. pair[3], d)
    end
    MOCK_GEOMETRY = false
end)

-- 10. damaged saved lists (holes, wrong types)
T("damaged lists", function()
    Fresh("top")
    local sv = ns.sv
    local good = ns:ExportStyle()
    sv.myStyles = { { name = "A", text = good }, nil, { name = "C", text = good }, { name = "D", text = good } }
    sv.myStyles[2] = nil
    local seen = {}
    for _, e in ipairs(ns:GetMyLooks("style")) do seen[#seen + 1] = e.name end
    local lines = { "listed with a hole at [2]: " .. table.concat(seen, ",") }
    local okSave = ns:SaveMyLook("style", "C")
    lines[#lines + 1] = "saving a second 'C' allowed: " .. tostring(okSave)
    local okDel = ns:DeleteMyLook("style", "A")
    local names = {}
    for k, e in pairs(sv.myStyles) do names[#names + 1] = tostring(k) .. "=" .. tostring(type(e) == "table" and e.name) end
    table.sort(names)
    lines[#lines + 1] = "after deleting A, saved list: " .. table.concat(names, " ")
    Report((#seen == 3 and not okSave) and "ok" or "BUG", "a hole in myStyles hides the entries after it", lines)
    -- other shapes
    local shapes = { "x", 5, true, { "junk", 3, { name = "N" }, { text = good }, { name = {}, text = good } }, { [5] = { name = "Five", text = good } },
        { name = "notalist", text = good } }
    for i, v in ipairs(shapes) do
        sv.myLayouts = v
        local ok, err = pcall(function()
            ns:GetMyLooks("layout")
            ns:FindMyLook("layout", "x")
            ns:SaveMyLook("layout", "New" .. i)
            ns:RenameMyLook("layout", "New" .. i, "Renamed")
            ns:ApplyMyLook("layout", "Renamed")
            ns:UndoMyLook("layout")
            ns:DeleteMyLook("layout", "Renamed")
        end)
        Report(ok and "ok" or "BUG", "myLayouts = " .. Ser(v):sub(1, 60), ok and { "kept: " .. Ser(sv.myLayouts):sub(1, 120) } or { tostring(err) })
    end
    sv.myStyles, sv.myLayouts = nil, nil
end)

-- 11. names
T("names", function()
    Fresh("top")
    local lines = {}
    for _, n in ipairs({ "|cffff0000Red|r", "|TInterface\\Icons\\INV_Misc_QuestionMark:0|t", "||", "|", "%s %d %%", "Raid", "raid", "Raid\t", "\194\160Raid", "a\0b", string.rep("\226\130\172", 30) }) do
        local ok, r = ns:SaveMyLook("style", n)
        lines[#lines + 1] = ("%q -> %s %s"):format(n, tostring(ok), tostring(r))
    end
    -- the messages shown with the name
    local L = ns.L
    local ok, err = pcall(function()
        for _, e in ipairs(ns:GetMyLooks("style")) do
            L.MY_STYLE_APPLIED:format(e.name)
            L.MY_STYLE_SAVED:format(e.name)
        end
    end)
    lines[#lines + 1] = "messages format: " .. tostring(ok) .. " " .. tostring(err)
    Report("INFO", "names", lines)
    ns.sv.myStyles = nil
end)

-- 12. invalid point names in a received text
T("bad point names", function()
    Fresh("top")
    local VALID = { TOPLEFT = 1, TOP = 1, TOPRIGHT = 1, LEFT = 1, CENTER = 1, RIGHT = 1, BOTTOMLEFT = 1, BOTTOM = 1, BOTTOMRIGHT = 1 }
    local raw = DecodeRaw(ns:ExportLayout())
    local root = ns:GetRoot("gold")
    raw.blocks[root].point = { "NOWHERE", "MIDDLE", 10, 10 }
    local text = H.Encode(raw)
    local clean = ns:DecodeProfile(text)
    local kept = clean and clean.blocks[root] and clean.blocks[root].point
    -- what reaches SetPoint
    local bad = {}
    local proto = getmetatable(ns.frames.gold) and getmetatable(ns.frames.gold).__index
    local f = ns.frames[root]
    local realSet = f.SetPoint
    local function Strict(self, p, rel, rp, ...)
        if type(p) == "string" and not VALID[p:upper()] then bad[#bad + 1] = "SetPoint(" .. p .. ")" end
        if type(rel) == "string" and not VALID[rel:upper()] and rel ~= "UIParent" then bad[#bad + 1] = "SetPoint(.., " .. rel .. ")" end
        if type(rp) == "string" and not VALID[rp:upper()] then bad[#bad + 1] = "SetPoint(.., .., " .. rp .. ")" end
        return realSet(self, p, rel, rp, ...)
    end
    for _, fr in pairs(ns.frames) do fr.SetPoint = Strict end
    local ok, err = pcall(function()
        assert(ns:ImportLayout(text))
        ns:UpdateLayout() Flush() ns:UpdateLayout() Flush()
    end)
    for _, fr in pairs(ns.frames) do fr.SetPoint = nil end
    local _ = proto
    local lines = { "point kept by the import: " .. Ser(kept), "pcall: " .. tostring(ok) .. " " .. tostring(err) }
    for i = 1, math.min(#bad, 4) do lines[#lines + 1] = bad[i] end
    lines[#lines + 1] = #bad .. " SetPoint call(s) with an invalid point name"
    Report(#bad == 0 and "ok" or "BUG", "a received layout with an unknown point name reaches SetPoint", lines)
    ns:ResetProfile("top")
end)

-- 13. Apply then Undo gives back exactly the profile
T("undo identity", function()
    for _, kind in ipairs({ "style", "layout" }) do
        Fresh("rampart")
        ns:ApplyTheme("hdGold") Flush()
        assert(ns:SaveMyLook(kind, "U"))
        Fresh("top")
        ns:ApplyTheme("flat") Flush()
        local before = ns.DeepCopy(ns.db)
        assert(ns:ApplyMyLook(kind, "U"))
        ns:UpdateLayout() Flush() ns:UpdateLayout()
        assert(ns:UndoMyLook(kind))
        ns:UpdateLayout() Flush() ns:UpdateLayout()
        local d = Diff(before, ns.db, "db")
        Report(#d == 0 and "ok" or "DIFF", "apply then undo (" .. kind .. ") gives the profile back", d)
        ns.sv.myStyles, ns.sv.myLayouts = nil, nil
    end
end)

-- 14. Ctrl+Z after applying a layout, then Undo
T("ctrlz", function()
    Fresh("top")
    ns.db.blocks.fps.point = { "CENTER", "CENTER", 40, 50 }
    ns.db.blocks.fps.dock = nil
    assert(ns:SaveMyLook("layout", "Z"))
    ns:ResetProfile("left") Flush()
    local before = ns.DeepCopy(ns.db.blocks)
    assert(ns:ApplyMyLook("layout", "Z"))
    ns:Undo() -- Ctrl+Z
    local d1 = Diff(before, ns.db.blocks, "blocks")
    local can = ns:CanUndoMyLook("layout")
    if can then ns:UndoMyLook("layout") end
    local d2 = Diff(before, ns.db.blocks, "blocks")
    local lines = { "Ctrl+Z diffs: " .. #d1, "then Undo possible: " .. tostring(can) .. ", diffs: " .. #d2 }
    for i = 1, math.min(4, #d1) do lines[#lines + 1] = d1[i] end
    Report("INFO", "Ctrl+Z after applying a layout", lines)
    ns.sv.myLayouts = nil
end)

-- 15. demo and tour
T("demo", function()
    Fresh("top")
    ns.db.blocks.gold.fontSize = 17
    assert(ns:SaveMyLook("style", "Demo"))
    ns.db.blocks.gold.fontSize = 9
    local before = ns.DeepCopy(ns.db)
    ns:StartDemo()
    local ok = ns:ApplyMyLook("style", "Demo")
    local can = ns:CanUndoMyLook("style")
    ns:StopDemo()
    local d = Diff(before, ns.db, "db")
    Report(#d == 0 and "ok" or "DIFF", "apply during the demo, then stop it (applied " .. tostring(ok) .. ", undo offered " .. tostring(can) .. ")", d)
    -- apply, start the demo, undo offered?
    assert(ns:ApplyMyLook("style", "Demo"))
    ns:StartDemo()
    local canDuring = ns:CanUndoMyLook("style")
    ns:StopDemo()
    Report(canDuring and "BUG" or "ok", "no undo onto the demo profile", { "undo offered during demo: " .. tostring(canDuring) })
    -- save during the demo
    ns:StartDemo()
    local okSave = ns:SaveMyLook("layout", "FromDemo")
    ns:StopDemo()
    Report("INFO", "saving a layout during the demo: " .. tostring(okSave), nil)
    ns.sv.myStyles, ns.sv.myLayouts = nil, nil
end)

-- 16. per-character mode, dungeon profile
T("modes", function()
    Fresh("top")
    ns.db.blocks.gold.fontSize = 17
    assert(ns:SaveMyLook("style", "M"))
    ns:SetUseGlobal(false)
    assert(ns:CreateProfile("Char"))
    ns.db.blocks.gold.fontSize = 9
    assert(ns:ApplyMyLook("style", "M") and ns.db.blocks.gold.fontSize == 17)
    assert(ns:UndoMyLook("style") and ns.db.blocks.gold.fontSize == 9)
    -- delete the active profile with a pending undo
    assert(ns:ApplyMyLook("style", "M"))
    ns:DeleteProfile("Char")
    Report(ns:CanUndoMyLook("style") and "BUG" or "ok", "delete the active profile with a pending undo", { "profile now " .. ns.profileName })
    ns:SetUseGlobal(true)
    ns.sv.myStyles = nil
end)

-- 17. theme field of a style
T("theme", function()
    Fresh("top")
    ns:ApplyAutoTheme() Flush()
    local autoKey = ns:GetTheme()
    assert(ns:SaveMyLook("style", "Auto"))
    ns:ApplyTheme("parchment") Flush()
    assert(ns:ApplyMyLook("style", "Auto")) Flush()
    Report(ns.db.theme == "parchment" and "BUG" or "ok", "a style saved on Automatic applied over a fixed style", {
        "auto style " .. tostring(autoKey) .. "; db.theme after apply = " .. tostring(ns.db.theme) .. ", list shows " .. tostring(ns:GetStyleChoice()),
        "gold bg/font after apply: " .. tostring(ns.db.blocks.gold.bg) .. " / " .. tostring(ns.db.blocks.gold.font) })
    ns.sv.myStyles = nil
end)

-- 18. HD style bars through My styles
T("hd bars", function()
    Fresh("top")
    ns:ApplyTheme("hdGold") Flush()
    local on = 0
    for _, c in pairs(ns.db.blocks) do if c.progressBar then on = on + 1 end end
    assert(ns:SaveMyLook("style", "HD"))
    ns:ApplyTheme("flat") Flush()
    assert(ns:ApplyMyLook("style", "HD"))
    local now = 0
    for _, c in pairs(ns.db.blocks) do if c.progressBar then now = now + 1 end end
    Report(now == on and "ok" or "BUG", "My style made from Gold (HD) keeps its thin progress bars", { "bars on when saved: " .. on .. ", after apply over Flat: " .. now .. ", progressLook gold=" .. tostring(ns.db.blocks.xp and ns.db.blocks.xp.progressLook) })
    ns.sv.myStyles = nil
end)

-- 19. many entries
T("many", function()
    Fresh("top")
    local text = ns:ExportStyle()
    local t0 = os.clock()
    for i = 1, 1000 do assert(ns:SaveMyLook("style", "S" .. i, text)) end
    local t1 = os.clock()
    for i = 1, 1000 do ns:FindMyLook("style", "S" .. i) end
    local t2 = os.clock()
    Report("INFO", ("1000 entries: save %.2fs, 1000 finds %.2fs, %d bytes each"):format(t1 - t0, t2 - t1, #text), nil)
    ns.sv.myStyles = nil
end)

-- 20. a locked block's look and My styles
T("style lock", function()
    Fresh("top")
    ns.db.blocks.gold.fontSize = 12
    assert(ns:SaveMyLook("style", "Lock"))
    ns.db.blocks.gold.fontSize = 20
    ns.db.blocks.gold.styleLocked = true
    assert(ns:ApplyMyLook("style", "Lock"))
    local a = ns.db.blocks.gold.fontSize
    ns:UndoMyLook("style")
    -- the theme list for comparison
    ns:ApplyTheme("parchment")
    local b = ns.db.blocks.gold.bg
    Report(a == 20 and "ok" or "BUG", "My style respects 'Lock this block's style'", {
        "locked gold fontSize 20 -> after ApplyMyLook " .. tostring(a) .. "; after picking Parchment in the list, gold bg = " .. tostring(b) .. " (lock respected there)" })
    -- profile text keeps the lock and the custom name
    Fresh("top")
    ns.db.blocks.gold.styleLocked = true
    ns.db.blocks.gold.customName = "Purse"
    local sp = ns:AddSpacer()
    ns.db.blocks[sp].spacerClassColor = true
    ns.db.blocks[sp].dock = { to = "gold", side = "RIGHT" }
    local orig = ns.DeepCopy(ns.db.blocks)
    assert(ns:ImportProfile(ns:ExportProfile(), "Copy"))
    -- (slotW: a width measured on this screen, measured again on the other side; not shared)
    for _, t in ipairs({ orig.gold, orig[sp], ns.db.blocks.gold, ns.db.blocks[sp] }) do t.slotW = nil end
    local d = Diff({ gold = orig.gold, [sp] = orig[sp] }, { gold = ns.db.blocks.gold, [sp] = ns.db.blocks[sp] }, "blocks")
    Report(#d == 0 and "ok" or "BUG", "profile text keeps styleLocked / customName / spacer settings", d)
    ns:SetProfile(ns.DEFAULT_PROFILE) ns:DeleteProfile("Copy")
    ns.sv.myStyles = nil
end)

-- 21. style saved on Automatic, applied over a fixed style: what comes next
T("theme follow", function()
    Fresh("top")
    ns:ApplyAutoTheme() Flush()
    assert(ns:SaveMyLook("style", "Auto"))
    ns:ApplyTheme("parchment") Flush()
    assert(ns:ApplyMyLook("style", "Auto")) Flush()
    local sp = ns:AddSpacer()
    local src = ns:GetLauncherSources()[1]
    local lk = ns:AddLauncher(src)
    Report("INFO", "blocks added after applying an Automatic style over Parchment", {
        "gold bg/border " .. tostring(ns.db.blocks.gold.bg) .. "/" .. tostring(ns.db.blocks.gold.border),
        "new spacer bg/border " .. tostring(ns.db.blocks[sp].bg) .. "/" .. tostring(ns.db.blocks[sp].border),
        "new launcher bg/border " .. tostring(ns.db.blocks[lk].bg) .. "/" .. tostring(ns.db.blocks[lk].border) })
    ns.sv.myStyles = nil
end)

-- 22. hiding the head of an anchored group
T("pin head hidden", function()
    MOCK_GEOMETRY = true
    Fresh("top")
    ns:UpdateLayout() Flush() ns:UpdateLayout()
    local root = ns:GetRoot("gold")
    ns:SetGroupPin(root, "center", "top")
    local pinBefore = Ser(ns.db.blocks[root].pinAt)
    ns:SetBlocksOnScreen({ root }, false)
    ns:UpdateLayout() Flush() ns:UpdateLayout()
    local heir = ns:GetRoot("bags")
    local lines = { "head " .. root .. " pin " .. pinBefore, "after hiding it: new head " .. heir .. " pinH=" .. tostring(ns.db.blocks[heir].pinH) ..
        ", hidden block keeps pinH=" .. tostring(ns.db.blocks[root].pinH) .. " pinAt=" .. Ser(ns.db.blocks[root].pinAt) }
    ns:SetBlocksOnScreen({ root }, true)
    ns:UpdateLayout() Flush() ns:UpdateLayout() ns:PinGroups() ns:UpdateLayout()
    local l, b, r, t = ns:GetRectUI(ns.frames[root])
    lines[#lines + 1] = "shown again: root of it " .. ns:GetRoot(root) .. " point " .. Ser(ns.db.blocks[root].point) .. " rect " .. Ser({ l, b, r, t })
    Report(ns.db.blocks[heir].pinH and "ok" or "BUG", "hiding the head of an anchored group keeps the group's anchor", lines)
    MOCK_GEOMETRY = false
end)

-- 23. style trial, then a layout applied and undone
T("trial", function()
    Fresh("top")
    assert(ns:SaveMyLook("layout", "TL"))
    ns:ApplyTheme("flat") Flush()
    ns:StartStyleTrial()
    ns:ApplyTheme("parchment")
    assert(ns:ApplyMyLook("layout", "TL"))
    ns:UndoMyLook("layout")
    local look = ns.db.blocks.gold.bg
    local trial = ns.db.styleTrial ~= nil
    ns:EndStyleTrial(true) -- the player clicks Keep in the popup still shown
    Report((ns.db.theme == "parchment") and "ok" or "BUG", "Undo of My layout during 'Try in game', then Keep", {
        "after Undo: trial still running " .. tostring(trial) .. ", gold bg " .. tostring(look) .. "; after Keep: theme " .. tostring(ns.db.theme) })
    ns.sv.myLayouts = nil
end)

-- 24. a spacer key used for something else on the other side
T("spacer", function()
    Fresh("top")
    local sp = ns:AddSpacer()
    ns.db.blocks[sp].spacerMode = "text"
    ns.db.blocks[sp].spacerText = "Raid"
    ns.db.blocks[sp].dock = { to = "gold", side = "RIGHT" }
    local text = ns:ExportLayout()
    local raw = DecodeRaw(text)
    local fields = {}
    for k in pairs(raw.blocks[sp]) do fields[#fields + 1] = k end
    table.sort(fields)
    ns:ResetProfile("left") Flush()
    local sp2 = ns:AddSpacer()
    ns.db.blocks[sp2].spacerMode = "line"
    assert(ns:ImportLayout(text))
    Report("INFO", "spacer " .. sp .. " in a layout applied over a different " .. sp2, {
        "fields in text: " .. table.concat(fields, ","),
        "after apply: mode " .. tostring(ns.db.blocks[sp].spacerMode) .. " text " .. tostring(ns.db.blocks[sp].spacerText) })
end)

T("zz verify", function()
    MOCK_GEOMETRY = true
    Fresh("top")
    ns:UpdateLayout() Flush() ns:UpdateLayout()
    local root = ns:GetRoot("gold")
    ns:SetGroupPin(root, "center", "top")
    ns:SetBlocksOnScreen({ root }, false)
    ns:UpdateLayout() Flush() ns:UpdateLayout() ns:PinGroups()
    local heir = ns:GetRoot("bags")
    ns:SetBlocksOnScreen({ root }, true)
    ns:UpdateLayout() Flush() ns:UpdateLayout() ns:PinGroups() ns:UpdateLayout()
    local gl, gb, gr, gt = ns:GetRectUI(ns.frames[root])
    local l, b, r, t = ns:GroupRectUI(heir)
    Report("INFO", "re-shown former head vs the bar", { "gold " .. Ser({ gl, gb, gr, gt }) .. " (root " .. ns:GetRoot(root) .. ")", "bar of " .. heir .. " " .. Ser({ l, b, r, t }),
        "overlap: " .. tostring(gl < r and l < gr and gb < t and b < gt) })
    -- broker gap with geometry, through My layouts (character A has the addon, B not)
    Fresh("top")
    local bsrc = ns:GetBrokerSources()[1]
    local bkey = ns:AddBroker(bsrc)
    local after
    for k, c in pairs(ns.db.blocks) do if c.dock and c.dock.to == "gold" and c.dock.side == "RIGHT" then after = k end end
    ns.db.blocks[bkey].dock = { to = "gold", side = "RIGHT" }
    ns.db.blocks[after].dock = { to = bkey, side = "RIGHT" }
    ns:UpdateLayout() Flush() ns:UpdateLayout()
    assert(ns:SaveMyLook("layout", "WithBroker"))
    local lib = LibStub("LibDataBroker-1.1")
    local real = lib.GetDataObjectByName
    lib.GetDataObjectByName = function(self, name) if name == bsrc.name then return nil end return real(self, name) end
    ns:RemoveBroker(bkey)
    ns:ResetProfile("top") Flush()
    assert(ns:ApplyMyLook("layout", "WithBroker"))
    ns:UpdateLayout() Flush() ns:UpdateLayout() Flush()
    local a1 = { ns:GetRectUI(ns.frames.gold) }
    local a2 = { ns:GetRectUI(ns.frames[after]) }
    Report("INFO", "My layout with a DataBroker block applied where its addon is off", {
        "gold " .. Ser(a1) .. " root " .. ns:GetRoot("gold"), after .. " " .. Ser(a2) .. " root " .. ns:GetRoot(after) .. " point " .. Ser(ns.db.blocks[after].point) })
    lib.GetDataObjectByName = real
    ns.sv.myLayouts = nil
    MOCK_GEOMETRY = false
end)
-- (second review) a try ended since is not brought back by Undo
T("undo after a try was kept", function()
    Fresh("top")
    ns:ApplyTheme("flat") Flush()
    assert(ns:SaveMyLook("style", "S"))
    ns:ApplyTheme("parchment") Flush()
    ns:StartStyleTrial()
    ns:ApplyTheme("hdGold") Flush()
    assert(ns:ApplyMyLook("style", "S"))
    ns:EndStyleTrial(true)
    assert(ns:UndoMyLook("style"))
    local trialAfterUndo = ns.db.styleTrial ~= nil
    local theme = ns.db.theme
    ns:LoadProfile()
    Report((not trialAfterUndo and ns.db.theme == theme) and "ok" or "BUG", "undo after a try was kept", {
        "trial after undo " .. tostring(trialAfterUndo) .. ", theme " .. tostring(theme) .. " -> after reload " .. tostring(ns.db.theme) })
    ns:DeleteMyLook("style", "S")
end)

-- (second review) a layout saved at another scale of all blocks
T("global scale", function()
    Fresh("top")
    local root = ns:GetRoot("gold")
    assert(ns:SaveMyLook("layout", "G"))
    ns:SetGlobalScale(1.5) Flush()
    local scaled = ns.DeepCopy(ns.db.blocks[root].point) -- the same place, in the units of 150%
    ns.db.blocks[root].point[3] = ns.db.blocks[root].point[3] + 40 -- moved
    assert(ns:ApplyMyLook("layout", "G"))
    local p = ns.db.blocks[root].point
    Report((math.abs(p[3] - scaled[3]) <= 1 and math.abs(p[4] - scaled[4]) <= 1) and "ok" or "BUG",
        "a layout saved at 100% and applied at 150% keeps its place", { "point " .. Ser(p) .. ", expected " .. Ser(scaled) })
    ns:SetGlobalScale(1) Flush()
    ns:DeleteMyLook("layout", "G")
end)

-- (second review) a bar the player turned off stays off with My style
T("bar turned off", function()
    Fresh("top")
    ns:ApplyTheme("hdGold") Flush()
    ns.db.blocks.fps.progressBar, ns.db.blocks.fps.progressByStyle = false, false
    assert(ns:SaveMyLook("style", "B"))
    ns:ApplyTheme("flat") Flush()
    ns:ApplyTheme("hdGold") Flush()
    local onBefore = ns.db.blocks.fps.progressBar
    assert(ns:ApplyMyLook("style", "B"))
    Report((onBefore and not ns.db.blocks.fps.progressBar) and "ok" or "BUG", "a bar turned off under an HD style stays off", {
        "bar before " .. tostring(onBefore) .. ", after " .. tostring(ns.db.blocks.fps.progressBar) })
    ns:DeleteMyLook("style", "B")
end)

-- (second review) damaged lists with other number keys
T("pack other keys", function()
    local t = ns:ExportStyle()
    for _, keys in ipairs({ { 0.5, 2 }, { 0, 2 }, { -1, 2 }, { 1, 3 } }) do
        ns.sv.myStyles = { [keys[1]] = { name = "A", text = t }, [keys[2]] = { name = "B", text = t } }
        local n = #ns:GetMyLooks("style")
        Report(n == 2 and "ok" or "BUG", "a list with keys " .. keys[1] .. " and " .. keys[2] .. " shows both entries", { "shown " .. n })
    end
    ns.sv.myStyles = nil
end)

-- (second review) a layout text from before 2.3 leaves the group's scale alone
T("old text keeps scale", function()
    Fresh("top")
    local raw = DecodeRaw(ns:ExportLayout())
    raw.layoutFields, raw.globalScale = nil, nil
    for _, b in pairs(raw.blocks) do b.scale = nil end
    local old = H.Encode(raw)
    ns:SetGroupScale("gold", 1.25)
    assert(ns:ImportLayout(old))
    Report(ns.db.blocks[ns:GetRoot("gold")].scale == 1.25 and "ok" or "BUG", "a layout text from before 2.3 keeps the group's scale",
        { "scale " .. tostring(ns.db.blocks[ns:GetRoot("gold")].scale) })
end)

-- (second review) a style text never warns about launchers
T("style missing launchers", function()
    Fresh("top")
    local src = ns:GetLauncherSources()[1]
    if src then ns:AddLauncher(src) end
    local raw = DecodeRaw(ns:ExportStyle())
    for key, b in pairs(raw.blocks) do
        if ns.IsLauncherKey(key) then b.launcher = nil end
    end
    local lines = ns:FindMissing(H.Encode(raw))
    Report(#lines == 0 and "ok" or "BUG", "a style text lists no missing launcher", lines)
end)
end
