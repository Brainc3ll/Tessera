local _, ns = ...
local L = ns.L

-- ========================================================================
-- TravelList.lua: the clickable list of the Hearthstone block
-- ========================================================================
-- Shown under the mouse, in place of the tooltip, when the Hearthstone block's "On hover" setting is
-- on "Teleport list": the bound inn, the Hearthstone's cooldown, then the ways to travel this
-- character has learned (a mage's teleports and portals, Teleport: Moonglade, Astral Recall). A click
-- on a row casts it.
--
-- An addon may not cast: each row is a secure button, so the game itself casts. A window that holds
-- secure buttons cannot be shown, moved or hidden in combat: it opens out of combat only, closes
-- as a fight starts, and is placed in screen coordinates (anchored to the block, it would lock the
-- block in combat too).

local AWAY = 0.3 -- seconds the mouse may stay off the block and the list before the list closes

-- Spell ids. Teleports and portals, in the order of the list (1297659: WoW Forever's own Dalaran)
local OTHERS = { 556, 18960 } -- Astral Recall (shaman), Teleport: Moonglade (druid)
local TELEPORTS = { 3561, 3562, 3565, 3567, 3563, 3566, 1297659 }
local PORTALS = { 10059, 11416, 11419, 11417, 11418, 11420 }
ns.TRAVEL_SPELLS = { OTHERS, TELEPORTS, PORTALS } -- (read by the test build's probe)

local list, owner
local away = 0

local function Known(id)
    local known = C_SpellBook and C_SpellBook.IsSpellKnown
    if not known then return false end
    local ok, yes = pcall(known, id, Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0)
    return ok and yes == true
end

-- What the list shows: { { title = ... } or { spell = id }, ... }, titles only above learned spells.
-- The demo shows the teleports to everyone (its rows cast nothing).
local function Entries()
    local out = {}
    local function Add(title, spells, demo)
        local first = true
        for _, id in ipairs(spells) do
            if demo or Known(id) then
                if first and title then out[#out + 1] = { title = title } end
                first = false
                out[#out + 1] = { spell = id }
            end
        end
    end
    Add(nil, OTHERS)
    Add(L.TRAVEL_TELEPORTS, TELEPORTS, ns.previewMode)
    Add(L.TRAVEL_PORTALS, PORTALS)
    return out
end

-- Time left on a spell with a cooldown of its own (Astral Recall), or nil. In a pcall: the game may
-- keep these values secret, and comparing them would be an error
local function CooldownText(id)
    local ok, left = pcall(function()
        local info = C_Spell.GetSpellCooldown(id)
        if info and info.startTime > 0 and info.duration > 1.5 then
            return math.max(0, info.startTime + info.duration - GetTime())
        end
    end)
    if ok and left and left > 0 then return ns.BlockTools.ShortTime(left) end
end

local function Close()
    if list and list:IsShown() and not InCombatLockdown() then list:Hide() end
end

local function RowTooltip(row)
    if not row.spell then return end
    GameTooltip:SetOwner(row, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint("TOPLEFT", row, "TOPRIGHT", 10, 0)
    GameTooltip:SetSpellByID(row.spell)
    GameTooltip:Show()
end

local function MakeRow(i)
    local row = CreateFrame("Button", "TesseraTravelRow" .. i, list, "SecureActionButtonTemplate")
    row:RegisterForClicks("LeftButtonUp")
    row:SetAttribute("useOnKeyDown", false)
    row:SetAttribute("pressAndHoldAction", false)
    row:SetScript("OnEnter", RowTooltip)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    row:SetScript("PostClick", Close)
    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.12)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetPoint("LEFT", 2, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.right = row:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    row.right:SetPoint("RIGHT", -2, 0)
    row.right:SetTextColor(1, 0.6, 0.2)
    list.rows[i] = row
    return row
end

local function Build()
    if list then return end
    list = CreateFrame("Frame", "TesseraTravelList", UIParent, "BackdropTemplate")
    list:SetFrameStrata("TOOLTIP") -- the highest strata, over every window and bar
    list:SetClampedToScreen(true)
    list:EnableMouse(true)
    list.rows, list.titles = {}, {}
    list.title = list:CreateFontString(nil, "OVERLAY", "GameTooltipHeaderText")
    list.title:SetPoint("TOPLEFT", 10, -10)
    list.info = list:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    list.info:SetJustifyH("LEFT")
    list.hint = list:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    list.hint:SetJustifyH("LEFT")
    list.hint:SetTextColor(0.5, 0.8, 1)
    list:SetScript("OnShow", function(self)
        self:RegisterEvent("PLAYER_REGEN_DISABLED") -- (comes just before the game locks protected frames)
        away = 0
    end)
    list:SetScript("OnEvent", function(self) self:Hide() end)
    list:SetScript("OnHide", function(self)
        self:UnregisterAllEvents()
        GameTooltip:Hide()
    end)
    list:SetScript("OnUpdate", function(self, elapsed)
        if self:IsMouseOver() or (owner and owner:IsMouseOver()) then
            away = 0
        else
            away = away + elapsed
            if away >= AWAY then Close() end
        end
    end)
    list:Hide()
    table.insert(UISpecialFrames, "TesseraTravelList") -- closes with Escape, like Blizzard's menus
end

-- Fills, sizes and places everything; the sizes follow the font height, so a bigger text makes bigger rows
local function Layout(entries, cfg, location, cooldown)
    local font = _G["GameTooltipText"]
    local _, height
    if font then _, height = font:GetFont() end
    height = height or 12
    local rowH, icon = math.max(22, math.floor(height * 1.7)), math.floor(16 * math.max(1, height / 12))

    list.title:SetText(ns:GetBlockName("hearthstone"))
    list.info:SetText(("%s: |cffffffff%s|r\n%s: |cffffffff%s|r"):format(L.TT_BIND_LOCATION, location, L.TT_COOLDOWN, cooldown))
    local widest = math.max(180, list.title:GetStringWidth() or 0, list.info:GetStringWidth() or 0)
    local top = 10 + math.ceil(list.title:GetStringHeight() or height) + 4
    list.info:ClearAllPoints()
    list.info:SetPoint("TOPLEFT", 10, -top)
    top = top + math.ceil(list.info:GetStringHeight() or height * 2) + 4

    local rows, titles = 0, 0
    for _, entry in ipairs(entries) do
        if entry.title then
            titles = titles + 1
            local fs = list.titles[titles]
            if not fs then
                fs = list:CreateFontString(nil, "OVERLAY", "GameTooltipText")
                fs:SetTextColor(1, 0.82, 0)
                list.titles[titles] = fs
            end
            fs:SetText(entry.title)
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", 10, -(top + 6))
            fs:Show()
            top = top + rowH
        else
            rows = rows + 1
            local row = list.rows[rows] or MakeRow(rows)
            row.spell = entry.spell
            -- the demo's rows cast nothing
            local cast = not ns.previewMode
            row:SetAttribute("type", cast and "spell" or nil)
            row:SetAttribute("spell", cast and entry.spell or nil)
            row.icon:SetTexture(C_Spell.GetSpellTexture(entry.spell))
            row.icon:SetSize(icon, icon)
            row.name:SetText(C_Spell.GetSpellName(entry.spell) or "?")
            row.name:ClearAllPoints()
            row.name:SetPoint("LEFT", icon + 8, 0)
            row.right:SetText(CooldownText(entry.spell) or "")
            widest = math.max(widest, icon + 8 + (row.name:GetStringWidth() or 0) + 12 + (row.right:GetStringWidth() or 0))
            row:SetHeight(rowH)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 8, -top)
            row:SetPoint("RIGHT", -8, 0)
            row:Show()
            top = top + rowH
        end
    end
    for i = rows + 1, #list.rows do list.rows[i]:Hide() end
    for i = titles + 1, #list.titles do list.titles[i]:Hide() end

    local width = math.ceil(widest) + 20
    local hint = ns:ListHintText({ L.TRAVEL_ROW_CAST }, "hearthstone", cfg)
    list.hint:SetWidth(width - 20)
    list.hint:SetText(hint)
    list.hint:ClearAllPoints()
    list.hint:SetPoint("BOTTOMLEFT", 10, 6)
    if hint ~= "" then top = top + 6 + math.ceil(list.hint:GetStringHeight() or 0) end
    list:SetSize(width, top + 8)
end

-- Opens the list for the block. Returns false when it cannot (in combat, nothing learned): the block
-- shows its normal tooltip then
function ns:ShowTravelList(block, cfg, location, cooldown)
    if InCombatLockdown() then return false end
    local entries = Entries()
    if #entries == 0 then return false end
    Build()
    owner = block
    if list:IsShown() then away = 0 return true end
    local window = cfg and cfg.hearthListLook == "window"
    ns.ApplyListLook(list, window)
    local k = window and 1 or ((ns.db and ns.db.tooltipScale) or 1)
    list:SetScale(math.min(150, math.max(80, tonumber(cfg and cfg.hearthListScale) or 100)) / 100 * k)
    Layout(entries, cfg, location, cooldown)
    -- the tooltip's own side and alignment settings, then the same place in screen coordinates
    ns.PlaceHoverList(list, block)
    local left, _, _, top = ns:GetRectUI(list)
    list:ClearAllPoints()
    if not left then return false end
    local scale = list:GetEffectiveScale() / UIParent:GetEffectiveScale()
    list:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left / scale, top / scale)
    list:Show()
    return true
end

-- the options window opens: the list closes (no window over another)
function ns:HideTravelList()
    Close()
end

-- another block is hovered: this list closes, unless it belongs to that block
table.insert(ns.hoverListHiders, function(except, onlyAsk)
    if list and list:IsShown() and owner ~= except then
        if onlyAsk then return list, owner end
        Close()
    end
end)
