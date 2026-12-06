local _, ns = ...
local L = ns.L

-- The Gold block's tooltip (2.1.1, written anew): the money in your pocket on the title line, this
-- session, an hour's pace, the last days (their total, a bar per day, a line per day), then your
-- characters and their total. Every part can be turned off, and the amounts follow the player's
-- choices: coins or letters, how precise, the colors of a gain and a loss.

local GOLD_ICON = "Interface\\MoneyFrame\\UI-GoldIcon"
local SILVER_ICON = "Interface\\MoneyFrame\\UI-SilverIcon"
local COPPER_ICON = "Interface\\MoneyFrame\\UI-CopperIcon"
local BAR_TEXTURE = "Interface\\Buttons\\WHITE8X8"
local GAIN = { r = 0.3, g = 1, b = 0.3 }
local LOSS = { r = 1, g = 0.3, b = 0.3 }
local BAR_LINES = 3 -- the empty lines the bars stand on

-- A part is on unless the player cleared it (a profile from before the setting keeps it on)
local function On(cfg, field)
    return not cfg or cfg[field] ~= false
end

local function Hex(c)
    return ("|cff%02x%02x%02x"):format(math.floor((c.r or 1) * 255 + 0.5), math.floor((c.g or 1) * 255 + 0.5),
        math.floor((c.b or 1) * 255 + 0.5))
end

-- A coin drawn in its own room: no horizontal offset, so the last coin never goes past the edge
local function Coin(icon)
    return ("|T%s:12:12|t"):format(icon)
end

-- One amount (copper, never negative) as the player wants it: coins or letters, and how precise.
-- A coin smaller than the precision is dropped only when a bigger coin is there to show.
local function Amount(copper, cfg)
    local gold, silver, rest = math.floor(copper / 10000), math.floor(copper % 10000 / 100), copper % 100
    local precision = cfg and cfg.goldTipPrecision or "full"
    if precision == "gold" and gold > 0 then
        gold, silver, rest = math.floor(copper / 10000 + 0.5), nil, nil
    elseif precision == "goldSilver" and (gold > 0 or silver > 0) then
        silver = math.floor(copper % 10000 / 100 + 0.5)
        if silver == 100 then gold, silver = gold + 1, 0 end
        rest = nil
    end
    local letters = cfg and cfg.goldTipCoins == "letters"
    local parts = {}
    local function Add(n, icon, letter)
        if letters then
            parts[#parts + 1] = n .. letter
        else
            parts[#parts + 1] = n .. Coin(icon)
        end
    end
    if gold > 0 then
        Add(BreakUpLargeNumbers and BreakUpLargeNumbers(gold) or tostring(gold), GOLD_ICON, L.COIN_G)
    end
    if silver and (silver > 0 or (gold > 0 and rest and rest > 0)) then Add(silver, SILVER_ICON, L.COIN_S) end
    if rest and (rest > 0 or #parts == 0) then Add(rest, COPPER_ICON, L.COIN_C) end
    if #parts == 0 then Add(0, COPPER_ICON, L.COIN_C) end
    return table.concat(parts, " ")
end

-- A gain or a loss: a sign and the amount in the gain or loss color
local function Signed(copper, cfg)
    local color = copper >= 0 and (cfg and cfg.goldGainColor or GAIN) or (cfg and cfg.goldLossColor or LOSS)
    return Hex(color) .. (copper >= 0 and "+ " or "- ") .. "|r" .. Amount(math.abs(copper), cfg)
end

-- The last days of this character, newest first
local function LastDays(cfg)
    local days = ns.sv and ns.sv.goldHistory and ns.sv.goldHistory[ns.charKey]
    local list = {}
    if not days then return list end
    -- the days of the chosen length only (an older day waits for the next gold change to be deleted)
    local keep = tonumber(cfg and cfg.goldHistoryDays) or 7
    local oldest = date("%Y-%m-%d", time() - (keep - 1) * 86400)
    for day, net in pairs(days) do
        if day >= oldest then list[#list + 1] = { day = day, net = net } end
    end
    table.sort(list, function(a, b) return a.day > b.day end)
    return list
end

local function DayLabel(day)
    local m, d = day:match("%d+-(%d+)-(%d+)")
    return d and (d .. "/" .. m) or day
end

-- The bars: drawn on a frame of the tooltip over a few empty lines, one bar per day (oldest on the
-- left), as tall as the day's gain or loss compared with the biggest; hidden again when the tooltip
-- is cleared, so another block's tooltip never shows them
local holders = setmetatable({}, { __mode = "k" })
local function Holder(tt)
    local h = holders[tt]
    if h then return h end
    if not (tt.CreateTexture and CreateFrame) then return nil end
    h = CreateFrame("Frame", nil, tt)
    h.bars = {}
    h:Hide()
    if tt.HasScript and tt:HasScript("OnTooltipCleared") then tt:HookScript("OnTooltipCleared", function() h:Hide() end) end
    h:SetScript("OnSizeChanged", function(self) self:Layout() end)
    function h:Layout()
        local width, height = self:GetWidth() or 0, self:GetHeight() or 0
        local n = #self.values
        if n == 0 or width <= 0 or height <= 0 then return end
        local gap = 2
        local barW = math.max(1, (width - gap * (n - 1)) / n)
        for i, v in ipairs(self.values) do
            local bar = self.bars[i]
            bar:ClearAllPoints()
            bar:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", (i - 1) * (barW + gap), 0)
            bar:SetSize(barW, math.max(1, height * v.size))
            bar:SetVertexColor(v.color.r or 1, v.color.g or 1, v.color.b or 1, 0.9)
            bar:Show()
        end
        for i = n + 1, #self.bars do self.bars[i]:Hide() end
    end
    holders[tt] = h
    return h
end

local function AddBars(tt, list, cfg)
    local name = tt.GetName and tt:GetName()
    local h = name and Holder(tt)
    if not h then return end
    local biggest = 0
    for _, d in ipairs(list) do biggest = math.max(biggest, math.abs(d.net)) end
    if biggest == 0 then return end
    local first = tt:NumLines() + 1
    for _ = 1, BAR_LINES do tt:AddLine(" ") end
    local top, bottom = _G[name .. "TextLeft" .. first], _G[name .. "TextLeft" .. (first + BAR_LINES - 1)]
    if not (top and bottom) then return end
    h.values = {}
    for i = #list, 1, -1 do
        local net = list[i].net
        h.values[#h.values + 1] = { size = math.max(0.04, math.abs(net) / biggest),
            color = net >= 0 and (cfg and cfg.goldGainColor or GAIN) or (cfg and cfg.goldLossColor or LOSS) }
    end
    for i = #h.bars + 1, #h.values do
        local bar = h:CreateTexture(nil, "ARTWORK")
        bar:SetTexture(BAR_TEXTURE)
        h.bars[i] = bar
    end
    h:ClearAllPoints()
    h:SetPoint("TOPLEFT", top, "TOPLEFT", 0, -2)
    h:SetPoint("BOTTOM", bottom, "BOTTOM", 0, 0)
    h:SetPoint("RIGHT", tt, "RIGHT", -10, 0)
    h:Show()
    h:Layout()
    tt:AddDoubleLine(DayLabel(list[#list].day), DayLabel(list[1].day), 0.6, 0.6, 0.6, 0.6, 0.6, 0.6)
end

-- The money on the title line, on its right; a tooltip with no such line gets a line of its own
local function PocketOnTitle(tt, money, cfg)
    local name = tt.GetName and tt:GetName()
    local right = name and _G[name .. "TextRight1"]
    if right and right.SetText and tt:NumLines() >= 1 then
        right:SetText(Amount(money, cfg))
        right:SetTextColor(1, 1, 1)
        right:Show()
    else
        tt:AddDoubleLine(L.TT_POCKET, Amount(money, cfg), 1, 0.82, 0, 1, 1, 1)
    end
end

local function Heading(tt, text)
    ns.TooltipGap(tt)
    tt:AddLine(text, 1, 0.82, 0)
end

-- Your characters, sorted as the player wants, the small amounts hidden; this character is always there
local function Characters(tt, cfg)
    local onlyTraders = cfg and cfg.goldScope == "total"
    local faction, realm = ns.GoldFaction(), GetRealmName and GetRealmName() or ""
    local floor = (tonumber(cfg and cfg.goldCharMin) or 0) * 10000
    local chars, total, counted = {}, 0, 0
    for name, data in pairs(ns.sv.chars or {}) do
        local mine = name == ns.charKey
        if mine or not onlyTraders or ns.GoldIsTrader(data, faction, realm) then
            total, counted = total + (data.money or 0), counted + 1
            if mine or (data.money or 0) >= floor then
                chars[#chars + 1] = { name = name, money = data.money or 0, class = data.class, mine = mine }
            end
        end
    end
    if counted < 2 then return end -- (one character: its amount is already on the title line)
    local sort = cfg and cfg.goldCharSort or "money"
    table.sort(chars, function(a, b)
        if sort == "current" and a.mine ~= b.mine then return a.mine end
        if sort == "name" then return a.name < b.name end
        if a.money ~= b.money then return a.money > b.money end
        return a.name < b.name
    end)
    Heading(tt, L.TT_CHARACTERS)
    for _, c in ipairs(chars) do
        local r, g, b = ns.BlockTools.ClassColor(c.class)
        tt:AddDoubleLine(ns.BlockTools.Masked(ns.ShortCharName(c.name), "alts"), Amount(c.money, cfg), r, g, b, 1, 1, 1)
    end
    tt:AddDoubleLine(L.TT_TOTAL, Amount(total, cfg), 1, 0.82, 0, 1, 1, 1)
    tt:AddLine(L.GOLD_FORGET_HINT, 0.6, 0.6, 0.6)
end

function ns.GoldTooltip(tt, cfg)
    if ns:IsStreamer("gold") then
        tt:AddLine(L.STREAMER_TOOLTIP, 0.8, 0.8, 0.8, true)
        return
    end
    local money = GetMoney() or 0
    if On(cfg, "goldTipHeader") then PocketOnTitle(tt, money, cfg) end

    local earned = money - (ns.sessionMoney or money)
    if On(cfg, "goldTipSession") then tt:AddDoubleLine(L.TT_SESSION, Signed(earned, cfg), 1, 1, 1, 1, 1, 1) end
    local hours = (GetTime() - (ns.BlockTools.session.gainStart or GetTime())) / 3600
    if On(cfg, "goldTipHour") and hours >= 0.1 and earned ~= 0 then
        tt:AddDoubleLine(L.TT_GOLD_HOUR, Signed(math.floor(earned / hours), cfg), 1, 1, 1, 1, 1, 1)
    end

    if On(cfg, "goldTipHistory") then
        local list = LastDays(cfg)
        if #list > 0 then
            Heading(tt, L.TT_GOLD_HISTORY)
            if On(cfg, "goldTipPeriod") then
                local sum = 0
                for _, d in ipairs(list) do sum = sum + d.net end
                tt:AddDoubleLine(L.TT_GOLD_PERIOD, Signed(sum, cfg), 1, 1, 1, 1, 1, 1)
            end
            if On(cfg, "goldTipBars") and #list > 1 then AddBars(tt, list, cfg) end
            if On(cfg, "goldTipDays") then
                for _, d in ipairs(list) do tt:AddDoubleLine(DayLabel(d.day), Signed(d.net, cfg), 1, 1, 1, 1, 1, 1) end
            end
        end
    end

    if On(cfg, "goldTipChars") then Characters(tt, cfg) end
end

-- (for the mock: the amount text without a tooltip, and the bars a tooltip shows)
ns.GoldTooltipAmount = Amount
ns.GoldTooltipBars = function(tt) return holders[tt] end
