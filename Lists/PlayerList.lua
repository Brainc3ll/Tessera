local _, ns = ...
local L = ns.L

-- ========================================================================
-- PlayerList.lua: the window shared by the Friends, Group and Guild hover lists
-- ========================================================================
-- Each list (FriendsList.lua, GroupList.lua, GuildList.lua) is shown under the mouse, in place of
-- the block's tooltip. It stays while the mouse is on the block or on the list, and closes a moment
-- after it leaves both. A click on a name whispers, a right click invites (when the list can),
-- Shift + click opens a small menu (for players without a right button). A search field, the mouse
-- wheel and a scroll bar for a long list; only the visible rows exist (reused), so memory does not
-- depend on the number of players.
--
-- This file builds that window once per list: PlayerList.New(spec) returns the list's object, with
-- Show(block, cfg) and Hide(). Each list file only gives its players and its columns:
--   key           the block's key, also the prefix of its settings (friendsListRows, guildListLook...)
--   frameName     the window's global name (other addons and the tests read it: never change it)
--   rowField      the row's field that holds its player (row.friend, row.member)
--   widths        name and zone widths at the normal text size; columns: extra ones between them
--                 ({ field, width, color, shown(cfg) }), in order
--   load(cfg)     the players, in order (the list keeps its own counts for the title)
--   haystack(p)   the text the search looks in
--   label(p)      the name as shown (title of the menu)
--   isMe(p), tell(p), invite(p) (nil: no invite), canInvite(p)
--   menuNames(p)  name, shown name and isMe for ns.AddPlayerMenuEntries
--   tooltip(self, p)  the player's own lines of the row tooltip (the click hints follow)
--   fill(self, row, p)  the row's texts (level, name, zone and extra columns)
--   title(self)   the title line; emptyText(self) when no row matches
--   hints         the blue click hints kept under the list
--   events        refresh the list while it is shown
-- A list of something else than players (ReputationList.lua) replaces what is about players:
--   icon(row, p)  the row's icon, in place of the class icon; widths.level: the level column's width
--   click(self, p, button)  every click on a row, in place of whisper, invite and menu
--   rowHints(p)   the click lines of the row tooltip; noTooltip(p): this row has no tooltip
--   build(list)   extra parts of the window; head(self, m, width) the height above the search field
--   request()     asks the game for fresh data when the list opens; canOpen() may refuse to open

local ROWS_DEFAULT, ROWS_MIN, ROWS_MAX = 14, 5, 100 -- rows on screen: the block's "List rows" setting
local WHEEL_STEP = 3
local CLASS_ICONS = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
local AWAY = 0.3 -- seconds the mouse may stay off the block and the list before the list closes

local PlayerList = {}
ns.PlayerList = PlayerList

-- Whispers a player (bnet: a Battle.net friend, by account name)
function PlayerList.Tell(name, bnet)
    -- ChatFrameUtil first: the ChatFrame_* names are Blizzard's old fallbacks, due to go
    local util = ChatFrameUtil
    local send
    if bnet then
        send = (util and util.SendBNetTell) or ChatFrame_SendBNetTell
    else
        send = (util and util.SendTell) or ChatFrame_SendTell
    end
    if send then pcall(send, name) end
end

function PlayerList.Invite(name)
    local party = C_PartyInfo
    local invite = (party and party.InviteUnit) or _G["InviteUnit"]
    if invite then pcall(invite, name) end
end

-- The name in its color, then a text marker (away, busy): a marker too, not only a color
function PlayerList.NameText(r, g, b, name, tag)
    return ("|cff%02x%02x%02x%s|r%s"):format(r * 255 + 0.5, g * 255 + 0.5, b * 255 + 0.5, name, tag)
end

function PlayerList.New(spec)
    local self = { spec = spec, players = {} }
    local key, field = spec.key, spec.rowField
    local columns = spec.columns or {}
    local list -- the window, built on the first opening
    local shownList = {} -- the players that match the search
    local visible = ROWS_DEFAULT
    local offset = 0 -- index of the first row on screen, minus one
    local filter = ""
    local owner -- the block the list belongs to
    local away = 0

    -- the block's "Class icons" setting (on unless unchecked)
    local function ShowIcons()
        return not self.cfg or self.cfg[key .. "ListIcons"] ~= false
    end

    -- Sizes follow the font height, so a bigger text makes bigger rows
    local function Metrics()
        local font = _G["GameTooltipText"] or _G["GameFontHighlight"]
        local _, height
        if font then _, height = font:GetFont() end
        local k = math.max(1, (height or 12) / 12)
        local m = {
            row = math.max(22, math.floor((height or 12) * 1.7)),
            icon = math.floor(16 * k), level = math.floor((spec.widths.level or 26) * k),
            name = math.floor(spec.widths.name * k), zone = math.floor(spec.widths.zone * k),
        }
        for _, c in ipairs(columns) do m[c.field] = math.floor(c.width * k) end
        return m
    end

    -- The rows that match the search
    local function Filter()
        wipe(shownList)
        local needle = filter:lower()
        for _, p in ipairs(self.players) do
            if needle == "" then
                shownList[#shownList + 1] = p
            else
                if spec.haystack(p):lower():find(needle, 1, true) then shownList[#shownList + 1] = p end
            end
        end
    end

    local function CanInvite(p)
        return spec.invite and spec.canInvite(p)
    end

    local function RowMenu(row)
        local p = row[field]
        if not p or not MenuUtil or not MenuUtil.CreateContextMenu then return end
        -- the menu opens in a lower strata than the list: the list steps back so the menu stays visible
        list:SetFrameStrata("DIALOG")
        MenuUtil.CreateContextMenu(row, function(_, root)
            root:CreateTitle(spec.label(p))
            root:CreateButton(L.GUILDLIST_WHISPER, function() spec.tell(p) list:Hide() end)
            if CanInvite(p) and not spec.isMe(p) then root:CreateButton(L.GUILDLIST_INVITE, function() spec.invite(p) end) end
            ns.AddPlayerMenuEntries(root, spec.menuNames(p))
        end)
    end

    local function RowClick(row, button)
        local p = row[field]
        if not p then return end
        if spec.click then spec.click(self, p, button) return end
        if IsShiftKeyDown() then RowMenu(row) return end
        -- you cannot invite or whisper yourself
        if spec.isMe(p) then return end
        if button == "RightButton" and spec.invite then
            spec.invite(p)
        else
            spec.tell(p)
            list:Hide()
        end
    end

    local function RowTooltip(row)
        local p = row[field]
        if not p or (spec.noTooltip and spec.noTooltip(p)) then return end
        -- beside the list, not over its scroll bar: the row stops a few pixels before the list's edge
        GameTooltip:SetOwner(row, "ANCHOR_NONE")
        local listRight, rowRight = list:GetRight(), row:GetRight()
        local gap = 26
        if listRight and rowRight then
            gap = (listRight - rowRight) * list:GetEffectiveScale() / GameTooltip:GetEffectiveScale() + 2
        end
        GameTooltip:ClearAllPoints()
        GameTooltip:SetPoint("TOPLEFT", row, "TOPRIGHT", gap, 0)
        spec.tooltip(self, p)
        if spec.rowHints then
            GameTooltip:AddLine(" ")
            for _, line in ipairs(spec.rowHints(p)) do GameTooltip:AddLine(line, 0.5, 0.8, 1) end
        elseif not spec.isMe(p) then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.GUILDLIST_ROW_WHISPER, 0.5, 0.8, 1)
            if CanInvite(p) then GameTooltip:AddLine(L.GUILDLIST_ROW_INVITE, 0.5, 0.8, 1) end
            GameTooltip:AddLine(L.GUILDLIST_ROW_MENU, 0.5, 0.8, 1)
        end
        GameTooltip:Show()
    end

    local function FillRow(row, p)
        row[field] = p
        if not p then row:Hide() return end
        local coords = p.class and _G.CLASS_ICON_TCOORDS and _G.CLASS_ICON_TCOORDS[p.class]
        if spec.icon then
            spec.icon(row, p)
        elseif coords then
            row.icon:SetTexture(CLASS_ICONS)
            row.icon:SetTexCoord(unpack(coords))
        else
            row.icon:SetTexture(nil)
        end
        spec.fill(self, row, p)
        row:Show()
    end

    -- Draws what is on screen: the header, the rows from `offset`, the scroll bar
    local function Draw()
        if not list then return end
        local total = #shownList
        local maxOffset = math.max(0, total - visible)
        -- fewer names than rows: the list gets shorter (3 rows at least, for the search and its message)
        local sz = list.sizes
        if sz then list:SetHeight(sz.top + math.max(3, math.min(visible, total)) * sz.row + 8 + sz.hint) end
        offset = math.min(math.max(0, offset), maxOffset)
        for i, row in ipairs(list.rows) do FillRow(row, i <= visible and shownList[offset + i] or nil) end
        spec.title(self)
        list.empty:SetShown(total == 0)
        if total == 0 then list.empty:SetText(spec.emptyText(self)) end
        list.bar:SetShown(maxOffset > 0)
        list.bar:SetMinMaxValues(0, math.max(1, maxOffset))
        list.syncing = true
        list.bar:SetValue(offset)
        list.syncing = nil
    end

    local function Reload()
        local cfg = self.cfg or (ns.db and ns.db.blocks and ns.db.blocks[key])
        self.players = spec.load(cfg)
        Filter()
        Draw()
    end
    self.Reload = Reload

    -- The game's events come in bursts: one reload every half second at most
    local reloadQueued = false
    local function QueueReload()
        if reloadQueued then return end
        reloadQueued = true
        C_Timer.After(0.5, function()
            reloadQueued = false
            if list and list:IsShown() then Reload() end
        end)
    end

    local function Scroll(delta)
        offset = offset - delta * WHEEL_STEP
        Draw()
    end

    local function Label(row, after, width)
        local fs = row:CreateFontString(nil, "OVERLAY", "GameTooltipText")
        fs:SetPoint("LEFT", after, "RIGHT", 4, 0)
        fs:SetWidth(width)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        return fs
    end

    -- One row of the list (made once, then reused); Layout() sizes and places it
    local function MakeRow(i, m)
        local row = CreateFrame("Button", nil, list)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta) Scroll(delta) end)
        row:SetScript("OnClick", RowClick)
        row:SetScript("OnEnter", RowTooltip)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.12)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(m.icon, m.icon)
        row.icon:SetPoint("LEFT", 2, 0)
        row.level = row:CreateFontString(nil, "OVERLAY", "GameTooltipText")
        row.level:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
        row.level:SetWidth(m.level)
        row.level:SetJustifyH("LEFT")
        row.level:SetTextColor(0.8, 0.8, 0.8)
        row.name = Label(row, row.level, m.name)
        local last = row.name
        for _, c in ipairs(columns) do
            row[c.field] = Label(row, last, m[c.field])
            if c.color then row[c.field]:SetTextColor(c.color[1], c.color[2], c.color[3]) end
            last = row[c.field]
        end
        row.zone = row:CreateFontString(nil, "OVERLAY", "GameTooltipText")
        row.zone:SetPoint("LEFT", last, "RIGHT", 4, 0)
        row.zone:SetPoint("RIGHT", -2, 0)
        row.zone:SetJustifyH("RIGHT")
        row.zone:SetWordWrap(false)
        row.zone:SetTextColor(0.8, 0.8, 0.8)
        list.rows[i] = row
        return row
    end

    -- The blue click hints of the block's tooltip, kept under the list (they go with the tooltip it replaces)
    local function HintText()
        return ns:ListHintText(spec.hints, owner and owner.key, self.cfg)
    end

    -- Sizes the list for `rows` visible rows at `scale` percent; makes the rows it lacks
    local function Layout(rows, scale)
        local m = Metrics()
        local iconW = ShowIcons() and m.icon or 0
        local on, extra = {}, 0
        for i, c in ipairs(columns) do
            on[i] = not c.shown or c.shown(self.cfg)
            if on[i] then extra = extra + m[c.field] end
        end
        local width = 16 + iconW + m.level + m.name + extra + m.zone + 16 + 10
        local head = spec.head and spec.head(self, m, width) or (8 + m.row + 4) -- title
        local top = head + m.row + 4 -- and the search field
        rows = math.min(ROWS_MAX, math.max(ROWS_MIN, tonumber(rows) or ROWS_DEFAULT))
        visible = rows
        -- the tooltip size setting (General tab) also sizes the list when it looks like a tooltip
        local k = (self.cfg and self.cfg[key .. "ListLook"] == "window") and 1 or ((ns.db and ns.db.tooltipScale) or 1)
        list:SetScale(math.min(150, math.max(80, tonumber(scale) or 100)) / 100 * k)
        local hintText = HintText()
        list.hint:SetWidth(width - 20)
        list.hint:SetText(hintText)
        local hintH = hintText ~= "" and ((list.hint:GetStringHeight() or 0) + 8) or 0
        list:SetSize(width, top + rows * m.row + 8 + hintH)
        list.sizes = { top = top, row = m.row, hint = hintH } -- Draw() shortens the list to its rows
        list.hint:ClearAllPoints()
        list.hint:SetPoint("BOTTOMLEFT", 10, 6)
        list.box:ClearAllPoints()
        list.box:SetPoint("TOPLEFT", 14, -head)
        list.box:SetSize(width - 36, m.row)
        list.empty:ClearAllPoints()
        list.empty:SetPoint("TOP", list, "TOP", 0, -(top + 8))
        list.bar:ClearAllPoints()
        list.bar:SetPoint("TOPRIGHT", -6, -top)
        list.bar:SetSize(12, rows * m.row)
        for i = 1, rows do
            local row = list.rows[i] or MakeRow(i, m)
            row:SetSize(width - 32, m.row)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 8, -(top + (i - 1) * m.row))
            row.icon:SetSize(math.max(1, iconW), m.icon)
            row.icon:SetShown(iconW > 0)
            for c, col in ipairs(columns) do
                row[col.field]:SetShown(on[c])
                row[col.field]:SetWidth(on[c] and m[col.field] or 1)
            end
        end
        for i = rows + 1, #list.rows do list.rows[i]:Hide() end
    end

    local function Build()
        if list then return list end
        list = CreateFrame("Frame", spec.frameName, UIParent, "BackdropTemplate")
        self.list = list
        list:SetFrameStrata("TOOLTIP") -- the highest strata, over every window and bar
        list:SetClampedToScreen(true)
        list:EnableMouse(true)
        list:EnableMouseWheel(true)
        list:SetScript("OnMouseWheel", function(_, delta) Scroll(delta) end)

        list.title = list:CreateFontString(nil, "OVERLAY", "GameTooltipHeaderText")
        list.title:SetPoint("TOPLEFT", 10, -8 - 2)
        list.title:SetPoint("RIGHT", -10, 0)
        list.title:SetJustifyH("LEFT")
        if spec.build then spec.build(list) end

        local box = CreateFrame("EditBox", nil, list, "InputBoxTemplate")
        box:SetAutoFocus(false)
        box:SetMaxLetters(40)
        box.hint = box:CreateFontString(nil, "OVERLAY", "GameFontDisable")
        box.hint:SetPoint("LEFT", 2, 0)
        box.hint:SetText(L.GUILDLIST_SEARCH)
        box:SetScript("OnTextChanged", function(edit)
            filter = edit:GetText() or ""
            edit.hint:SetShown(filter == "" and not edit:HasFocus())
            offset = 0
            Filter()
            Draw()
        end)
        box:SetScript("OnEditFocusGained", function(edit) edit.hint:Hide() end)
        box:SetScript("OnEditFocusLost", function(edit) edit.hint:SetShown((edit:GetText() or "") == "") end)
        box:SetScript("OnEscapePressed", function(edit)
            if (edit:GetText() or "") ~= "" then edit:SetText("") end
            edit:ClearFocus()
        end)
        box:SetScript("OnEnterPressed", function(edit) edit:ClearFocus() end)
        list.box = box

        list.hint = list:CreateFontString(nil, "OVERLAY", "GameTooltipText")
        list.hint:SetJustifyH("LEFT")
        list.hint:SetTextColor(0.5, 0.8, 1)
        list.rows = {}
        list.empty = list:CreateFontString(nil, "OVERLAY", "GameFontDisable")

        local bar = CreateFrame("Slider", nil, list)
        bar:SetOrientation("VERTICAL")
        bar:SetValueStep(1)
        bar:SetObeyStepOnDrag(true)
        bar:SetMinMaxValues(0, 1)
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetAllPoints()
        track:SetColorTexture(1, 1, 1, 0.08)
        bar:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
        local thumb = bar:GetThumbTexture()
        if thumb then thumb:SetSize(12, 18) end
        bar:SetScript("OnValueChanged", function(_, value)
            if list.syncing then return end
            offset = math.floor(value + 0.5)
            Draw()
        end)
        list.bar = bar

        list:SetScript("OnShow", function(frame)
            for _, event in ipairs(spec.events) do
                pcall(frame.RegisterEvent, frame, event)
            end
            away = 0
        end)
        -- closes a moment after the mouse leaves the block and the list (it stays while you type a search)
        list:SetScript("OnUpdate", function(frame, elapsed)
            if frame:IsMouseOver() or (owner and owner:IsMouseOver()) or frame.box:HasFocus() or ns.dragging then
                away = 0
            else
                away = away + elapsed
                if away >= AWAY then frame:Hide() end
            end
        end)
        list:SetScript("OnHide", function(frame)
            frame:UnregisterAllEvents()
            frame.box:ClearFocus()
            GameTooltip:Hide()
        end)
        list:SetScript("OnEvent", QueueReload)
        list:Hide()
        -- closes with Escape, like Blizzard's menus
        table.insert(UISpecialFrames, spec.frameName)
        return list
    end

    function self.Show(block, cfg)
        if spec.canOpen and not spec.canOpen() then return end
        Build()
        owner = block or UIParent
        if list:IsShown() then away = 0 return end
        list:SetFrameStrata("TOOLTIP")
        self.cfg = cfg
        -- the game's own tooltip look (or the look another addon gives it), or Tessera's windows
        ns.ApplyListLook(list, cfg and cfg[key .. "ListLook"] == "window")
        -- after the skin, which sets the windows' own scale: the block's "List size" wins
        Layout(cfg and cfg[key .. "ListRows"], cfg and cfg[key .. "ListScale"])
        ns.PlaceHoverList(list, owner) -- the tooltip's own side and alignment settings
        offset = 0
        list.box:SetText("")
        filter = "" -- (the search field empties itself; the filter follows even if no event comes)
        -- fresh data, refreshed again when the game answers
        if spec.request then spec.request() end
        Reload()
        list:Show()
    end

    -- the options window opens: the list closes (no window over another)
    function self.Hide()
        if list and list:IsShown() then list:Hide() end
    end

    -- another block is hovered: this list closes, unless it belongs to that block
    table.insert(ns.hoverListHiders, function(except, onlyAsk)
        if list and list:IsShown() and owner ~= except then
            if onlyAsk then return list, owner end
            list:Hide()
        end
    end)

    return self
end
