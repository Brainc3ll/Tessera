local _, ns = ...
local L = ns.L

-- ========================================================================
-- GroupList.lua: the clickable member list of the Group block
-- ========================================================================
-- Shown under the mouse, in place of the tooltip, when the Group block's "On hover" setting is on
-- "Group list" (the default). The members of your party or raid in the game's order, with their
-- role tags and state (offline, dead, away). A click on a name whispers; Shift + click opens a small
-- menu. The window itself (search, scrolling, closing) is PlayerList.lua.

local Tools = ns.BlockTools
local PL = ns.PlayerList
local BNET_BLUE = { 0.3, 0.75, 1 }

local totalCount = 0

-- you cannot whisper yourself
local function IsMe(f)
    return f.isMe == true
end

local function Plain(f)
    return Tools.Masked(f.label or f.name)
end

local function Color(f)
    if f.class then return Tools.ClassColor(f.class) end
    return BNET_BLUE[1], BNET_BLUE[2], BNET_BLUE[3]
end

local Group = PL.New({
    key = "group",
    frameName = "TesseraGroupList",
    rowField = "friend",
    widths = { name = 210, zone = 190 },
    events = { "GROUP_ROSTER_UPDATE", "PARTY_LEADER_CHANGED", "UNIT_CONNECTION", "PLAYER_FLAGS_CHANGED" },
    hints = { L.GUILDLIST_ROW_WHISPER, L.GUILDLIST_ROW_MENU },
    load = function(cfg)
        local members = ns.GroupMembers(cfg)
        totalCount = #members
        return members
    end,
    -- the search looks in the name, zone and note
    haystack = function(f) return (f.label or "") .. "\n" .. (f.zone or "") .. "\n" .. (f.note or "") end,
    label = Plain,
    isMe = IsMe,
    -- ChatFrameUtil first: ChatFrame_SendTell is Blizzard's old fallback, due to go
    tell = function(f) PL.Tell(f.name) end,
    menuNames = function(f) return f.name, f.label, IsMe(f) end,
    tooltip = function(_, f)
        local r, g, b = Color(f)
        GameTooltip:AddLine(f.level > 0 and ("%d %s"):format(f.level, Plain(f)) or Plain(f), r, g, b)
        if f.zone ~= "" then GameTooltip:AddLine(Tools.Masked(f.zone), 0.8, 0.8, 0.8) end
    end,
    fill = function(_, row, f)
        row.level:SetText(f.level > 0 and f.level or "")
        local r, g, b = Color(f)
        local tag = ""
        if f.dnd then tag = " " .. (_G.CHAT_FLAG_DND or "DND")
        elseif f.afk then tag = " " .. (_G.CHAT_FLAG_AFK or "AFK") end
        row.name:SetText(PL.NameText(r, g, b, Plain(f), tag))
        row.zone:SetText(Tools.Masked(f.zone or ""))
    end,
    title = function(self)
        self.list.title:SetText(("%s  |cffcccccc%s|r"):format(ns:GetBlockName("group"), totalCount))
    end,
    emptyText = function() return L.GUILDLIST_NO_MATCH end,
})

function ns:ShowGroupList(block, cfg)
    Group.Show(block, cfg)
end

-- the options window opens: the list closes (no window over another)
function ns:HideGroupList()
    Group.Hide()
end
