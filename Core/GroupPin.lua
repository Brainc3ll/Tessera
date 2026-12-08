local _, ns = ...

---------------------------------------------------------------------------
-- Group anchor (2.2.0): a group keeps one of its points where the player put it
---------------------------------------------------------------------------
-- A group's position is saved from its first block (the head); the other blocks follow
-- it. When a block grows, or a block hidden when empty shows up, the group grew to the
-- right (or down), so a bar centered by hand left the center. With an anchor, the root
-- of the group keeps a point of the whole group: horizontally left, center or right
-- (cfg.pinH), vertically top, middle or bottom (cfg.pinV); nine points in all, like the
-- corners, the middles of the sides and the center. That point's place on the screen is
-- saved (cfg.pinAt, from the nearest third of the screen, like a saved position) when
-- the player drops, nudges or sticks the group, or picks the anchor; after each layout
-- pass the group moves back so the point is there again. No anchor (nil) is the old
-- behaviour: the group grows away from its head.

local HFRACTION = { left = 0, center = 0.5, right = 1 }
local VFRACTION = { bottom = 0, middle = 0.5, top = 1 }

ns.PIN_H = { "left", "center", "right" }
ns.PIN_V = { "top", "middle", "bottom" }
ns.PIN_HSET = { left = true, center = true, right = true }

-- The nine points, row by row from the top; each has its name text (PIN_POINT_*)
ns.PIN_POINTS = {
    { h = "left", v = "top", name = "PIN_POINT_TOPLEFT" },
    { h = "center", v = "top", name = "PIN_POINT_TOP" },
    { h = "right", v = "top", name = "PIN_POINT_TOPRIGHT" },
    { h = "left", v = "middle", name = "PIN_POINT_LEFT" },
    { h = "center", v = "middle", name = "PIN_POINT_CENTER" },
    { h = "right", v = "middle", name = "PIN_POINT_RIGHT" },
    { h = "left", v = "bottom", name = "PIN_POINT_BOTTOMLEFT" },
    { h = "center", v = "bottom", name = "PIN_POINT_BOTTOM" },
    { h = "right", v = "bottom", name = "PIN_POINT_BOTTOMRIGHT" },
}

-- Index of a point in ns.PIN_POINTS (no anchor = top left, as before)
function ns.PinPointIndex(h, v)
    h, v = h or "left", v or "top"
    for i, p in ipairs(ns.PIN_POINTS) do
        if p.h == h and p.v == v then return i end
    end
    return 1
end

-- Leaves a block out of its group's anchor (or puts it back); the anchor is saved again where it
-- is, so nothing moves when the box is ticked
function ns:SetPinIgnore(key, on)
    local cfg = self.db.blocks[key]
    if not cfg then return end
    cfg.pinIgnore = on and true or nil
    self:RecordPin(self:GetRoot(key))
end
ns.PIN_VSET = { top = true, middle = true, bottom = true }

function ns:HasGroupAnchor(cfg)
    return cfg ~= nil and (cfg.pinH ~= nil or cfg.pinV ~= nil)
end

-- Rectangle (UIParent units) of the visible blocks of a group: a block hidden when empty
-- takes no room, even when it is the group's first block. A block the player left out of
-- the anchor (cfg.pinIgnore: "This block does not move the group") does not count either: a
-- block at the end of a centered bar shows up without moving the rest.
function ns:VisibleGroupRect(rootKey)
    local l, b, r, t
    for key in pairs(self:GetSubtree(rootKey)) do
        local f, c = self.frames[key], self.db.blocks[key]
        if f and f:IsShown() and not (c and c.pinIgnore) then
            local fl, fb, fr, ft = self:GetRectUI(f)
            if fl then
                l, b = math.min(l or fl, fl), math.min(b or fb, fb)
                r, t = math.max(r or fr, fr), math.max(t or ft, ft)
            end
        end
    end
    return l, b, r, t
end

-- The anchor point of a rectangle (left / center / right, top / middle / bottom)
local function PinPoint(l, b, r, t, cfg)
    return l + (r - l) * HFRACTION[cfg.pinH or "left"], b + (t - b) * VFRACTION[cfg.pinV or "top"]
end

local function Round2(v) return math.floor(v * 100 + 0.5) / 100 end

-- A screen point saved from the nearest third of the screen (it stays at the same place
-- on another resolution, like the saved positions)
local function ToScreen(x, y)
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local h = x < W / 3 and "LEFT" or (x > W * 2 / 3 and "RIGHT" or "CENTER")
    local v = y < H / 3 and "BOTTOM" or (y > H * 2 / 3 and "TOP" or "MIDDLE")
    local ox = (h == "LEFT" and 0) or (h == "RIGHT" and W) or W / 2
    local oy = (v == "BOTTOM" and 0) or (v == "TOP" and H) or H / 2
    return { h = h, v = v, x = Round2(x - ox), y = Round2(y - oy) }
end

local function FromScreen(p)
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local ox = (p.h == "LEFT" and 0) or (p.h == "RIGHT" and W) or W / 2
    local oy = (p.v == "BOTTOM" and 0) or (p.v == "TOP" and H) or H / 2
    return ox + (p.x or 0), oy + (p.y or 0)
end

-- Saves where the group's anchor point is now (after a drop, a nudge, a stick, or when
-- the player picks the anchor)
function ns:RecordPin(rootKey)
    local cfg = self.db.blocks[rootKey]
    if not self:HasGroupAnchor(cfg) then return end
    local l, b, r, t = self:VisibleGroupRect(rootKey)
    if not l then return end
    cfg.pinAt = ToScreen(PinPoint(l, b, r, t, cfg))
end

-- The same before the group moves by (dx, dy): the point is taken from the group as it is
-- now, moved by that much. Sticking to an edge redraws every block, and the blocks are
-- briefly at their smallest size: an anchor saved then was off (8/12: the centered bottom
-- bar went 124 px to the right after "Stick, stays centered").
function ns:RecordPinMoved(rootKey, dx, dy)
    local cfg = self.db.blocks[rootKey]
    if not self:HasGroupAnchor(cfg) then return end
    local l, b, r, t = self:VisibleGroupRect(rootKey)
    if not l then return end
    cfg.pinAt = ToScreen(PinPoint(l + dx, b + dy, r + dx, t + dy, cfg))
end

-- Sets a group's anchor (nil = as before: no correction); the point is saved where it is now
function ns:SetGroupPin(key, pinH, pinV)
    local rootKey = self:GetRoot(key)
    local cfg = self.db.blocks[rootKey]
    if not cfg then return end
    cfg.pinH, cfg.pinV, cfg.pinAt = pinH, pinV, nil
    self:RecordPin(rootKey)
    self:UpdatePinMarkers()
end

-- After a layout pass: each anchored group moves so its anchor point is back where it was
-- saved. Along a screen edge it is stuck to, a group does not move (the edge holds it).
function ns:PinGroups()
    if self.dragging then return end
    for key, cfg in pairs(self.db.blocks) do
        local f = self.frames[key]
        if f and cfg.point and self:HasGroupAnchor(cfg) and not cfg.anchor and not cfg.stretch
            and not self:GetDockTarget(key) then
            local l, b, r, t = self:VisibleGroupRect(key)
            if l then
                if not cfg.pinAt then
                    cfg.pinAt = ToScreen(PinPoint(l, b, r, t, cfg))
                else
                    local tx, ty = FromScreen(cfg.pinAt)
                    local ax, ay = PinPoint(l, b, r, t, cfg)
                    local dx = cfg.pinH and (tx - ax) or 0
                    local dy = cfg.pinV and (ty - ay) or 0
                    local edges = cfg.edges
                    if edges and (edges.LEFT or edges.RIGHT) then dx = 0 end
                    if edges and (edges.TOP or edges.BOTTOM) then dy = 0 end
                    if math.abs(dx) > 0.5 or math.abs(dy) > 0.5 then
                        local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
                        cfg.point[3] = Round2((cfg.point[3] or 0) + dx / k)
                        cfg.point[4] = Round2((cfg.point[4] or 0) + dy / k)
                        f:ClearAllPoints()
                        f:SetPoint(cfg.point[1], UIParent, cfg.point[2], cfg.point[3], cfg.point[4])
                    end
                end
            end
        end
    end
    self:UpdatePinMarkers()
end

-- The anchor moves with the head when another block becomes the group's head
function ns:MovePin(fromKey, toKey)
    local from, to = self.db.blocks[fromKey], self.db.blocks[toKey]
    if not (from and to) or fromKey == toKey or not self:HasGroupAnchor(from) then return end
    to.pinH, to.pinV, to.pinAt = from.pinH, from.pinV, from.pinAt
    from.pinH, from.pinV, from.pinAt = nil, nil, nil
end

-- A small diamond on each anchored group's point while the blocks are unlocked
local markers = {}
function ns:UpdatePinMarkers()
    local show = self.built and not self:IsLocked() and not self.brokerModeActive
    local n = 0
    if show then
        for key, cfg in pairs(self.db.blocks) do
            local f = self.frames[key]
            if f and f:IsShown() and cfg.pinAt and self:HasGroupAnchor(cfg) and not self:GetDockTarget(key) then
                local x, y = FromScreen(cfg.pinAt)
                n = n + 1
                local m = markers[n]
                if not m then
                    m = CreateFrame("Frame", nil, UIParent)
                    m:SetSize(12, 12)
                    m:SetFrameStrata("DIALOG")
                    local outer = m:CreateTexture(nil, "OVERLAY")
                    outer:SetTexture("Interface\\Buttons\\WHITE8X8")
                    outer:SetSize(10, 10)
                    outer:SetPoint("CENTER")
                    outer:SetVertexColor(0, 0, 0, 0.9)
                    local inner = m:CreateTexture(nil, "OVERLAY", nil, 1)
                    inner:SetTexture("Interface\\Buttons\\WHITE8X8")
                    inner:SetSize(6, 6)
                    inner:SetPoint("CENTER")
                    inner:SetVertexColor(1, 0.82, 0, 1)
                    if outer.SetRotation then outer:SetRotation(math.pi / 4) inner:SetRotation(math.pi / 4) end
                    markers[n] = m
                end
                m.key = key
                m:ClearAllPoints()
                m:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
                m:Show()
            end
        end
    end
    for i = n + 1, #markers do markers[i]:Hide() end
end
