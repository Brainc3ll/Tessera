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

-- One amount (copper, never negative) as its parts, as precise as the player wants: { n, kind }.
-- A coin smaller than the precision is dropped only when a bigger coin is there to show.
local function Parts(copper, cfg)
    local gold, silver, rest = math.floor(copper / 10000), math.floor(copper % 10000 / 100), copper % 100
    local precision = cfg and cfg.goldTipPrecision or "full"
    if precision == "gold" and gold > 0 then
        gold, silver, rest = math.floor(copper / 10000 + 0.5), nil, nil
    elseif precision == "goldSilver" and (gold > 0 or silver > 0) then
        silver = math.floor(copper % 10000 / 100 + 0.5)
        if silver == 100 then gold, silver = gold + 1, 0 end
        rest = nil
    end
    local parts = {}
    if gold > 0 then
        parts[#parts + 1] = { n = BreakUpLargeNumbers and BreakUpLargeNumbers(gold) or tostring(gold), kind = "gold" }
    end
    if silver and (silver > 0 or (gold > 0 and rest and rest > 0)) then parts[#parts + 1] = { n = tostring(silver), kind = "silver" } end
    if rest and (rest > 0 or #parts == 0) then parts[#parts + 1] = { n = tostring(rest), kind = "copper" } end
    if #parts == 0 then parts[1] = { n = "0", kind = "copper" } end
    return parts
end

local ICON = { gold = GOLD_ICON, silver = SILVER_ICON, copper = COPPER_ICON }
local LETTER = { gold = "COIN_G", silver = "COIN_S", copper = "COIN_C" }
local LETTER_COLOR = { gold = "|cffffd700", silver = "|cffc7c7cf", copper = "|cffeda55f" } -- (each in its coin's color)

-- The amount as text: letters, or coins inside the text (where Tessera cannot place the coins itself)
local function Amount(copper, cfg)
    local letters = cfg and cfg.goldTipCoins == "letters"
    local out = {}
    for _, p in ipairs(Parts(copper, cfg)) do
        out[#out + 1] = p.n .. (letters and (LETTER_COLOR[p.kind] .. L[LETTER[p.kind]] .. "|r") or Coin(ICON[p.kind]))
    end
    return table.concat(out, " ")
end

-- A gain or a loss: a sign and the amount in the gain or loss color
local function SignColor(copper, cfg)
    return copper >= 0 and (cfg and cfg.goldGainColor or GAIN) or (cfg and cfg.goldLossColor or LOSS)
end
local function Signed(copper, cfg)
    return Hex(SignColor(copper, cfg)) .. (copper >= 0 and "+ " or "- ") .. "|r" .. Amount(math.abs(copper), cfg)
end

-- Coins placed by Tessera (2.1.1). The game draws a coin picture inside a text about 3 px wider than
-- it measures it, and aligns the text with its measure: the more coins on a line, the further it went
-- past the edge (letters lined up perfectly). So the line's own text only reserves the room (hidden),
-- and Tessera draws the digits and the coins over it, in columns: copper under copper, silver under
-- silver, gold under gold, the signs in one column. A tooltip without named lines keeps the text.
local COIN_SIZE, DIGIT_GAP, COLUMN_GAP = 12, 2, 5
local layers = setmetatable({}, { __mode = "k" })
local function Layer(tt)
    local layer = layers[tt]
    if layer then return layer end
    if not (tt.GetName and tt:GetName() and CreateFrame) then return nil end
    layer = CreateFrame("Frame", nil, tt)
    layer:SetAllPoints(tt)
    layer:SetFrameLevel((tt.GetFrameLevel and tt:GetFrameLevel() or 0) + 2)
    layer.texts, layer.coins, layer.hidden = {}, {}, {}
    layer.measure = layer:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    layer.measure:Hide()
    function layer:Reset()
        for _, f in ipairs(self.texts) do f:Hide() end
        for _, t in ipairs(self.coins) do t:Hide() end
        for right in pairs(self.hidden) do right:SetAlpha(1) end
        self.hidden, self.nText, self.nCoin = {}, 0, 0
    end
    function layer:Text()
        self.nText = self.nText + 1
        local f = self.texts[self.nText]
        if not f then
            f = self:CreateFontString(nil, "OVERLAY", "GameTooltipText")
            f:SetJustifyH("RIGHT")
            self.texts[self.nText] = f
        end
        return f
    end
    function layer:Coin()
        self.nCoin = self.nCoin + 1
        local t = self.coins[self.nCoin]
        if not t then
            t = self:CreateTexture(nil, "OVERLAY")
            t:SetSize(COIN_SIZE, COIN_SIZE)
            self.coins[self.nCoin] = t
        end
        return t
    end
    layer:Reset()
    if tt.HasScript and tt:HasScript("OnTooltipCleared") then tt:HookScript("OnTooltipCleared", function() layer:Reset() end) end
    layers[tt] = layer
    return layer
end

-- Lays one group of amounts (the title's, or all the others together) in shared columns
local function PlaceGroup(tt, layer, group, cfg)
    if #group == 0 then return end
    local name = tt:GetName()
    local font, size, flags = _G[name .. "TextRight" .. group[1].line]:GetFont()
    if not font then return end
    local measure = layer.measure
    measure:SetFont(font, size, flags)
    local function Width(text) measure:SetText(text) return measure:GetStringWidth() or 0 end
    local widest, signed = { gold = 0, silver = 0, copper = 0 }, false
    for _, e in ipairs(group) do
        e.parts = Parts(math.abs(e.copper), cfg)
        for _, p in ipairs(e.parts) do widest[p.kind] = math.max(widest[p.kind], Width(p.n)) end
        signed = signed or e.signed
    end
    -- the columns, from the right edge of the line
    local at, x = {}, 0
    for _, kind in ipairs({ "copper", "silver", "gold" }) do
        if widest[kind] > 0 then
            at[kind] = { coin = x, digits = x + COIN_SIZE + DIGIT_GAP }
            x = x + COIN_SIZE + DIGIT_GAP + widest[kind] + COLUMN_GAP
        end
    end
    local signAt = x
    local total = signed and (x + math.max(Width("+"), Width("-"))) or (x - COLUMN_GAP)
    local zero = math.max(1, Width("0"))
    for _, e in ipairs(group) do
        local right = _G[name .. "TextRight" .. e.line]
        right:SetText(string.rep("0", math.ceil(total / zero))) -- (the room; hidden under the drawing)
        right:SetAlpha(0)
        layer.hidden[right] = true
        for _, p in ipairs(e.parts) do
            local digits = layer:Text()
            digits:SetFont(font, size, flags)
            digits:SetText(p.n)
            digits:SetTextColor(1, 1, 1)
            digits:ClearAllPoints()
            digits:SetPoint("RIGHT", right, "RIGHT", -at[p.kind].digits, 0)
            digits:Show()
            local coin = layer:Coin()
            coin.kind, coin.x = p.kind, at[p.kind].coin -- (read by the mock)
            coin:SetTexture(ICON[p.kind])
            coin:ClearAllPoints()
            coin:SetPoint("RIGHT", right, "RIGHT", -at[p.kind].coin, 0)
            coin:Show()
        end
        if e.signed then
            local sign = layer:Text()
            local c = SignColor(e.copper, cfg)
            sign:SetFont(font, size, flags)
            sign:SetText(e.copper >= 0 and "+" or "-")
            sign:SetTextColor(c.r or 1, c.g or 1, c.b or 1)
            sign:ClearAllPoints()
            sign:SetPoint("RIGHT", right, "RIGHT", -signAt, 0)
            sign:Show()
        end
    end
end

-- The amounts of this tooltip, collected line by line, then placed in one go
local function PlaceCoins(tt, entries, cfg)
    local layer = Layer(tt)
    if not layer then return end
    local name = tt:GetName()
    local title, others = {}, {}
    for _, e in ipairs(entries) do
        local right = _G[name .. "TextRight" .. e.line]
        if right and right.GetFont then
            table.insert(e.line == 1 and title or others, e)
        end
    end
    PlaceGroup(tt, layer, title, cfg)
    PlaceGroup(tt, layer, others, cfg)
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

-- The amounts of the tooltip being built, for Tessera to place their coins (nil with letters)
local current
local function MoneyLine(tt, left, copper, signed, cfg, r, g, b)
    tt:AddDoubleLine(left, signed and Signed(copper, cfg) or Amount(copper, cfg), r or 1, g or 1, b or 1, 1, 1, 1)
    if current then current[#current + 1] = { line = tt:NumLines(), copper = copper, signed = signed } end
end

-- The money on the title line, on its right; a tooltip with no such line gets a line of its own
local function PocketOnTitle(tt, money, cfg)
    local name = tt.GetName and tt:GetName()
    local right = name and _G[name .. "TextRight1"]
    if right and right.SetText and tt:NumLines() >= 1 then
        right:SetText(Amount(money, cfg))
        right:SetTextColor(1, 1, 1)
        right:Show()
        if current then current[#current + 1] = { line = 1, copper = money } end
    else
        MoneyLine(tt, L.TT_POCKET, money, false, cfg, 1, 0.82, 0)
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
        MoneyLine(tt, ns.BlockTools.Masked(ns.ShortCharName(c.name), "alts"), c.money, false, cfg, r, g, b)
    end
    MoneyLine(tt, L.TT_TOTAL, total, false, cfg, 1, 0.82, 0)
    tt:AddLine(L.GOLD_FORGET_HINT, 0.6, 0.6, 0.6)
end

function ns.GoldTooltip(tt, cfg)
    if ns:IsStreamer("gold") then
        tt:AddLine(L.STREAMER_TOOLTIP, 0.8, 0.8, 0.8, true)
        return
    end
    if layers[tt] then layers[tt]:Reset() end
    current = not (cfg and cfg.goldTipCoins == "letters") and {} or nil
    local money = GetMoney() or 0
    if On(cfg, "goldTipHeader") then PocketOnTitle(tt, money, cfg) end

    local earned = money - (ns.sessionMoney or money)
    if On(cfg, "goldTipSession") then MoneyLine(tt, L.TT_SESSION, earned, true, cfg) end
    local hours = (GetTime() - (ns.BlockTools.session.gainStart or GetTime())) / 3600
    if On(cfg, "goldTipHour") and hours >= 0.1 and earned ~= 0 then
        MoneyLine(tt, L.TT_GOLD_HOUR, math.floor(earned / hours), true, cfg)
    end

    if On(cfg, "goldTipHistory") then
        local list = LastDays(cfg)
        if #list > 0 then
            Heading(tt, L.TT_GOLD_HISTORY)
            if On(cfg, "goldTipPeriod") then
                local sum = 0
                for _, d in ipairs(list) do sum = sum + d.net end
                MoneyLine(tt, L.TT_GOLD_PERIOD, sum, true, cfg)
            end
            if On(cfg, "goldTipBars") and #list > 1 then AddBars(tt, list, cfg) end
            if On(cfg, "goldTipDays") then
                for _, d in ipairs(list) do MoneyLine(tt, DayLabel(d.day), d.net, true, cfg) end
            end
        end
    end

    if On(cfg, "goldTipChars") then Characters(tt, cfg) end
    if current then PlaceCoins(tt, current, cfg) end
    current = nil
end

-- (for the mock: the amount text without a tooltip, and the bars a tooltip shows)
ns.GoldTooltipAmount = Amount
ns.GoldTooltipBars = function(tt) return holders[tt] end
ns.GoldTooltipCoins = function(tt) return layers[tt] end
