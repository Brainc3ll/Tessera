-- Snapshot of the hover lists (Friends, Group, Guild), for refactors: loads the addon in the mock
-- (tools/mock_run.lua), opens each list with made-up players and several block settings, then
-- prints everything a player could see or do: every text, size, anchor and shown state of the
-- window and its rows, the search, the mouse wheel, the scroll bar, left / right / Shift clicks
-- (whisper, invite, menu entries), row tooltips, events, closing. Run it before and after a change
-- and compare the two outputs: they must be identical.
-- Run from the addon folder:   lua5.1 tools/lists_snapshot.lua . [enUS|frFR] > before.txt
local dir = arg[1] or "."
local lang = arg[2] or "enUS"
arg = { [0] = "tools/mock_run.lua", dir, lang }
local realPrint = print
print = function() end
os.getenv = (function(get) return function(k) if k == "TESSERA_EXPORT_NS" then return "1" end return get(k) end end)(os.getenv)
dofile(dir .. "/tools/mock_run.lua")
print = realPrint
local ns = assert(TESSERA_NS, "the mock did not export the addon")

local out = {}
local function P(...) out[#out + 1] = table.concat({ ... }, " ") end

-- Every setter (SetTextColor, SetScale, SetTexCoord...) records its last call on the widget; getters are left out
-- (scripts and events are listed as sets below, so the order the code sets them in does not matter)
local SKIP = { SetScript = true, HookScript = true, RegisterEvent = true, UnregisterEvent = true }
local FrameMT = getmetatable(UIParent)
local oldIndex = FrameMT.__index
FrameMT.__index = function(t, k)
    local v = oldIndex(t, k)
    if v ~= nil and type(k) == "string" and k:match("^[A-Z]") and not (k:match("^Get") or k:match("^Is") or k:match("^Has") or SKIP[k]) then
        local known = v
        return function(self, ...)
            if type(self) == "table" and rawget(self, "__kind") then
                local calls = rawget(self, "__calls") or {}
                rawset(self, "__calls", calls)
                calls[k] = { n = select("#", ...), ... }
            end
            return known(self, ...)
        end
    end
    return v
end

local names = {}
local function Fmt(v)
    local t = type(v)
    if t == "number" then
        if v == math.floor(v) then return tostring(v) end
        return ("%.4f"):format(v)
    elseif t == "string" then return ("%q"):format(v)
    elseif t == "table" then
        if names[v] then return names[v] end
        if v == UIParent then return "UIParent" end
        if rawget(v, "__kind") then return "<" .. v.__kind .. (rawget(v, "__name") and (" " .. v.__name) or "") .. ">" end
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = tostring(k) end
        table.sort(keys)
        local parts = {}
        for _, k in ipairs(keys) do
            local val = v[k]; if val == nil then val = v[tonumber(k)] end
            parts[#parts + 1] = k .. "=" .. (type(val) == "table" and "{...}" or Fmt(val))
        end
        return "{" .. table.concat(parts, ",") .. "}"
    elseif t == "function" then return "fn"
    end
    return tostring(v)
end
local function Args(a)
    local parts = {}
    for i = 1, a.n or #a do parts[#parts + 1] = Fmt(a[i]) end
    return table.concat(parts, ", ")
end

local function IsObj(v) return type(v) == "table" and rawget(v, "__kind") ~= nil end

-- names every widget reachable from the list (list.title, list.rows[3].name...)
local function Name(root, path)
    names = { [root] = path }
    local queue = { root }
    while #queue > 0 do
        local cur = table.remove(queue, 1)
        local keys = {}
        for k, v in pairs(cur) do
            if type(k) ~= "string" or not k:match("^__") then
                if IsObj(v) or (k == "rows" and type(v) == "table") then keys[#keys + 1] = k end
            end
        end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        for _, k in ipairs(keys) do
            local v = cur[k]
            if k == "rows" then
                for i, row in ipairs(v) do
                    if not names[row] then names[row] = names[cur] .. ".rows[" .. i .. "]"; queue[#queue + 1] = row end
                end
            elseif not names[v] then
                names[v] = names[cur] .. (type(k) == "number" and ("[" .. k .. "]") or ("." .. k))
                queue[#queue + 1] = v
            end
        end
    end
end

local function DumpObj(o)
    local lines = {}
    local function add(s) lines[#lines + 1] = "  " .. s end
    add(("shown=%s size=%s,%s"):format(tostring(o.__shown), Fmt(o.__w), Fmt(o.__h)))
    if o.__text ~= nil then add("text=" .. Fmt(o.__text)) end
    if o.__texture ~= nil then add("texture=" .. Fmt(o.__texture)) end
    if o.__font ~= nil then add("font=" .. Fmt(o.__font) .. "," .. Fmt(o.__size)) end
    for i, p in ipairs(o.__points or {}) do add(("point%d=%s %s %s %s %s"):format(i, p[1], Fmt(p[2]), p[3], Fmt(p[4]), Fmt(p[5]))) end
    local ck = {}
    for k in pairs(o.__calls or {}) do ck[#ck + 1] = k end
    table.sort(ck)
    for _, k in ipairs(ck) do add(k .. "(" .. Args(o.__calls[k]) .. ")") end
    local sk = {}
    for k in pairs(o.__scripts or {}) do sk[#sk + 1] = k end
    table.sort(sk)
    if #sk > 0 then add("scripts=" .. table.concat(sk, ",")) end
    local ek = {}
    for k, on in pairs(o.__events or {}) do if on then ek[#ek + 1] = k end end
    table.sort(ek)
    if #ek > 0 then add("events=" .. table.concat(ek, ",")) end
    -- plain fields the code keeps on the widget (row.friend, list.sizes, list.syncing...)
    local fk = {}
    for k, v in pairs(o) do
        if type(k) == "string" and not k:match("^__") and not IsObj(v) and k ~= "rows" then fk[#fk + 1] = k end
    end
    table.sort(fk)
    for _, k in ipairs(fk) do
        local v = o[k]
        if type(v) == "table" and type(v.name) == "string" then add(k .. "=<entry " .. v.name .. ">")
        else add(k .. "=" .. Fmt(v)) end
    end
    return lines
end

local function Dump(list, label)
    P("== " .. label)
    Name(list, "list")
    local all = {}
    for o, n in pairs(names) do all[#all + 1] = { o, n } end
    table.sort(all, function(a, b) return a[2] < b[2] end)
    for _, e in ipairs(all) do
        P(e[2])
        for _, l in ipairs(DumpObj(e[1])) do P(l) end
    end
end

-- Spies: whisper, invite, menu, tooltip
local log = {}
local function Log(...) log[#log + 1] = table.concat({ ... }, " ") end
ChatFrameUtil = {
    SendTell = function(n) Log("SendTell", Fmt(n)) end,
    SendBNetTell = function(n) Log("SendBNetTell", Fmt(n)) end,
}
C_PartyInfo = { InviteUnit = function(n) Log("InviteUnit", Fmt(n)) end }
local function Node(depth)
    local node = {}
    function node:CreateTitle(t) Log(depth .. "menu title", Fmt(t)) return Node(depth .. "  ") end
    function node:CreateButton(t, fn) Log(depth .. "menu button", Fmt(t)); local b = rawget(node, "__buttons") or {}; rawset(node, "__buttons", b); b[#b + 1] = fn return Node(depth .. "  ") end
    function node:CreateDivider() Log(depth .. "menu divider") end
    return setmetatable(node, { __index = function(_, k) return function(_, ...) Log(depth .. "menu " .. k, Args({ n = select("#", ...), ... })) return Node(depth .. "  ") end end })
end
local lastMenu
MenuUtil = { CreateContextMenu = function(owner, gen) lastMenu = Node("") Log("menu on", Fmt(owner)); gen(owner, lastMenu) end }
local realAddEntries = ns.AddPlayerMenuEntries
ns.AddPlayerMenuEntries = function(root, name, shown, isMe)
    Log("AddPlayerMenuEntries", Fmt(name), Fmt(shown), Fmt(isMe))
    return realAddEntries(root, name, shown, isMe)
end
local tipMethods = { "SetOwner", "ClearAllPoints", "SetPoint", "AddLine", "AddDoubleLine", "Show", "Hide" }
for _, m in ipairs(tipMethods) do
    GameTooltip[m] = function(_, ...) Log("tip." .. m, Args({ n = select("#", ...), ... })) end
end
local shift = false
IsShiftKeyDown = function() return shift end
UnitName = function(unit) if unit == "player" then return "Me" end return unit end
Ambiguate = function(name, context)
    if context == "none" or context == "guild" then return (name:gsub("%-.*$", "")) end
    return name
end

local function Flush(label)
    P("-- " .. label)
    for _, l in ipairs(log) do P("   " .. l) end
    log = {}
end
local function RunTimers()
    local t = _G.__timers
    _G.__timers = {}
    for _, fn in ipairs(t) do fn() end
end

-- Made-up players, with every case the rows show
local function Friends()
    local f = {
        { kind = "wow", name = "Tilda", inviteName = "Tilda", class = "MAGE", level = 60, zone = "Orgrimmar", note = "alt", afk = true },
        { kind = "bnet", name = "Kaz", label = "Kaz (Bob)", level = 0, zone = "", right = "In the app", dnd = true, note = "" },
        { kind = "wow", name = "Me", inviteName = "Me", class = "PRIEST", level = 42, zone = "Ironforge" },
        { kind = "bnet", name = "Rok", label = "Rok (Ann)", inviteName = "Rok-Other", class = "WARRIOR", level = 55, zone = "Desolace", note = "raid lead" },
    }
    for i = 1, 22 do
        f[#f + 1] = { kind = "wow", name = ("Pal%02d"):format(i), inviteName = ("Pal%02d"):format(i), class = (i % 2 == 0) and "ROGUE" or "DRUID",
            level = 10 + i, zone = (i % 3 == 0) and "Barrens" or "Duskwood", note = (i % 4 == 0) and "note " .. i or nil }
    end
    return f
end
local friendsData = Friends()
local friendsEmpty = false
ns.FriendsOnline = function(cfg)
    Log("FriendsOnline", Fmt(cfg and cfg.marker))
    if friendsEmpty then return {}, 0, 7, nil end
    return friendsData, #friendsData, 31, (cfg and cfg.friendsStatus) and "|cffff0000Busy|r" or nil
end
local groupData = {
    { name = "Me", label = "Me", class = "PRIEST", level = 42, zone = "Ironforge", isMe = true },
    { name = "Pal-Realm", label = "Pal", class = "MAGE", level = 60, zone = "Group 1", afk = true },
    { name = "Bo", label = "Bo", class = "HUNTER", level = 0, zone = "", dnd = true },
}
for i = 1, 17 do groupData[#groupData + 1] = { name = "Raider" .. i, label = "Raider" .. i, class = "WARLOCK", level = 60, zone = "Group " .. (1 + i % 4) } end
ns.GroupMembers = function(cfg) Log("GroupMembers", Fmt(cfg and cfg.marker)) return groupData end
local guildData = {
    { name = "Me-Realm", class = "PRIEST", level = 42, zone = "Ironforge", rank = "Officer", note = "me" },
    { name = "Ada-Realm", class = "MAGE", level = 60, zone = "Orgrimmar", rank = "Guild Master", note = "boss", status = 1 },
    { name = "Bea-Other", class = "SHAMAN", level = 33, zone = "", rank = "", note = nil, status = 2 },
}
for i = 1, 27 do guildData[#guildData + 1] = { name = ("Member%02d-Realm"):format(i), class = "PALADIN", level = 20 + i, zone = "Stranglethorn", rank = "Member", note = (i % 5 == 0) and "crafter" or "" } end
ns.GuildMembers = function(cfg) Log("GuildMembers", Fmt(cfg and cfg.marker)) return guildData end
local inGuild = true
IsInGuild = function() return inGuild end
GetGuildInfo = function() return "Order of Tests" end
GetNumGuildMembers = function() return 88, 30 end
ns.GuildMOTD = function() return "Raid tonight at nine, bring flasks and repair your gear before the pull please" end
local emblem = "Interface\\Emblem"
ns.GuildEmblem = function() return emblem end
C_FriendList = { ShowFriends = function() Log("C_FriendList.ShowFriends") end }
C_GuildInfo = { GuildRoster = function() Log("C_GuildInfo.GuildRoster") end }

local LISTS = {
    { key = "friends", show = "ShowFriendsList", hide = "HideFriendsList", frame = "TesseraFriendsList",
      cfgs = {
          { marker = "default" },
          { marker = "notes+status", friendsNotes = true, friendsStatus = true, friendsListLook = "window" },
          { marker = "small", friendsListIcons = false, friendsListRows = 5, friendsListScale = 120 },
          { marker = "huge", friendsListRows = 200, friendsListScale = 300 },
      } },
    { key = "group", show = "ShowGroupList", hide = "HideGroupList", frame = "TesseraGroupList",
      cfgs = {
          { marker = "default" },
          { marker = "window", groupListLook = "window", groupListRows = 6 },
          { marker = "small", groupListIcons = false, groupListRows = 3, groupListScale = 50 },
      } },
    { key = "guild", show = "ShowGuildList", hide = "HideGuildList", frame = "TesseraGuildList",
      cfgs = {
          { marker = "default" },
          { marker = "bare", guildTipRank = false, guildTipNote = false, guildTipMotd = false, guildTipCount = false, guildListIcons = false },
          { marker = "window", guildListLook = "window", guildListRows = 8, guildListScale = 90 },
      } },
}

local block = CreateFrame("Frame", nil, UIParent)
block.key = "x"
local other = CreateFrame("Frame", nil, UIParent)

local function Rows(list)
    local n = 0
    for _, row in ipairs(list.rows) do if row:IsShown() then n = n + 1 end end
    return n
end

for _, spec in ipairs(LISTS) do
    ns.previewMode = nil
    P("######## " .. spec.key)
    for _, cfg in ipairs(spec.cfgs) do
        block.key = spec.key
        ns[spec.show](ns, block, cfg)
        local list = assert(_G[spec.frame], "no frame " .. spec.frame)
        Flush("show " .. cfg.marker)
        Dump(list, spec.key .. " " .. cfg.marker)
        -- the search, then the wheel and the scroll bar
        list.box:SetText("a")
        list.box:GetScript("OnTextChanged")(list.box)
        Dump(list, spec.key .. " " .. cfg.marker .. " search a")
        list.box:SetText("zzz")
        list.box:GetScript("OnTextChanged")(list.box)
        Dump(list, spec.key .. " " .. cfg.marker .. " search zzz")
        list.box:GetScript("OnEditFocusGained")(list.box)
        list.box:GetScript("OnEditFocusLost")(list.box)
        list.box:GetScript("OnEscapePressed")(list.box)
        list.box:GetScript("OnTextChanged")(list.box)
        list.box:GetScript("OnEnterPressed")(list.box)
        P("after escape: rows", Rows(list), "text", Fmt(list.box:GetText()))
        list:GetScript("OnMouseWheel")(list, -1)
        P("wheel down: first", Fmt(list.rows[1].name:GetText()), "bar", Args(list.bar.__calls.SetValue or {}))
        list.rows[2]:GetScript("OnMouseWheel")(list.rows[2], -2)
        P("row wheel down: first", Fmt(list.rows[1].name:GetText()), "bar", Args(list.bar.__calls.SetValue or {}))
        list.bar:GetScript("OnValueChanged")(list.bar, 4.6)
        P("bar 4.6: first", Fmt(list.rows[1].name:GetText()))
        list.bar:GetScript("OnValueChanged")(list.bar, 999)
        P("bar 999: first", Fmt(list.rows[1].name:GetText()))
        list:GetScript("OnMouseWheel")(list, 50)
        P("wheel up: first", Fmt(list.rows[1].name:GetText()))
        Flush("scroll")
        -- tooltips, then clicks on the first rows
        for i = 1, 4 do
            local row = list.rows[i]
            if row and row:IsShown() then
                row:GetScript("OnEnter")(row)
                row:GetScript("OnLeave")(row)
                Flush("tooltip row " .. i)
                for _, how in ipairs({ { "LeftButton", false }, { "RightButton", false }, { "LeftButton", true } }) do
                    if not list:IsShown() then ns[spec.show](ns, block, cfg) end
                    Flush("(reopen)")
                    shift = how[2]
                    row:GetScript("OnClick")(row, how[1])
                    shift = false
                    if lastMenu and rawget(lastMenu, "__buttons") then
                        for b, fn in ipairs(rawget(lastMenu, "__buttons")) do
                            if not list:IsShown() then ns[spec.show](ns, block, cfg) end
                            fn()
                            Log("  after button " .. b .. ": shown", tostring(list:IsShown()), "strata", Args(list.__calls.SetFrameStrata or {}))
                        end
                    end
                    lastMenu = nil
                    Flush(("click row %d %s%s: shown %s strata %s"):format(i, how[1], how[2] and "+shift" or "", tostring(list:IsShown()),
                        Args(list.__calls.SetFrameStrata or {})))
                end
            end
        end
        if not list:IsShown() then ns[spec.show](ns, block, cfg) end
        Flush("(reopen)")
        -- events: one reload half a second later, only while shown
        list:GetScript("OnEvent")(list, "SOME_EVENT")
        list:GetScript("OnEvent")(list, "SOME_EVENT")
        P("timers queued", #_G.__timers)
        RunTimers()
        Flush("event while shown")
        -- hovering again: nothing reloads
        ns[spec.show](ns, block, cfg)
        Flush("show again")
        -- the mouse leaves: closes after a moment
        list:GetScript("OnUpdate")(list, 0.2)
        P("after 0.2 s away: shown", tostring(list:IsShown()))
        list:GetScript("OnUpdate")(list, 0.2)
        P("after 0.4 s away: shown", tostring(list:IsShown()))
        Flush("away")
        list:GetScript("OnEvent")(list, "SOME_EVENT")
        RunTimers()
        Flush("event while hidden")
        -- another block hovered, the options window opens
        ns[spec.show](ns, block, cfg)
        for _, hide in ipairs(ns.hoverListHiders) do hide(block) end
        P("hider for its own block: shown", tostring(list:IsShown()))
        for _, hide in ipairs(ns.hoverListHiders) do hide(other) end
        P("hider for another block: shown", tostring(list:IsShown()))
        ns[spec.show](ns, block, cfg)
        ns[spec.hide](ns)
        P("Hide" .. spec.key .. ": shown", tostring(list:IsShown()))
        Flush("closing")
        Dump(list, spec.key .. " " .. cfg.marker .. " closed")
    end
    -- empty data
    if spec.key == "friends" then friendsEmpty = true end
    if spec.key == "guild" then
        local saved = guildData
        guildData = {}
        ns.GuildMembers = function() return guildData end
        ns[spec.show](ns, block, {})
        Dump(_G[spec.frame], "guild empty")
        ns[spec.hide](ns)
        guildData = saved
        inGuild = false
        P("not in a guild: show returns", Fmt(ns[spec.show](ns, block, {})), "shown", tostring(_G[spec.frame]:IsShown()))
        ns.previewMode = true
        ns[spec.show](ns, block, {})
        Dump(_G[spec.frame], "guild preview")
        ns[spec.hide](ns)
        ns.previewMode = nil
        inGuild = true
    else
        ns[spec.show](ns, block, {})
        Dump(_G[spec.frame], spec.key .. " empty")
        ns[spec.hide](ns)
        friendsEmpty = false
    end
    Flush("empty")
end
local special = {}
for _, n in ipairs(UISpecialFrames) do if n:match("List$") then special[#special + 1] = n end end
P("UISpecialFrames:", table.concat(special, ","))
P("hoverListHiders:", #ns.hoverListHiders)
realPrint(table.concat(out, "\n"))
