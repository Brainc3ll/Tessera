local _, ns = ...
local L = ns.L

-- ========================================================================
-- FriendsList.lua: the clickable friends list of the Friends block
-- ========================================================================
-- Shown under the mouse, in place of the tooltip, when the Friends block's "On hover" setting is on
-- "Friends list" (the default). The friends online (your WoW friends and your Battle.net friends,
-- as the block's settings say), in the block's own order. A click on a name whispers, a right click
-- invites, Shift + click opens a small menu (the same two choices, for players without a right
-- button). The window itself (search, scrolling, closing) is PlayerList.lua.

local Tools = ns.BlockTools
local PL = ns.PlayerList
local BNET_BLUE = { 0.3, 0.75, 1 }

local onlineCount, totalCount = 0, 0
local myStatus -- your own status, as the tooltip shows it (nil when that part is off)

-- you cannot invite or whisper yourself
local function IsMe(f)
    return f.kind == "wow" and Ambiguate and Ambiguate(f.name, "none") == UnitName("player")
end

local function Plain(f)
    return Tools.Masked(f.label or f.name)
end

local function Color(f)
    if f.class then return Tools.ClassColor(f.class) end
    return BNET_BLUE[1], BNET_BLUE[2], BNET_BLUE[3]
end

local Friends = PL.New({
    key = "friends",
    frameName = "TesseraFriendsList",
    rowField = "friend",
    widths = { name = 210, zone = 190 },
    events = { "FRIENDLIST_UPDATE", "BN_FRIEND_ACCOUNT_ONLINE", "BN_FRIEND_ACCOUNT_OFFLINE",
               "BN_FRIEND_INFO_CHANGED", "BN_INFO_CHANGED" },
    hints = { L.GUILDLIST_ROW_WHISPER, L.GUILDLIST_ROW_INVITE, L.GUILDLIST_ROW_MENU },
    load = function(cfg)
        local friends
        friends, onlineCount, totalCount, myStatus = ns.FriendsOnline(cfg)
        return friends
    end,
    -- the search looks in the name, zone and note
    haystack = function(f) return (f.label or "") .. "\n" .. (f.zone or "") .. "\n" .. (f.note or "") end,
    label = Plain,
    isMe = IsMe,
    tell = function(f) PL.Tell(f.name, f.kind == "bnet") end,
    invite = function(f) if f.inviteName then PL.Invite(f.inviteName) end end,
    canInvite = function(f) return f.inviteName end,
    -- a WoW friend: the name; a Battle.net friend in WoW: the character; elsewhere: the account name to copy
    menuNames = function(f) return f.inviteName, f.name, IsMe(f) end,
    tooltip = function(self, f)
        local r, g, b = Color(f)
        GameTooltip:AddLine(f.level > 0 and ("%d %s"):format(f.level, Plain(f)) or Plain(f), r, g, b)
        if f.zone ~= "" then GameTooltip:AddLine(Tools.Masked(f.zone), 0.8, 0.8, 0.8) end
        if self.cfg and self.cfg.friendsNotes and type(f.note) == "string" and f.note ~= "" then
            GameTooltip:AddLine(Tools.Masked(f.note), 1, 1, 1, true)
        end
    end,
    fill = function(_, row, f)
        row.level:SetText(f.level > 0 and f.level or "")
        local r, g, b = Color(f)
        local tag = ""
        if f.dnd then tag = " " .. L.TT_DND_TAG
        elseif f.afk then tag = " " .. L.TT_AFK_TAG end
        row.name:SetText(PL.NameText(r, g, b, Plain(f), tag))
        row.zone:SetText(Tools.Masked(f.right or f.zone or ""))
    end,
    title = function(self)
        self.list.title:SetText(("%s  |cffcccccc%s|r"):format(ns:GetBlockName("friends"),
            L.GUILDLIST_ONLINE:format(onlineCount, totalCount)))
        self.list.status:SetText(myStatus or "")
    end,
    emptyText = function(self) return #self.players == 0 and L.FRIENDSLIST_EMPTY or L.GUILDLIST_NO_MATCH end,
    -- your own status, on the title line, right side (the tooltip's first line)
    build = function(list)
        list.status = list:CreateFontString(nil, "OVERLAY", "GameTooltipTextSmall")
        list.status:SetPoint("TOPRIGHT", -26, -8 - 2)
        list.status:SetJustifyH("RIGHT")
    end,
    -- the friends are read again, and refreshed when the game answers
    request = function()
        if C_FriendList and C_FriendList.ShowFriends then pcall(C_FriendList.ShowFriends) end
    end,
})

function ns:ShowFriendsList(block, cfg)
    Friends.Show(block, cfg)
end

-- the options window opens: the list closes (no window over another)
function ns:HideFriendsList()
    Friends.Hide()
end
