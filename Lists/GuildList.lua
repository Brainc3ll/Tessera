local _, ns = ...
local L = ns.L

-- ========================================================================
-- GuildList.lua: the clickable guild list of the Guild block
-- ========================================================================
-- Shown under the mouse, in place of the tooltip, when the Guild block's "Member list" setting is on.
-- Online members only, in the order of the block's own settings (sort, leaders on top), with their
-- rank and note. A click on a name whispers, a right click invites, Shift + click opens a small menu
-- (the same two choices, for players without a right button). The guild's emblem and message of the
-- day above the search field. The window itself (search, scrolling, closing) is PlayerList.lua.

local Tools = ns.BlockTools
local PL = ns.PlayerList
local Guild -- the list's object (PlayerList.New), below

-- the tooltip's own checkboxes (count, message, rank, note) also drive the list
local function On(field)
    return not Guild.cfg or Guild.cfg[field] ~= false
end

local function Short(name, context)
    return Ambiguate and Ambiguate(name, context) or name
end

local function IsMe(name)
    return Short(name, "none") == UnitName("player")
end

local function Plain(name)
    return Tools.Masked(Short(name, "guild"))
end

Guild = PL.New({
    key = "guild",
    frameName = "TesseraGuildList",
    rowField = "member",
    widths = { name = 160, zone = 170 },
    columns = {
        { field = "rank", width = 100, color = { 1, 0.82, 0 }, shown = function() return On("guildTipRank") end },
        -- the member's public note, white, as in the tooltip (shown with the "Note" tooltip setting)
        { field = "note", width = 150, shown = function() return On("guildTipNote") end },
    },
    events = { "GUILD_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE" },
    hints = { L.GUILDLIST_ROW_WHISPER, L.GUILDLIST_ROW_INVITE, L.GUILDLIST_ROW_MENU },
    load = function(cfg) return ns.GuildMembers(cfg) end,
    -- the search looks in the name, zone, rank and note
    haystack = function(m) return (m.name or "") .. "\n" .. (m.zone or "") .. "\n" .. (m.rank or "") .. "\n" .. (m.note or "") end,
    label = function(m) return Plain(m.name) end,
    isMe = function(m) return IsMe(m.name) end,
    tell = function(m) PL.Tell(m.name) end,
    invite = function(m) PL.Invite(m.name) end,
    canInvite = function() return true end,
    menuNames = function(m) return m.name, m.name, IsMe(m.name) end,
    tooltip = function(_, m)
        local r, g, b = Tools.ClassColor(m.class)
        GameTooltip:AddLine(("%d %s"):format(m.level, Plain(m.name)), r, g, b)
        if On("guildTipRank") and type(m.rank) == "string" and m.rank ~= "" then GameTooltip:AddLine(m.rank, 1, 0.82, 0) end
        if m.zone ~= "" then GameTooltip:AddLine(Tools.Masked(m.zone), 0.8, 0.8, 0.8) end
        if On("guildTipNote") and type(m.note) == "string" and m.note ~= "" then GameTooltip:AddLine(Tools.Masked(m.note), 1, 1, 1, true) end
    end,
    fill = function(_, row, m)
        row.level:SetText(m.level)
        local r, g, b = Tools.ClassColor(m.class)
        local tag = ""
        -- a text marker too, not only a color (status: 1 away, 2 busy)
        if m.status == 1 then tag = " " .. (_G.CHAT_FLAG_AFK or "AFK")
        elseif m.status == 2 then tag = " " .. (_G.CHAT_FLAG_DND or "DND") end
        row.name:SetText(PL.NameText(r, g, b, Plain(m.name), tag))
        row.rank:SetText(Tools.Masked(m.rank or ""))
        row.note:SetText(type(m.note) == "string" and Tools.Masked(m.note) or "")
        row.zone:SetText(Tools.Masked(m.zone or ""))
    end,
    title = function(self)
        local guild = GetGuildInfo("player")
        local count, online = GetNumGuildMembers()
        if ns.previewMode then guild, count, online = ns.PREVIEW_GUILD.name, ns.PREVIEW_GUILD.total, ns.PREVIEW_GUILD.online end
        if On("guildTipCount") then
            self.list.title:SetText(("%s  |cffcccccc%s|r"):format(Tools.Masked(guild or "", "guild"),
                L.GUILDLIST_ONLINE:format(online or #self.players, count or 0)))
        else
            self.list.title:SetText(Tools.Masked(guild or "", "guild"))
        end
    end,
    emptyText = function(self) return #self.players == 0 and L.GUILDLIST_EMPTY or L.GUILDLIST_NO_MATCH end,
    build = function(list)
        list.emblem = list:CreateTexture(nil, "ARTWORK")
        list.emblem:SetPoint("TOP", list, "TOP", 0, -8)
        list.emblem:Hide()
        list.motd = list:CreateFontString(nil, "OVERLAY", "GameTooltipText")
        list.motd:SetPoint("TOPLEFT", list.title, "BOTTOMLEFT", 0, -4)
        list.motd:SetJustifyH("LEFT")
        list.motd:SetWordWrap(true)
        list.motd:SetMaxLines(4)
        list.motd:SetTextColor(0.9, 0.9, 0.55)
    end,
    -- emblem, title and message of the day, above the search field
    head = function(self, m, width)
        local list = self.list
        local motd = On("guildTipMotd") and ns.GuildMOTD() -- (never asked in combat: the game blocks it)
        if ns.previewMode and On("guildTipMotd") then motd = ns.PREVIEW_GUILD.motd end
        local hasMotd = type(motd) == "string" and motd ~= ""
        -- the message of the day wraps onto as many lines as it needs (4 at most)
        local motdHeight = 0
        if hasMotd then
            list.motd:SetWidth(width - 20)
            list.motd:SetText(Tools.Masked(motd, "guild"))
            motdHeight = math.max(m.row, (list.motd:GetStringHeight() or 0) + 4)
        end
        list.motd:SetShown(hasMotd)
        -- the guild's emblem above the title, like a heading (GuildEmblem in ModulesSocial.lua)
        local emblem = not ns.previewMode and ns.GuildEmblem and ns.GuildEmblem()
        local emblemH = emblem and (ns.GUILD_EMBLEM_SIZE + 6) or 0
        list.emblem:SetShown(emblem and true or false)
        if emblem then
            list.emblem:SetTexture(emblem)
            list.emblem:SetSize(ns.GUILD_EMBLEM_SIZE, ns.GUILD_EMBLEM_SIZE)
        end
        list.title:ClearAllPoints()
        list.title:SetPoint("TOPLEFT", 10, -8 - 2 - emblemH)
        list.title:SetPoint("RIGHT", -10, 0)
        return 8 + emblemH + m.row + motdHeight + 4
    end,
    canOpen = function() return IsInGuild() or ns.previewMode end,
    -- the roster is read again, and refreshed when the server answers
    request = function()
        if C_GuildInfo and C_GuildInfo.GuildRoster then C_GuildInfo.GuildRoster() end
    end,
})

function ns:ShowGuildList(block, cfg)
    Guild.Show(block, cfg)
end

-- the options window opens: the list closes (no window over another)
function ns:HideGuildList()
    Guild.Hide()
end
