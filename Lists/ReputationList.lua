local _, ns = ...
local L = ns.L

-- ========================================================================
-- ReputationList.lua: the clickable faction list of the Reputation block
-- ========================================================================
-- Shown under the mouse, in place of the tooltip, when the Reputation block's "On hover" setting is on
-- "Faction list". Every faction you know, under the groups of the game's Reputation window, with its
-- standing and progress. A click on a faction tracks it (a tick marks it), a click on the tracked one
-- stops tracking. The window itself (search, scrolling, closing) is PlayerList.lua.

local Tools = ns.BlockTools
local Try, Percent = Tools.Try, Tools.Percent
local TICK = "Interface\\Buttons\\UI-CheckBox-Check"

local order = {} -- { { header = true, name, find } or { id, group, find }, ... }, read when the list opens
local tracked = 0
local count = 0

-- Reads the game's list. A closed group hides its factions from it: it is opened for the reading, then
-- closed again. Only once per opening, never on UPDATE_FACTION: opening a group sends that event.
local function Scan()
    wipe(order)
    local rep = C_Reputation
    if not (rep and rep.GetNumFactions and rep.GetFactionDataByIndex) then return end
    local closed, group = {}, nil
    local i = 1
    while i <= (Try(rep.GetNumFactions) or 0) and i < 1000 do
        local d = Try(rep.GetFactionDataByIndex, i)
        if d and d.isHeader then
            if d.isCollapsed and rep.ExpandFactionHeader and rep.CollapseFactionHeader then
                closed[#closed + 1] = i
                Try(rep.ExpandFactionHeader, i)
            end
            if not d.isChild or not group then
                group = { header = true, name = d.name or "?", find = "" }
                order[#order + 1] = group
            end
        end
        if d and group and (not d.isHeader or d.isHeaderWithRep) and (d.factionID or 0) > 0
            and (not rep.IsFactionActive or Try(rep.IsFactionActive, i) ~= false) then
            order[#order + 1] = { id = d.factionID, name = d.name or "?", data = d, group = group.name,
                find = (d.name or "") .. "\n" .. group.name }
            -- a group's row answers the search for any of its factions, so its title stays above them
            group.find = group.find .. "\n" .. (d.name or "")
            group.used = true
        end
        i = i + 1
    end
    for n = #closed, 1, -1 do Try(rep.CollapseFactionHeader, closed[n]) end
end

local function Standing(d)
    local text = d.reaction and _G["FACTION_STANDING_LABEL" .. d.reaction] or "?"
    local min, max, value = d.currentReactionThreshold, d.nextReactionThreshold, d.currentStanding
    if min and max and value and max > min then
        return text, math.floor(Percent(value - min, max - min)), value - min, max - min
    end
    return text
end

local Reputation = ns.PlayerList.New({
    key = "reputation",
    frameName = "TesseraReputationList",
    rowField = "faction",
    widths = { level = 1, name = 210, zone = 150 },
    events = { "UPDATE_FACTION" },
    hints = { L.REPLIST_ROW_TRACK },
    request = Scan,
    load = function()
        local out = {}
        count = 0
        local watched = C_Reputation and Try(C_Reputation.GetWatchedFactionData)
        tracked = watched and watched.factionID or 0
        for _, entry in ipairs(order) do
            if entry.header then
                if entry.used then out[#out + 1] = entry end
            else
                entry.data = C_Reputation.GetFactionDataByID and Try(C_Reputation.GetFactionDataByID, entry.id) or entry.data
                count = count + 1
                out[#out + 1] = entry
            end
        end
        return out
    end,
    haystack = function(f) return f.header and (f.name .. f.find) or f.find end,
    label = function(f) return f.name end,
    isMe = function() return false end,
    icon = function(row, f)
        row.icon:SetTexture(not f.header and f.id == tracked and TICK or nil)
        row.icon:SetTexCoord(0, 1, 0, 1)
    end,
    click = function(self, f)
        if f.header or not (C_Reputation and C_Reputation.SetWatchedFactionByID) then return end
        Try(C_Reputation.SetWatchedFactionByID, f.id == tracked and 0 or f.id)
        self.Reload() -- (and again when the game sends UPDATE_FACTION)
        if ns.UpdateBlock then ns:UpdateBlock("reputation") end
    end,
    noTooltip = function(f) return f.header end,
    rowHints = function(f) return { f.id == tracked and L.REPLIST_ROW_UNTRACK or L.REPLIST_ROW_TRACK } end,
    tooltip = function(_, f)
        GameTooltip:AddLine(f.name, 1, 0.82, 0)
        local text, pct, value, max = Standing(f.data)
        GameTooltip:AddLine(pct and ("%s  %d / %d (%d%%)"):format(text, value, max, pct) or text, 1, 1, 1)
        local about = f.data.description
        if about and about ~= "" then GameTooltip:AddLine(about, 0.8, 0.8, 0.8, true) end
    end,
    fill = function(_, row, f)
        row.level:SetText("")
        if f.header then
            row.name:SetText("|cffffd100" .. f.name .. "|r")
            row.zone:SetText("")
            return
        end
        row.name:SetText(f.name)
        local text, pct = Standing(f.data)
        local color = _G.FACTION_BAR_COLORS and f.data.reaction and _G.FACTION_BAR_COLORS[f.data.reaction]
        if color then text = ns.PlayerList.NameText(color.r, color.g, color.b, text, "") end
        row.zone:SetText(pct and ("%s %d%%"):format(text, pct) or text)
    end,
    title = function(self)
        self.list.title:SetText(("%s  |cffcccccc%d|r"):format(ns:GetBlockName("reputation"), count))
    end,
    emptyText = function() return count == 0 and L.NONE or L.REPLIST_NO_MATCH end,
})

function ns:ShowReputationList(block, cfg)
    Reputation.Show(block, cfg)
end

-- the options window opens: the list closes (no window over another)
function ns:HideReputationList()
    Reputation.Hide()
end
