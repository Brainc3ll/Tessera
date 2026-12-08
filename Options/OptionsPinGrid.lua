local _, ns = ...
local L = ns.L
local Tools = ns.OptionsTools

-- The group's fixed point (2.2.0): a 3 x 3 grid of diamonds, one per point of the group
-- (corners, middles of the sides, center), and the name of the chosen one next to it. The
-- chosen diamond is filled (a shape, not only a color). Click, or left / right with the
-- keyboard or a gamepad (Step), picks a point.

local CELL, GAP = 20, 6

local function Diamond(parent, size, layer, sub)
    local t = parent:CreateTexture(nil, layer, nil, sub)
    t:SetTexture("Interface\\Buttons\\WHITE8X8")
    t:SetSize(size, size)
    t:SetPoint("CENTER")
    if t.SetRotation then t:SetRotation(math.pi / 4) end
    return t
end

-- getter() -> h, v; setter(h, v)
function Tools.CreatePinGrid(parent, label, getter, setter, isShown, tip)
    local holder = Tools.NewRow(parent)
    local size = CELL * 3 + GAP * 2
    holder:SetHeight(size + 8)
    local text = holder:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("LEFT", 0, 0)
    text:SetWidth(Tools.ROW_CONTROL_X - 10)
    text:SetJustifyH("LEFT")
    text:SetText(label)
    local grid = CreateFrame("Frame", nil, holder)
    grid:SetSize(size, size)
    grid:SetPoint("LEFT", holder, "LEFT", Tools.ROW_CONTROL_X, 0)
    local name = holder:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    name:SetPoint("LEFT", grid, "RIGHT", 14, 0)
    holder.cells = {}
    for i, p in ipairs(ns.PIN_POINTS) do
        local cell = CreateFrame("Button", nil, grid)
        cell:SetSize(CELL, CELL)
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        cell:SetPoint("TOPLEFT", col * (CELL + GAP), -row * (CELL + GAP))
        cell.ring = Diamond(cell, 12, "ARTWORK", 0)
        cell.hole = Diamond(cell, 8, "ARTWORK", 1)
        cell.fill = Diamond(cell, 8, "ARTWORK", 2)
        cell:SetScript("OnClick", function()
            setter(p.h, p.v)
            holder:Refresh()
        end)
        cell:SetScript("OnEnter", function(self) self.ring:SetVertexColor(1, 1, 1, 1) end)
        cell:SetScript("OnLeave", function() holder:Refresh() end)
        Tools.AttachTip(cell, label, tip)
        holder.cells[i] = cell
    end
    Tools.AttachTip(holder, label, tip)
    Tools.RowHover(holder)

    holder.Refresh = function(self)
        local chosen = ns.PinPointIndex(getter())
        local pal = ns.Skin.Palette()
        local gold = pal.title or { 1, 0.82, 0 }
        for i, cell in ipairs(self.cells) do
            local on = i == chosen
            cell.ring:SetVertexColor(on and (gold[1] or 1) or 0.75, on and (gold[2] or 0.82) or 0.75, on and (gold[3] or 0) or 0.75, 1)
            cell.hole:SetVertexColor(0.05, 0.05, 0.05, 1)
            cell.fill:SetShown(on)
            cell.fill:SetVertexColor(gold[1] or 1, gold[2] or 0.82, gold[3] or 0, 1)
        end
        name:SetText(L[ns.PIN_POINTS[chosen].name])
    end
    -- left / right (keyboard or gamepad): the previous or next point
    holder.Step = function(self, dir)
        local i = ns.PinPointIndex(getter()) + dir
        if i < 1 then i = #ns.PIN_POINTS elseif i > #ns.PIN_POINTS then i = 1 end
        setter(ns.PIN_POINTS[i].h, ns.PIN_POINTS[i].v)
        self:Refresh()
    end
    holder.getter = function() return ns.PinPointIndex(getter()) end
    holder.setter = function(i)
        local p = ns.PIN_POINTS[i] or ns.PIN_POINTS[1]
        setter(p.h, p.v)
    end
    holder.layoutHeight = size + 12
    return Tools.Register(Tools.AsSetting(holder, label, tip, "pin"), isShown)
end
