local _, ns = ...
local L = ns.L

-- ========================================================================
-- Placement.lua: helpers around moving blocks and interacting with them
-- ========================================================================
-- What lives here (everything else about positions is in Core.lua and Merge.lua):
--   * Coordinates: blocks can have their own scale, so rectangles are compared in
--     UIParent units (GetRectUI), and saved positions are relative to the nearest
--     screen anchor (a corner, an edge middle or the center), so a layout survives
--     another screen size or aspect ratio (MakeRelativePoint).
--   * Scale: global scale (profile) x group scale (root block), and pixel snapping.
--   * Undo: snapshots of every block's position before each placement action.
--   * Alignment guides drawn while dragging, and snapping to Blizzard frames.
--   * Frozen groups: a group whose blocks cannot be moved, hidden or merged into.
--   * Quick menu (Alt + right-click) and the configurable Shift / middle click actions.
--   * Key bindings (Bindings.xml calls the global functions at the end of this file).

---------------------------------------------------------------------------
-- Coordinates and scale
---------------------------------------------------------------------------

-- Rectangle of a frame in UIParent units (left, bottom, right, top), whatever its scale
function ns:GetRectUI(frame)
    local l, b, r, t = frame:GetLeft(), frame:GetBottom(), frame:GetRight(), frame:GetTop()
    if not (l and b and r and t) then return nil end
    local k = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return l * k, b * k, r * k, t * k
end

-- Ratio between a block's own units and UIParent units (1 = same scale)
local function UnitRatio(frame)
    return frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
end

-- Saved position for a rectangle given in UIParent units: anchored to the nearest
-- screen anchor (thirds of the screen decide which one). `ratio` converts the
-- offsets to the block's own units, which is what SetPoint expects.
-- Returns { point, relativePoint, x, y } (point == relativePoint).
function ns:MakeRelativePoint(l, b, r, t, ratio)
    ratio = ratio or 1
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local cx, cy = (l + r) / 2, (b + t) / 2
    local h = cx < W / 3 and "LEFT" or (cx > W * 2 / 3 and "RIGHT" or "")
    local v = cy > H * 2 / 3 and "TOP" or (cy < H / 3 and "BOTTOM" or "")
    local x = (h == "LEFT" and l) or (h == "RIGHT" and r - W) or (cx - W / 2)
    local y = (v == "TOP" and t - H) or (v == "BOTTOM" and b) or (cy - H / 2)
    local point = (v .. h ~= "") and (v .. h) or "CENTER"
    return { point, point, math.floor(x / ratio + 0.5), math.floor(y / ratio + 0.5) }
end

-- Rectangle (UIParent units) that a saved point gives to a block of size w x h (own units)
function ns:PointToRect(point, w, h, ratio)
    ratio = ratio or 1
    w, h = w * ratio, h * ratio
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local p, rp, x, y = point[1], point[2], (point[3] or 0) * ratio, (point[4] or 0) * ratio
    -- position of the reference point on UIParent
    local function Ref(name)
        local rx = name:find("LEFT") and 0 or (name:find("RIGHT") and W or W / 2)
        local ry = name:find("TOP") and H or (name:find("BOTTOM") and 0 or H / 2)
        return rx, ry
    end
    local ax, ay = Ref(rp)
    ax, ay = ax + x, ay + y
    -- the block's own point sits at (ax, ay)
    local l = p:find("LEFT") and ax or (p:find("RIGHT") and ax - w or ax - w / 2)
    local t = p:find("TOP") and ay or (p:find("BOTTOM") and ay + h or ay + h / 2)
    return l, t - h, l + w, t
end

-- Effective scale of a block: global scale of the profile x scale of its group (root)
function ns:GetBlockScale(key)
    local root = self.db.blocks[self:GetRoot(key)] or self.db.blocks[key]
    return (self.db.scale or 1) * (root and root.scale or 1)
end

-- Rounds a size (in the frame's own units) to whole physical pixels, so thin
-- borders stay sharp at any resolution and UI scale
function ns:PixelSize(value, frame)
    if PixelUtil and PixelUtil.GetNearestPixelSize and frame then
        return PixelUtil.GetNearestPixelSize(value, frame:GetEffectiveScale(), value > 0 and 1 or 0)
    end
    return value
end

-- Changes the global scale (or one group's scale) while keeping every block where
-- it is on screen: saved offsets are in the block's own units, so they are
-- converted from the old scale to the new one
local function RescaleOffsets(cfg, old, new)
    if cfg.point and cfg.point[3] then
        cfg.point[3] = math.floor(cfg.point[3] * old / new + 0.5)
        cfg.point[4] = math.floor(cfg.point[4] * old / new + 0.5)
    end
end

function ns:SetGlobalScale(value)
    local old = self.db.scale or 1
    if math.abs(old - value) < 0.001 then return end
    self:ClearUndo() -- saved positions change units: older undo steps would be wrong
    for _, cfg in pairs(self.db.blocks) do
        if not cfg.dock then RescaleOffsets(cfg, old, value) end
    end
    self.db.scale = value
    self:RefreshAllBlocks()
end

function ns:SetGroupScale(key, value)
    local rootKey = self:GetRoot(key)
    local root = self.db.blocks[rootKey]
    if not root then return end
    local old = root.scale or 1
    if math.abs(old - value) < 0.001 then return end
    self:ClearUndo() -- saved positions change units: older undo steps would be wrong
    RescaleOffsets(root, old, value)
    root.scale = value
    for k in pairs(self:GetSubtree(rootKey)) do self:ApplyStyle(k) end
end

-- One-time conversion of positions saved by older versions (relative to the
-- bottom-left corner) to the nearest screen anchor
function ns:MigratePositions()
    for key, cfg in pairs(self.db.blocks) do
        local f = self.frames[key]
        if cfg.point and cfg.point[2] == "BOTTOMLEFT" and cfg.point[1] == "TOPLEFT"
            and not cfg.dock and not cfg.anchor and f and f:IsShown() then
            local l, b, r, t = self:GetRectUI(f)
            if l then cfg.point = self:MakeRelativePoint(l, b, r, t, UnitRatio(f)) end
        end
    end
end

-- Anchors every block again: roots first, then their docked blocks outward.
-- Clearing all anchors first avoids WoW's "anchor to a region dependent on it"
-- error when docking relations were changed (undo, profile change...).
function ns:ReanchorAll()
    for _, f in pairs(self.frames) do
        f:ClearAllPoints()
        f.seamKey = nil -- every border join is drawn again (no piece of an older shape left)
    end
    local done, queue = {}, {}
    for key in pairs(self.db.blocks) do
        if not self:GetDockTarget(key) then table.insert(queue, key) end
    end
    while #queue > 0 do
        local key = table.remove(queue, 1)
        if not done[key] then
            done[key] = true
            self:ApplyStyle(key)
            for k in pairs(self.db.blocks) do
                if not done[k] and self:GetDockTarget(k) == key then table.insert(queue, k) end
            end
        end
    end
    -- anything left (should not happen): anchored on its own
    for key in pairs(self.db.blocks) do
        if not done[key] then self:ApplyStyle(key) end
    end
end

---------------------------------------------------------------------------
-- Undo (placement mode)
---------------------------------------------------------------------------
local UNDO_LIMIT = 30
-- (scale and frozen live on a group's head block: merging, detaching or replacing it moves them)
-- (2.3) with the group anchor (GroupPin.lua): Ctrl + Z puts the anchor back with the place,
-- or the group would be moved back to the anchor saved by the move it undoes
local POSITION_FIELDS = { "point", "dock", "anchor", "enabled", "edges", "stretch", "look", "scale", "frozen",
    "pinH", "pinV", "pinAt", "pinIgnore" }
ns.POSITION_FIELDS = POSITION_FIELDS -- (Themes.lua: trying a style keeps the blocks where they are)

-- Same value, table contents included (the copies in undo steps are compared with the live settings)
local function SameValue(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        if not SameValue(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

-- A step keeps the copy made by the step before when the value did not change since: 30 steps then
-- cost what changed, not 30 full copies of every block. Steps are never modified once made (Undo copies
-- them again when it puts a value back), so sharing a copy between steps is safe.
local function KeepOrCopy(previous, value)
    if value == nil then return nil end
    if previous ~= nil and SameValue(previous, value) then return previous end
    return ns.DeepCopy(value)
end

-- Remembers the position of every block, before a move / merge / detach / hide
-- withStyle: also the look of every block (STYLE_KEYS), before "Copy style"
function ns:PushUndo(withStyle)
    self.undoStack = self.undoStack or {}
    local last = self.undoStack[#self.undoStack]
    local snap = {}
    for key, cfg in pairs(self.db.blocks) do
        local before = last and last[key]
        local s = {}
        local shared = before ~= nil -- every part of the block is the one the step before kept
        for _, field in ipairs(POSITION_FIELDS) do
            s[field] = KeepOrCopy(before and before[field], cfg[field])
            if before and s[field] ~= before[field] then shared = false end
        end
        if withStyle then
            local styleBefore = before and before.style
            s.style = {}
            local sameStyle = styleBefore ~= nil
            for _, field in ipairs(ns.STYLE_KEYS) do
                s.style[field] = KeepOrCopy(styleBefore and styleBefore[field], cfg[field])
                if styleBefore and s.style[field] ~= styleBefore[field] then sameStyle = false end
            end
            if sameStyle then s.style = styleBefore else shared = false end
        elseif before and before.style then
            shared = false
        end
        -- a spacer may be deleted (replaced by a block): keep all of it
        if ns.IsSpacerKey(key) then
            s.spacer = KeepOrCopy(before and before.spacer, cfg)
            if not before or s.spacer ~= before.spacer then shared = false end
        elseif before and before.spacer then
            shared = false
        end
        snap[key] = shared and before or s
    end
    table.insert(self.undoStack, snap)
    if #self.undoStack > UNDO_LIMIT then table.remove(self.undoStack, 1) end
    if self.UpdateUndoButton then self:UpdateUndoButton() end
end

function ns:CanUndo()
    return self.undoStack ~= nil and #self.undoStack > 0
end

-- Puts every block back where it was before the last placement action
function ns:Undo()
    if not self:CanUndo() then return end
    local snap = table.remove(self.undoStack)
    local revived = false
    for key, s in pairs(snap) do
        local cfg = self.db.blocks[key]
        if not cfg and s.spacer then -- a spacer deleted since comes back
            self.db.blocks[key] = self.DeepCopy(s.spacer)
            revived = true
        elseif cfg then
            for _, field in ipairs(POSITION_FIELDS) do cfg[field] = self.DeepCopy(s[field]) end
            if s.style then
                for _, field in ipairs(ns.STYLE_KEYS) do cfg[field] = self.DeepCopy(s.style[field]) end
                revived = true -- every block is drawn again with its old look
            end
        end
    end
    -- spacers added since (a bar stretched over the screen width) go away
    for key in pairs(self.db.blocks) do
        if not snap[key] and ns.IsSpacerKey(key) then
            self.db.blocks[key] = nil
            if self.frames[key] then self.frames[key]:Hide() end
        end
    end
    if revived then self:RefreshAllBlocks() end
    self:ReanchorAll()
    if self.UpdateUndoButton then self:UpdateUndoButton() end
    if self.RefreshOptions then self:RefreshOptions() end
end

function ns:ClearUndo()
    -- placing to the pixel can no longer go back to its start (Escape then just stops)
    if self.nudge then self.nudge.snap = false end
    self.undoStack = {}
    if self.UpdateUndoButton then self:UpdateUndoButton() end
end

---------------------------------------------------------------------------
-- Placing to the pixel ("Place" button of the Blocks tab, 1.3)
---------------------------------------------------------------------------
-- A block inside a bar has no position of its own: the head of its group holds the
-- saved point, so the arrows move the whole group. A "pixel" is a real screen pixel,
-- not an interface unit: one step can be less than one unit of the block, so the saved
-- offsets may keep decimals (rounded to a thousandth; numbers older versions read too).

-- Size of one real screen pixel in UIParent units (1 when the game cannot say)
function ns:PixelInUI()
    local h = GetPhysicalScreenSize and select(2, GetPhysicalScreenSize())
    local s = UIParent:GetEffectiveScale()
    if not (h and h > 0 and s and s > 0) then return 1 end
    return 768 / (h * s)
end

local function Round3(v)
    return math.floor(v * 1000 + 0.5) / 1000
end

-- Rectangle (UIParent units) around the shown blocks of a set
local function SetRect(self, set)
    local gl, gb, gr, gt
    for k in pairs(set) do
        local o = self.frames[k]
        if o and o:IsShown() then
            local l, b, r, t = self:GetRectUI(o)
            if l and b and r and t then
                gl, gb = math.min(gl or l, l), math.min(gb or b, b)
                gr, gt = math.max(gr or r, r), math.max(gt or t, t)
            end
        end
    end
    return gl, gb, gr, gt
end

-- Can the group of this block be placed to the pixel? (shown, not frozen)
function ns:CanNudge(key)
    if not (key and self.db and self.db.blocks[key]) then return false end
    if self.brokerModeActive or self.db.unlockedByEditMode then return false end
    local root = self:GetRoot(key)
    if self:IsFrozen(root) then return false end
    local f = self.frames[root]
    return f and f:IsShown() and f:GetLeft() ~= nil or false
end

-- Bottom-left corner of the group of `key`, in real pixels from the bottom-left corner
-- of the screen (nil when the group is not on screen)
function ns:GetNudgePosition(key)
    if not (key and self.db.blocks[key]) then return end
    local l, b = SetRect(self, self:GetSubtree(self:GetRoot(key)))
    if not l then return end
    local px = self:PixelInUI()
    return math.floor(l / px + 0.5), math.floor(b / px + 0.5)
end

-- The group's head gets a plain saved point (as a mouse drag does): no longer tied to
-- the default layout. A group stuck to a screen edge stays stuck (2.2.0: placing to the
-- pixel unstuck the bottom bar); it moves along that edge only (see SetNudgePosition).
-- A bar stretched over the screen width is set free (it cannot move along its edge).
local function FreeGroup(self, rootKey)
    local cfg, f = self.db.blocks[rootKey], self.frames[rootKey]
    local tied = not cfg.point
    for key in pairs(self:GetSubtree(rootKey)) do
        local c = self.db.blocks[key]
        if c and (c.anchor or c.stretch) then tied = true end
    end
    if not tied then return end
    local l, b, r, t = self:GetRectUI(f)
    if not l then return end
    for key in pairs(self:GetSubtree(rootKey)) do
        local c = self.db.blocks[key]
        if c then c.anchor, c.edges, c.stretch = nil, nil, nil end
    end
    cfg.point = self:MakeRelativePoint(l, b, r, t, UnitRatio(f))
    self:ApplyStyle(rootKey)
    -- something changed even if the step itself is blocked at the screen edge: Enter
    -- must keep the undo step
    if self.nudge then self.nudge.moved = true end
end

-- Moves the group of `key` so its bottom-left corner sits at (x, y) real pixels.
-- The whole group (and any row hanging from it) stays on the screen.
-- Returns true when it moved.
function ns:SetNudgePosition(key, x, y)
    if not (key and self.db.blocks[key]) or self:IsLocked() or InCombatLockdown()
        or not self:CanNudge(key) then return false end
    local rootKey = self:GetRoot(key)
    local f, cfg = self.frames[rootKey], self.db.blocks[rootKey]
    FreeGroup(self, rootKey)
    if not cfg.point then return false end
    local l, b = SetRect(self, self:GetSubtree(rootKey))
    local al, ab, ar, at = SetRect(self, self:GetDragSet(rootKey))
    if not (l and al) then return false end
    local px = self:PixelInUI()
    local dx, dy = x * px - l, y * px - b
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    dx = math.max(-al, math.min(W - ar, dx))
    dy = math.max(-ab, math.min(H - at, dy))
    -- stuck to a screen edge: it slides along that edge only (even when a row hanging
    -- from it reaches past the edge)
    local edges = cfg.edges
    if edges and (edges.LEFT or edges.RIGHT) then dx = 0 end
    if edges and (edges.TOP or edges.BOTTOM) then dy = 0 end
    if math.abs(dx) < px / 4 and math.abs(dy) < px / 4 then return false end
    local ratio = UnitRatio(f)
    -- an anchored group keeps its point at the new place (saved before the head is redrawn)
    self:RecordPinMoved(rootKey, dx, dy)
    cfg.point[3] = Round3((cfg.point[3] or 0) + dx / ratio)
    cfg.point[4] = Round3((cfg.point[4] or 0) + dy / ratio)
    self:ApplyStyle(rootKey)
    self:RequestLayout()
    if self.nudge then self.nudge.moved = true end
    return true
end

-- Moves the group of `key` by (dx, dy) real pixels
function ns:NudgeBy(key, dx, dy)
    local x, y = self:GetNudgePosition(key)
    if not x then return false end
    return self:SetNudgePosition(key, x + dx, y + dy)
end

-- Starts placing the group of `key` to the pixel: blocks unlocked for the while (locked
-- again at the end if they were), the options window folded to its bar, the banner
-- switched to its pad. One undo step for the whole placement.
-- pick: with no block to start from (banner button), the player clicks the block to place
function ns:StartNudge(key, pick)
    if InCombatLockdown() then return false end
    if not self:CanNudge(key) then
        if not pick then return false end
        key = nil
    end
    if self.nudge then self:FinishNudge(true) end
    self:PushUndo()
    local panel = _G["TesseraOptions"]
    self.nudge = { key = key, wasLocked = self.db.locked and true or false,
        snap = self.undoStack[#self.undoStack], fromWindow = panel and panel:IsShown() and true or false }
    if self.db.locked then self:SetLocked(false, true) end
    if self.SetOptionsFolded then self:SetOptionsFolded(true) end
    self:UpdatePlacementBanner()
    return true
end

-- Ends the placement. keep: Enter / ✓ (the move stays, Ctrl + Z still undoes it);
-- otherwise Escape: back to where the group was when it started.
function ns:FinishNudge(keep)
    local n = self.nudge
    if not n then return end
    self.nudge = nil
    local stack = self.undoStack or {}
    local at
    for i = #stack, 1, -1 do
        if stack[i] == n.snap then at = i break end
    end
    if keep then
        -- nothing moved: no empty undo step left behind
        if not n.moved and at == #stack and at then table.remove(stack) end
    elseif at then
        while self:CanUndo() and #self.undoStack >= at do self:Undo() end
    elseif n.snap ~= false then
        -- more than UNDO_LIMIT drags since the start: back to the oldest kept step
        while self:CanUndo() do self:Undo() end
    end
    if self.UpdateUndoButton then self:UpdateUndoButton() end
    if n.wasLocked and not self.db.locked then self:SetLocked(true, true) end
    self:UpdatePlacementBanner()
    -- the options window comes back only if placing started from it
    local panel = _G["TesseraOptions"]
    if panel and self.SetOptionsFolded and n.fromWindow then
        if not panel:IsShown() then panel:Show() end
        self:SetOptionsFolded(false)
        if self.RefreshOptions then self:RefreshOptions() end
    end
end

-- A click on another block while placing: that block's group is placed from now on
-- (the options window shows it when it comes back)
function ns:SetNudgeTarget(key)
    if not (self.nudge and self:CanNudge(key)) then return false end
    self.nudge.key = key
    if self.SetOptionsSelection then self:SetOptionsSelection(key) end
    if self.banner and self.banner.pad and self.banner.pad:IsShown() then self.banner.pad:Refresh() end
    return true
end

---------------------------------------------------------------------------
-- Snapping targets: other blocks, and optionally some Blizzard frames
---------------------------------------------------------------------------
local BLIZZARD_FRAMES = {
    "Minimap", "MinimapCluster", "ChatFrame1", "MainMenuBar", "MainActionBar",
    "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarRight", "MultiBarLeft",
    "PlayerFrame", "TargetFrame",
}

-- Visible frames blocks snap to: BLIZZARD_FRAMES plus the frames of known
-- interface addons marked snap (ns.KNOWN_UI_FRAMES)
function ns:SnapFrames()
    local list = {}
    local function Add(frame)
        if frame and frame.IsVisible and frame:IsVisible() and frame.GetLeft then table.insert(list, frame) end
    end
    for _, name in ipairs(BLIZZARD_FRAMES) do Add(_G[name]) end
    self:ForEachKnownUIFrame(function(f, info) if info.snap then Add(f) end end)
    return list
end

-- Rectangles (UIParent units) of the frames of SnapFrames (action bars, minimap,
-- chat...), whatever the snapping option
function ns:GetBlizzardRects()
    local rects = {}
    for _, frame in ipairs(self:SnapFrames()) do
        local l, b, r, t = self:GetRectUI(frame)
        if l and r - l > 1 and t - b > 1 then table.insert(rects, { l, b, r, t }) end
    end
    return rects
end

-- Rectangles (UIParent units) a moved group can snap to; `exclude` = the moved group
function ns:GetSnapRects(exclude)
    local rects = {}
    for key, other in pairs(self.frames) do
        if not exclude[key] and self.db.blocks[key] and other:IsShown() then
            local l, b, r, t = self:GetRectUI(other)
            if l then table.insert(rects, { l, b, r, t }) end
        end
    end
    if self.db.snapBlizzard then
        for _, frame in ipairs(self:SnapFrames()) do
            local l, b, r, t = self:GetRectUI(frame)
            if l and r - l > 1 and t - b > 1 then table.insert(rects, { l, b, r, t, blizzard = true }) end
        end
    end
    return rects
end

---------------------------------------------------------------------------
-- Alignment guides while dragging
---------------------------------------------------------------------------
local guide

local function GuideLine(parent)
    local line = parent:CreateTexture(nil, "OVERLAY")
    line:SetColorTexture(1, 0.82, 0, 0.7)
    line:Hide()
    return line
end

-- Called by BeginDrag: remembers the moved group's blocks relative to the moved
-- frame, and the rectangles it could align with
function ns:StartGuides(mover)
    if not (self.db.snap or (self.db.merge and self.db.dropMerge ~= false)) then return end
    if not guide then
        guide = CreateFrame("Frame", nil, UIParent)
        guide:SetAllPoints()
        guide:SetFrameStrata("TOOLTIP")
        guide.v = GuideLine(guide)
        guide.h = GuideLine(guide)
    end
    local exclude = self:GetDragSet(mover.key)
    local ml, _, _, mt = self:GetRectUI(mover)
    if not ml then return end
    local members = {}
    for key in pairs(exclude) do
        local f = self.frames[key]
        if f and f:IsShown() then
            local l, b, r, t = self:GetRectUI(f)
            if l then table.insert(members, { l - ml, b - mt, r - ml, t - mt }) end
        end
    end
    -- the group's outer rectangle: the only thing that lines up (as when dropping)
    local box
    for _, m in ipairs(members) do
        if not box then box = { m[1], m[2], m[3], m[4] } else
            box[1], box[2] = math.min(box[1], m[1]), math.min(box[2], m[2])
            box[3], box[4] = math.max(box[3], m[3]), math.max(box[4], m[4])
        end
    end
    members = box and { box } or {}
    guide.mover, guide.members, guide.rects = mover, members, self:GetSnapRects(exclude)
    guide:SetScript("OnUpdate", function() ns:UpdateGuides() end)
    guide:Show()
end

-- Shows one vertical and one horizontal line where an edge of the moved group
-- lines up (within snapping distance) with an edge of another block
function ns:UpdateGuides()
    if not guide or not self.dragging then return self:StopGuides() end
    local ml, _, _, mt = self:GetRectUI(guide.mover)
    if not ml then return end
    local SNAP = 10
    local bestX, bestY, gx, gy = SNAP + 1, SNAP + 1, nil, nil
    for _, m in ipairs(guide.members) do
        local l, b, r, t = ml + m[1], mt + m[2], ml + m[3], mt + m[4]
        -- (every frame while dragging: no table built here, only comparisons)
        for _, o in ipairs(guide.rects) do
            for xi = 1, 3, 2 do
                local x = o[xi]
                local d = math.abs(l - x)
                if d < bestX then bestX, gx = d, x end
                d = math.abs(r - x)
                if d < bestX then bestX, gx = d, x end
            end
            for yi = 2, 4, 2 do
                local y = o[yi]
                local d = math.abs(b - y)
                if d < bestY then bestY, gy = d, y end
                d = math.abs(t - y)
                if d < bestY then bestY, gy = d, y end
            end
        end
    end
    local s = UIParent:GetEffectiveScale() / guide:GetEffectiveScale()
    guide.v:SetShown(gx ~= nil)
    if gx then
        guide.v:ClearAllPoints()
        guide.v:SetPoint("TOPLEFT", UIParent, "TOPLEFT", gx * s, 0)
        guide.v:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", gx * s, 0)
        guide.v:SetWidth(1)
    end
    guide.h:SetShown(gy ~= nil)
    if gy then
        guide.h:ClearAllPoints()
        guide.h:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, gy * s)
        guide.h:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, gy * s)
        guide.h:SetHeight(1)
    end
end

function ns:StopGuides()
    if not guide then return end
    guide:SetScript("OnUpdate", nil)
    guide.v:Hide()
    guide.h:Hide()
    guide:Hide()
end

---------------------------------------------------------------------------
-- Frozen groups
---------------------------------------------------------------------------
-- The flag lives on the group's root block: frozen blocks cannot be dragged,
-- detached or hidden with Ctrl + click, and other blocks cannot merge into them.
function ns:IsFrozen(key)
    local root = self.db.blocks[self:GetRoot(key)]
    return root and root.frozen and true or false
end

function ns:SetFrozen(key, frozen)
    local root = self.db.blocks[self:GetRoot(key)]
    if not root then return end
    root.frozen = frozen or nil
    for k in pairs(self:GetSubtree(self:GetRoot(key))) do
        if self.frames[k] then self:ApplyLock(self.frames[k]) end
    end
end

---------------------------------------------------------------------------
-- Click actions (Shift + click, middle click) and the quick menu
---------------------------------------------------------------------------
-- Plain text of a block, for pasting in the chat. shownText (optional) replaces the
-- block's current text, e.g. the text published to a DataBroker addon (Broker.lua);
-- the block's name is then always put in front.
function ns:GetChatText(key, shownText)
    local mod, cfg, f = self:GetModule(key), self.db.blocks[key], self.frames[key]
    if mod and mod.chatText then
        local ok, text = pcall(mod.chatText, cfg)
        if ok and text then return text end
    end
    local text = shownText or (f and f.lastText) or ""
    -- strip textures, atlases, colors and links
    text = text:gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn.-:", "")
    text = text:gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1")
    text = strtrim(text)
    if shownText or not (cfg and cfg.showLabel) then text = self:GetBlockName(key) .. " : " .. text end
    return text
end

-- Puts text in the chat input box (opens it if needed)
local function InsertInChat(text)
    -- ChatFrameUtil first: the ChatEdit_* / ChatFrame_* names are Blizzard's old fallbacks
    -- (loaded only while the loadDeprecationFallbacks setting is on), due to go
    local util = ChatFrameUtil
    local getActive = (util and util.GetActiveWindow) or ChatEdit_GetActiveWindow
    local insert = (util and util.InsertLink) or ChatEdit_InsertLink
    local active = getActive and getActive()
    if active and insert then
        insert(text)
        return
    end
    local open = (util and util.OpenChat) or ChatFrame_OpenChat
    if open then pcall(open, text) end
end
ns.InsertInChat = InsertInChat

-- Readable name of a click action for the tooltip help lines (nil for "none")
local ACTION_LABELS = { chat = "ACTION_CHAT", options = "ACTION_OPTIONS", hide = "ACTION_HIDE", open = "ACTION_OPEN",
                        pin = "ACTION_PIN" }
function ns:GetActionName(key, action)
    if not action or action == "none" then return nil end
    local mod = self:GetModule(key)
    if mod and mod.extraAction and mod.extraAction.key == action then return L[mod.extraAction.label] end
    return ACTION_LABELS[action] and L[ACTION_LABELS[action]] or nil
end

-- Runs one of the configurable click actions on a block
--   "none", "open" (the block's normal click), "chat", "options", "hide"
function ns:RunClickAction(key, action, frame)
    if action == "chat" then
        InsertInChat(self:GetChatText(key))
    elseif action == "options" then
        if self.OpenOptionsFor then self:OpenOptionsFor(key) end
    elseif action == "hide" then
        self:PushUndo()
        self:HideBlock(key)
    elseif action == "pin" then
        if self.TogglePin then self:TogglePin(key) end
    elseif action == "open" then
        local mod = self:GetModule(key)
        if mod and mod.onClick then pcall(mod.onClick, frame or self.frames[key], "LeftButton", self.db.blocks[key]) end
    else
        -- the block's own extra action (e.g. coordinates: place a map pin)
        local mod = self:GetModule(key)
        if mod and mod.extraAction and mod.extraAction.key == action then
            pcall(mod.extraAction.run, self.db.blocks[key])
        end
    end
end

-- Mouse button released on a block while blocks are locked (shared by the block
-- frame and its secure overlay). Returns true when the click was handled here.
function ns:HandleLockedClick(key, button, frame)
    if button == "RightButton" and IsAltKeyDown() then
        GameTooltip:Hide()
        self:OpenQuickMenu(key)
        return true
    end
    if self.IsForwardingKey(key) then return false end -- launchers and DataBroker blocks forward their clicks
    local cfg = self.db.blocks[key]
    if button == "RightButton" then
        GameTooltip:Hide()
        if self.OpenOptionsFor then self:OpenOptionsFor(key) end
        return true
    end
    if button == "LeftButton" and IsShiftKeyDown() then
        GameTooltip:Hide()
        self:RunClickAction(key, cfg.shiftClick or "chat", frame)
        return true
    end
    if button == "MiddleButton" then
        -- "open" on a block with a secure overlay is run by the overlay itself
        local mod = self:GetModule(key)
        if cfg.middleClick == "open" and mod and mod.secureMacro then return true end
        -- the block's extra action done by its secure overlay (Talents: change spec)
        if mod and mod.secureExtra and mod.extraAction and cfg.middleClick == mod.extraAction.key then return true end
        GameTooltip:Hide()
        self:RunClickAction(key, cfg.middleClick or "none", frame)
        return true
    end
    return false
end

-- Right-click in placement mode, Alt + right-click when locked: small menu without
-- opening the options window
function ns:OpenQuickMenu(key)
    local frame = self.frames[key]
    if not (MenuUtil and MenuUtil.CreateContextMenu) or not frame then
        if self.OpenOptionsFor then self:OpenOptionsFor(key) end
        return
    end
    MenuUtil.CreateContextMenu(frame, function(_, root)
        root:CreateTitle(self:GetBlockName(key))
        root:CreateButton(L.MENU_SETTINGS, function() self:OpenOptionsFor(key) end)
        if self.CanPinTooltip and self.CanPinTooltip(key) then
            root:CreateButton(self:IsPinned(key) and L.MENU_UNPIN or L.MENU_PIN, function() self:TogglePin(key) end)
        end
        if not self:IsFrozen(key) then
            root:CreateButton(L.MENU_HIDE, function()
                self:PushUndo()
                self:HideBlock(key)
            end)
            if self:GetDockTarget(key) then
                root:CreateButton(L.MENU_DETACH, function()
                    self:PushUndo()
                    self:Detach(key)
                    self:ApplyStyle(key)
                end)
            end
        end
        -- an empty spacer on one side of this block (in between if a block is there)
        if not self:IsFrozen(key) then
            local sub = root:CreateButton(L.MENU_ADD_SPACER)
            for _, side in ipairs({ "LEFT", "RIGHT", "TOP", "BOTTOM" }) do
                if self:CanInsertSpacer(key, side) then
                    sub:CreateButton(L["SPACER_SIDE_" .. side], function() self:InsertSpacer(key, side) end)
                end
            end
        end
        -- put another block in this one's place (or swap with it if it is shown)
        if not self:IsFrozen(key) then
            local sub = root:CreateButton(L.MENU_REPLACE)
            if sub.SetScrollMode then sub:SetScrollMode(400) end
            self:FillReplaceMenu(sub, key)
        end
        -- this group's own look (fused, tiles, separate), or the one of the Look tab
        if self:IsInGroup(key) then
            local sub = root:CreateButton(L.MENU_GROUP_LOOK)
            local function Own() return self.db.blocks[self:GetRoot(key)].look end
            sub:CreateRadio(L.GROUP_LOOK_DEFAULT, function() return Own() == nil end,
                function() self:PushUndo(); self:SetGroupOwnLook(key, nil) end)
            for _, look in ipairs(ns.GROUP_LOOKS) do
                sub:CreateRadio(L["GROUP_LOOK_" .. look:upper()], function() return Own() == look end,
                    function() self:PushUndo(); self:SetGroupOwnLook(key, look) end)
            end
        end
        -- (2.2.0) the group's fixed point, and this block left out of it
        do
            local sub = root:CreateButton(L.GROUP_PIN)
            local function Chosen()
                local c = self.db.blocks[self:GetRoot(key)]
                return ns.PinPointIndex(c and c.pinH, c and c.pinV)
            end
            for i, p in ipairs(ns.PIN_POINTS) do
                sub:CreateRadio(L[p.name], function() return Chosen() == i end, function()
                    self:PushUndo()
                    self:SetGroupPin(key, p.h, p.v)
                end)
            end
            if self:IsInGroup(key) and sub.CreateCheckbox then
                sub:CreateCheckbox(L.PIN_IGNORE, function() return self.db.blocks[key].pinIgnore and true or false end,
                    function() self:SetPinIgnore(key, not self.db.blocks[key].pinIgnore) end)
            end
        end
        -- this block's look on the rest of its group (the bar and its rows)
        if #self:GetStyleGroup(key) >= 2 then
            root:CreateButton(L.MENU_COPY_STYLE_GROUP, function() self:CopyStyleToGroup(key) end)
        end
        -- Goal block: its items (add from the bags, change, remove)
        if key == "goal" and self.FillGoalMenu then
            local sub = root:CreateButton(L.GOAL_ITEMS_MENU)
            self:FillGoalMenu(sub, key)
        end
        -- Gold block: forget a character (deleted or renamed) from its tooltip
        if key == "gold" then
            local others = self:GetOtherCharacters()
            if #others > 0 then
                local sub = root:CreateButton(L.GOLD_FORGET)
                if sub.SetScrollMode then sub:SetScrollMode(400) end
                for _, name in ipairs(others) do
                    sub:CreateButton(ns.ShortCharName(name), function() self:AskForgetCharacter(name) end)
                end
            end
        end
        root:CreateCheckbox(L.MENU_FREEZE,
            function() return self:IsFrozen(key) end,
            function() self:SetFrozen(key, not self:IsFrozen(key)) end)
        root:CreateButton(self:IsLocked() and L.UNLOCK_BUTTON or L.LOCK_BUTTON,
            function() self:SetLocked(not self.db.locked) end)
        root:CreateButton(L.MENU_COPY_CHAT, function() InsertInChat(self:GetChatText(key)) end)
    end)
end

-- Blocks that can take a block's place: every other block except spacers,
-- sorted by name; "shown" marks the blocks already shown (choosing one swaps them)
function ns:GetReplacementChoices(key)
    local list = {}
    for _, other in ipairs(self:GetBlockKeys()) do
        local cfg = self.db.blocks[other]
        if other ~= key and cfg and not ns.IsSpacerKey(other) then
            table.insert(list, { key = other, name = self:GetBlockName(other), shown = cfg.enabled and true or false })
        end
    end
    table.sort(list, function(a, b) return ns.SortKey(a.name) < ns.SortKey(b.name) end)
    return list
end

-- The "Replace with..." list: one alphabetical list, each block marked by a color
-- and an icon. Green "+": a hidden block, it takes this place (this block is hidden);
-- gold arrows: a shown block, the two swap places. The legend comes first.
local ICON_SHOW = "|TInterface\\Buttons\\UI-PlusButton-Up:14:14|t "
local ICON_SWAP = "|TInterface\\Buttons\\UI-RefreshButton:14:14|t "
local COLOR_SHOW, COLOR_SWAP = "|cff4dff4d", "|cffffd100"
function ns:FillReplaceMenu(root, key)
    local list = self:GetReplacementChoices(key)
    if #list == 0 then return end
    root:CreateTitle(ICON_SHOW .. COLOR_SHOW .. L.REPLACE_HIDDEN .. "|r")
    root:CreateTitle(ICON_SWAP .. COLOR_SWAP .. L.REPLACE_SHOWN .. "|r")
    if root.CreateDivider then root:CreateDivider() end
    for _, other in ipairs(list) do
        local label = other.shown and (ICON_SWAP .. COLOR_SWAP .. other.name .. "|r")
            or (ICON_SHOW .. COLOR_SHOW .. other.name .. "|r")
        root:CreateButton(label, function() self:AskReplaceBlock(key, other.key) end)
    end
end

-- The arrow button of a block in placement mode (and the Blocks tab): the list alone
function ns:OpenReplaceMenu(key, owner)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then
        if self.OpenOptionsFor then self:OpenOptionsFor(key) end
        return
    end
    MenuUtil.CreateContextMenu(owner or self.frames[key], function(_, root)
        if root.SetScrollMode then root:SetScrollMode(400) end
        root:CreateTitle(L.REPLACE_TITLE:format(self:GetBlockName(key)))
        self:FillReplaceMenu(root, key)
    end)
end

-- Asks before replacing (or swapping) a block
ns.OnLanguage(function()
    ns.Dialogs["TESSERA_REPLACE_BLOCK"] = {
        text = L.REPLACE_CONFIRM,
        button1 = YES,
        button2 = NO,
        defaultButton = 2, -- erases something: Cancel is selected first (Braincell1980, 27/11)
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        OnAccept = function(_, data)
            if data and ns:ReplaceBlock(data.old, data.new) and ns.RefreshOptions then ns:RefreshOptions() end
        end,
    }
end)

function ns:AskReplaceBlock(oldKey, newKey)
    if InCombatLockdown() then
        self.Print(L.REPLACE_IN_COMBAT)
        return
    end
    ns:ShowDialog("TESSERA_REPLACE_BLOCK", self:GetBlockName(newKey), self:GetBlockName(oldKey),
        { old = oldKey, new = newKey })
end

---------------------------------------------------------------------------
-- Key bindings (see Bindings.xml)
---------------------------------------------------------------------------
BINDING_HEADER_TESSERA = "Tessera"
ns.OnLanguage(function()
    BINDING_NAME_TESSERA_TOGGLE = L.BINDING_TOGGLE
    BINDING_NAME_TESSERA_LOCK = L.BINDING_LOCK
    BINDING_NAME_TESSERA_OPTIONS = L.BINDING_OPTIONS
    BINDING_NAME_TESSERA_STREAMER = L.BINDING_STREAMER
end)

-- Streamer mode on / off
function Tessera_ToggleStreamer()
    ns:SetStreamerMode(not ns:IsStreamer())
end

-- Shows or hides every block at once (for this session)
function Tessera_ToggleBlocks()
    if not ns.built then return end
    -- In combat the invisible secure click buttons on blocks cannot be hidden: hiding the
    -- blocks would leave clickable holes. Hiding is done when combat ends (pressing the key
    -- again cancels it); showing them works at once.
    if InCombatLockdown() and not ns.allHidden then
        ns.hideAfterCombat = not ns.hideAfterCombat or nil
        ns.Print(ns.hideAfterCombat and ns.L.TOGGLE_AFTER_COMBAT or ns.L.TOGGLE_CANCELLED)
        return
    end
    ns.hideAfterCombat = nil
    ns.allHidden = not ns.allHidden
    ns:UpdateAllVisibility()
    ns:RequestOverlaySync()
end

---------------------------------------------------------------------------
-- Blocks out of the screen, Blizzard's Edit Mode
---------------------------------------------------------------------------
-- Moves back inside the screen every free group (not attached to another frame) that
-- sticks out of it, e.g. after a resolution or scale change. Returns how many moved.
function ns:RecoverOffscreenBlocks()
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local moved = 0
    local pushed = false
    for key, cfg in pairs(self.db.blocks) do
        local f = self.frames[key]
        if f and f:IsShown() and self:GetRoot(key) == key and not cfg.anchor then
            -- the whole group's rectangle, second rows hanging from it included
            local group = self:GetSubtree(key)
            for k, c in pairs(self.db.blocks) do
                local hang = ns.HangTarget(c.anchor)
                if hang and group[hang] then
                    for sub in pairs(self:GetSubtree(k)) do group[sub] = true end
                end
            end
            local gl, gb, gr, gt
            for k in pairs(group) do
                local o = self.frames[k]
                local l, b, r, t
                if o and o:IsShown() then l, b, r, t = self:GetRectUI(o) end
                if l and b and r and t then
                    gl, gb = math.min(gl or l, l), math.min(gb or b, b)
                    gr, gt = math.max(gr or r, r), math.max(gt or t, t)
                end
            end
            if gl then
                local dx = (gl < 0 and -gl) or (gr > W and math.max(W - gr, -gl)) or 0
                local dy = (gb < 0 and -gb) or (gt > H and math.max(H - gt, -gb)) or 0
                if dx ~= 0 or dy ~= 0 then
                    if not pushed then
                        self:PushUndo()
                        pushed = true
                    end
                    local l, b, r, t = self:GetRectUI(f)
                    cfg.point = self:MakeRelativePoint(l + dx, b + dy, r + dx, t + dy, UnitRatio(f))
                    self:ApplyStyle(key)
                    moved = moved + 1
                end
            end
        end
    end
    if moved > 0 then self:RequestLayout() end
    return moved
end

-- Command and button: tells the result in the chat
function ns:RecoverBlocksCommand()
    if self.allHidden then
        ns.Print(ns.L.RECOVER_ALL_HIDDEN)
        return
    end
    local moved = self:RecoverOffscreenBlocks()
    ns.Print(moved > 0 and ns.L.RECOVER_DONE:format(moved) or ns.L.RECOVER_NONE)
end

-- Blizzard's Edit Mode: opening it also unlocks Tessera's blocks (option, on by default),
-- closing it locks them again if Edit Mode was what unlocked them. HookScript adds to
-- Blizzard's handlers without replacing them.
function ns:HookEditMode()
    local frame = EditModeManagerFrame
    if self.editModeHooked or not (frame and frame.HookScript) then return end
    self.editModeHooked = true
    -- (db.unlockedByEditMode is saved: a reload while Edit Mode is open locks again at login)
    frame:HookScript("OnShow", function()
        if ns.db and ns.db.editModeSync ~= false and ns.db.locked and not ns.brokerModeActive then
            ns.db.unlockedByEditMode = true
            ns:SetLocked(false, true)
        end
        -- the small "in front / behind" button under Edit Mode's window (Layers.lua)
        if ns.ShowEditModeLayerButton then ns:ShowEditModeLayerButton(true) end
    end)
    frame:HookScript("OnHide", function()
        if ns.ShowEditModeLayerButton then ns:ShowEditModeLayerButton(false) end
        if ns.db and ns.db.unlockedByEditMode then
            ns.db.unlockedByEditMode = nil
            if not ns.db.locked then ns:SetLocked(true, true) end
        elseif ns.tempStrata and ns.OnBlocksLocked then
            -- blocks switched while they stayed locked: the switch ends, then the question
            ns:OnBlocksLocked()
        end
    end)
end


-- Blocks hidden with the key binding during combat: hidden when combat ends
-- (also: Edit Mode may be loaded after Tessera on some clients)
local combatEnd = CreateFrame("Frame")
combatEnd:RegisterEvent("PLAYER_REGEN_ENABLED")
combatEnd:RegisterEvent("ADDON_LOADED")
combatEnd:SetScript("OnEvent", function(_, event)
    if event == "ADDON_LOADED" then
        if ns.built then ns:HookEditMode() end
        return
    end
    if ns.hideAfterCombat and ns.built then
        ns.hideAfterCombat = nil
        ns.allHidden = true
        ns:UpdateAllVisibility()
        ns:RequestOverlaySync()
    end
end)

function Tessera_ToggleLock()
    if ns.built then ns:SetLocked(not ns.db.locked) end
end

function Tessera_ToggleOptions()
    if ns.built then ns:ToggleOptions() end
end

---------------------------------------------------------------------------
-- Positions of every block given back (an older test version saved them aside)
---------------------------------------------------------------------------
local function RestorePositions(self, snap)
    for key, s in pairs(snap) do
        local cfg = self.db.blocks[key]
        if cfg then
            for _, field in ipairs(POSITION_FIELDS) do cfg[field] = self.DeepCopy(s[field]) end
        end
    end
    self:ReanchorAll()
    self:RequestLayout()
end

-- The blocks made for WoW Forever (checked on import, Profiles.lua)
ns.FOREVER_KEYS = { "legacy", "comprehension", "camping", "honor", "weaponSkills" }

-- An older test version had a screenshot helper that put the player's layout aside
-- (sv.foreverPreviewBackup): left open at logout, the layout is given back at login
local EXTRA_FIELDS = { "showIcon", "showLabel" }
function ns:RestoreForeverPreview()
    local backup = self.sv and self.sv.foreverPreviewBackup
    if type(backup) ~= "table" then return end
    self.sv.foreverPreviewBackup = nil
    if type(backup.positions) == "table" then RestorePositions(self, backup.positions) end
    for key, saved in pairs(type(backup.extra) == "table" and backup.extra or {}) do
        local cfg = self.db.blocks[key]
        if cfg and type(saved) == "table" then
            for _, field in ipairs(EXTRA_FIELDS) do cfg[field] = saved[field] end
        end
    end
    self:RefreshAllBlocks()
    self:ReanchorAll()
end

---------------------------------------------------------------------------
-- Screen edges: sticking a group to an edge, stretching a bar over the width
---------------------------------------------------------------------------
-- A group dropped within EDGE_DISTANCE of a screen edge can be stuck to it
-- (db.edgeSnap: "ask" with a small menu, "always" or "never"). A stuck group
-- touches the edge exactly, stays there whatever the resolution (its position is
-- saved from that edge), and loses its border along the edge (cfg.edges on the
-- group's root, see UpdateSeams). Along the top or bottom edge, a single-row bar
-- can also be stretched over the whole width (cfg.stretch): spacer blocks are
-- added to align its blocks left, center, right or spread, and only those spacers
-- stretch, so the blocks keep their size. Moving the group again unsticks it.
local EDGE_DISTANCE = 10
local SPACER_SLOT = 200 -- about one spacer per this many pixels of room (1 to 4)
ns.STRETCH_ALIGNS = { "left", "center", "right", "spread" }

-- Rectangle of a whole group (UIParent units). It is rebuilt from the head's
-- position and the dock links, not read from each block: a block pushed off the
-- screen is held at the edge by the game (clamped), so reading it would give a
-- wrong rectangle (e.g. a tall column dragged to the bottom edge).
function ns:GroupRectUI(rootKey)
    local head = self.frames[rootKey]
    if not head then return nil end
    local hl, hb, hr, ht = self:GetRectUI(head)
    if not hl then return nil end
    local pos = { [rootKey] = { l = hl, t = ht, w = hr - hl, h = ht - hb } }
    local members = self:GetSubtree(rootKey)
    local changed = true
    while changed do
        changed = false
        for key in pairs(members) do
            local f = self.frames[key]
            if not pos[key] and f and f:IsShown() then
                local target, side = self:GetEffectiveDock(key)
                local tp = target and pos[target]
                if tp then
                    local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
                    local w, h = f:GetWidth() * k, f:GetHeight() * k
                    local l, t = tp.l, tp.t
                    local g = self:JointGap(key) * k
                    if side == "RIGHT" then l = tp.l + tp.w + g
                    elseif side == "LEFT" then l = tp.l - w - g
                    elseif side == "BOTTOM" then t = tp.t - tp.h - g
                    else t = tp.t + h + g end
                    pos[key] = { l = l, t = t, w = w, h = h }
                    changed = true
                end
            end
        end
    end
    local l, b, r, t
    for _, p in pairs(pos) do
        l, b = math.min(l or p.l, p.l), math.min(b or (p.t - p.h), p.t - p.h)
        r, t = math.max(r or (p.l + p.w), p.l + p.w), math.max(t or p.t, p.t)
    end
    return l, b, r, t
end

-- Screen edges a rectangle touches (nil when none)
function ns:TouchedEdges(l, b, r, t)
    if not l then return nil end
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local e = {
        LEFT = l <= EDGE_DISTANCE or nil, RIGHT = r >= W - EDGE_DISTANCE or nil,
        BOTTOM = b <= EDGE_DISTANCE or nil, TOP = t >= H - EDGE_DISTANCE or nil,
    }
    if next(e) then return e end
end

-- True when the group is one row of blocks (only merged left / right)
function ns:IsSingleRow(rootKey)
    for key in pairs(self:GetSubtree(rootKey)) do
        local _, side = self:GetDockTarget(key)
        if side == "TOP" or side == "BOTTOM" then return false end
    end
    return true
end

-- Saved point of a stuck group's head: offsets measured from the stuck edges, so
-- the group stays against them on any screen
local function EdgePoint(self, l, b, r, t, ratio, edges)
    local pt = self:MakeRelativePoint(l, b, r, t, ratio)
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local h = (edges.LEFT and "LEFT") or (edges.RIGHT and "RIGHT") or (pt[1]:match("LEFT") or pt[1]:match("RIGHT") or "")
    local v = (edges.TOP and "TOP") or (edges.BOTTOM and "BOTTOM") or (pt[1]:match("TOP") or pt[1]:match("BOTTOM") or "")
    local cx, cy = (l + r) / 2, (b + t) / 2
    local x = (h == "LEFT" and l) or (h == "RIGHT" and r - W) or (cx - W / 2)
    local y = (v == "TOP" and t - H) or (v == "BOTTOM" and b) or (cy - H / 2)
    local point = (v .. h ~= "") and (v .. h) or "CENTER"
    return { point, point, math.floor(x / ratio + 0.5), math.floor(y / ratio + 0.5) }
end

-- Blocks of a one-row group, from left to right
local function RowOrder(self, rootKey)
    local list = {}
    for key in pairs(self:GetSubtree(rootKey)) do
        local f = self.frames[key]
        local l = f and self:GetRectUI(f)
        table.insert(list, { key = key, l = l or 0 })
    end
    table.sort(list, function(a, b) return a.l < b.l end)
    local keys = {}
    for _, e in ipairs(list) do table.insert(keys, e.key) end
    return keys
end

-- Adds spacers to a one-row group so its blocks are aligned once the bar is
-- stretched ("room": free width in UIParent units), then re-docks the row:
-- blocks left of the head docked LEFT, the others RIGHT (the head stays put)
local function AddStretchSpacers(self, rootKey, align, room)
    local row = RowOrder(self, rootKey)
    local gaps = {}  -- position (insert before row[i]; #row + 1 = at the end) -> room
    if align == "left" then
        gaps[#row + 1] = room
    elseif align == "right" then
        gaps[1] = room
    elseif align == "center" then
        gaps[1], gaps[#row + 1] = room / 2, room / 2
    else -- spread: between the blocks
        for i = 2, #row do gaps[i] = room / math.max(1, #row - 1) end
        if #row < 2 then gaps[#row + 1] = room end
    end
    local function NewSpacer()
        local n = 1
        while self.db.blocks[self.SPACER_PREFIX .. n] do n = n + 1 end
        local key = self.SPACER_PREFIX .. n
        self.db.blocks[key] = self:GetBlockDefaults(key)
        self:CopyBlockStyle(rootKey, key)
        self.db.blocks[key].width = 8
        return key
    end
    local ordered = {}
    for i = 1, #row + 1 do
        if gaps[i] then
            local count = math.max(1, math.min(4, math.floor(gaps[i] / SPACER_SLOT + 0.5)))
            for _ = 1, count do table.insert(ordered, NewSpacer()) end
        end
        if row[i] then table.insert(ordered, row[i]) end
    end
    local headIndex
    for i, key in ipairs(ordered) do
        if key == rootKey then headIndex = i end
    end
    for i, key in ipairs(ordered) do
        local cfg = self.db.blocks[key]
        cfg.anchor = nil
        if i < headIndex then
            cfg.dock = { to = ordered[i + 1], side = "LEFT" }
        elseif i > headIndex then
            cfg.dock = { to = ordered[i - 1], side = "RIGHT" }
        end
    end
end

-- Sticks a group to the given edges; align ("left", "center", "right", "spread")
-- also stretches a one-row bar along the top or bottom edge
-- pin (2.2.0): the group's anchor along that edge ("left", "center", "right" along the top
-- or bottom; "top", "middle", "bottom" along a side); the edge sets the other one
function ns:StickToEdges(rootKey, edges, align, pin)
    local f, cfg = self.frames[rootKey], self.db.blocks[rootKey]
    local l, b, r, t = self:GroupRectUI(rootKey)
    if not (f and cfg and l) or InCombatLockdown() then return end
    self:PushUndo()
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local dx = (edges.LEFT and -l) or (edges.RIGHT and W - r) or 0
    local dy = (edges.BOTTOM and -b) or (edges.TOP and H - t) or 0
    -- "Stick to the middle of the edge" (2.2.0): the visible blocks' middle goes to the middle
    -- of that edge, and the group stays centered there
    if pin == "screen" then
        local vl, vb, vr, vt = self:VisibleGroupRect(rootKey)
        if vl and (edges.TOP or edges.BOTTOM) then
            dx, pin = dx + W / 2 - (vl + vr) / 2, "center"
        elseif vl then
            dy, pin = dy + H / 2 - (vb + vt) / 2, "middle"
        end
    end
    local rl, rb, rr, rt = self:GetRectUI(f)
    local stretch = align and (edges.TOP or edges.BOTTOM) and self:IsSingleRow(rootKey)
    if stretch then
        AddStretchSpacers(self, rootKey, align, W - (r - l))
        edges = { TOP = edges.TOP, BOTTOM = edges.BOTTOM, LEFT = true, RIGHT = true }
    end
    if not stretch then
        -- the edge it is stuck to is its anchor on that side; a corner is its anchor. Saved
        -- now, from the group as dropped and moved onto the edge: once the blocks are redrawn
        -- below, they are briefly at their smallest size
        cfg.pinH = (edges.LEFT and "left") or (edges.RIGHT and "right") or (pin and ns.PIN_HSET[pin] and pin) or cfg.pinH
        cfg.pinV = (edges.TOP and "top") or (edges.BOTTOM and "bottom") or (pin and ns.PIN_VSET[pin] and pin) or cfg.pinV
        cfg.pinAt = nil
        self:RecordPinMoved(rootKey, dx, dy)
    end
    cfg.point = EdgePoint(self, rl + dx, rb + dy, rr + dx, rt + dy,
        f:GetEffectiveScale() / UIParent:GetEffectiveScale(), edges)
    cfg.edges = edges
    cfg.stretch = stretch and (edges.TOP and "TOP" or "BOTTOM") or nil
    self:RefreshAllBlocks()
    self:RequestLayout()
end

-- After a drop: is the group against a screen edge? Then stick it, or ask how
function ns:CheckScreenEdges(rootKey)
    if not self.db or self:GetDockTarget(rootKey) then return end
    local mode = self.db.edgeSnap or "ask"
    if mode == "never" then return end
    local edges = self:TouchedEdges(self:GroupRectUI(rootKey))
    if not edges then return end
    if mode == "always" or not (MenuUtil and MenuUtil.CreateContextMenu) then
        self:StickToEdges(rootKey, edges)
        return
    end
    MenuUtil.CreateContextMenu(UIParent, function(_, menu)
        menu:CreateTitle(L.EDGE_TITLE)
        menu:CreateButton(L.EDGE_STICK, function() self:StickToEdges(rootKey, edges) end)
        -- (2.2.0) stuck along one edge: where the group stays when it grows
        local along = ((edges.TOP or edges.BOTTOM) and not (edges.LEFT or edges.RIGHT) and ns.PIN_H)
            or ((edges.LEFT or edges.RIGHT) and not (edges.TOP or edges.BOTTOM) and ns.PIN_V)
        for _, pin in ipairs(along or {}) do
            menu:CreateButton(L["EDGE_PIN_" .. pin:upper()], function() self:StickToEdges(rootKey, edges, nil, pin) end)
        end
        if along then
            menu:CreateButton(L.EDGE_PIN_SCREEN, function() self:StickToEdges(rootKey, edges, nil, "screen") end)
        end
        if (edges.TOP or edges.BOTTOM) and self:IsSingleRow(rootKey) then
            for _, align in ipairs(ns.STRETCH_ALIGNS) do
                menu:CreateButton(L["EDGE_STRETCH_" .. align:upper()],
                    function() self:StickToEdges(rootKey, edges, align) end)
            end
        end
        menu:CreateButton(L.EDGE_LEAVE, function() end)
    end)
end

---------------------------------------------------------------------------
-- Inserting an empty spacer next to a block
---------------------------------------------------------------------------
-- Adds an empty spacer on one side of a block, even inside a merged group:
--   * side free: the spacer is simply docked there;
--   * a block already docked on that side (or the block this one is docked to):
--     the spacer goes in between, and that block and everything after it move
--     one step further, nothing is detached.
-- In a bar stretched over the screen width, only left / right are allowed (a
-- second row would break the stretch), and the bar keeps its width: the new
-- spacer takes room from the other spacers. When there is no room left (the bar
-- would get wider than the screen), the insertion is undone with a message.
local OPPOSITE_SIDE = { LEFT = "RIGHT", RIGHT = "LEFT", TOP = "BOTTOM", BOTTOM = "TOP" }

function ns:CanInsertSpacer(key, side)
    local rootCfg = self.db.blocks[self:GetRoot(key)]
    if rootCfg and rootCfg.stretch and (side == "TOP" or side == "BOTTOM") then return false end
    return true
end

function ns:InsertSpacer(key, side)
    local blocks = self.db.blocks
    local cfg = blocks[key]
    if not cfg or InCombatLockdown() or not OPPOSITE_SIDE[side] then return false end
    local root = self:GetRoot(key)
    local stretched = blocks[root] and blocks[root].stretch
    if not self:CanInsertSpacer(key, side) then
        self.Print(L.SPACER_NO_ROW)
        return false
    end
    self:PushUndo()
    -- the new spacer, with the look of the block it sits next to
    local n = 1
    while blocks[self.SPACER_PREFIX .. n] do n = n + 1 end
    local spacer = self.SPACER_PREFIX .. n
    blocks[spacer] = self:GetBlockDefaults(spacer)
    self:CopyBlockStyle(key, spacer)
    local s = blocks[spacer]
    if side == "LEFT" or side == "RIGHT" then
        s.width = stretched and 8 or 16
    else
        s.height = 8
    end
    -- in between, or simply on that side
    local neighbour
    for k, c in pairs(blocks) do
        if c.dock and c.dock.to == key and c.dock.side == side then neighbour = k end
    end
    if neighbour then
        s.dock = { to = key, side = side }
        blocks[neighbour].dock.to = spacer
    elseif cfg.dock and OPPOSITE_SIDE[cfg.dock.side] == side then
        s.dock = { to = cfg.dock.to, side = cfg.dock.side }
        cfg.dock.to = spacer
    else
        s.dock = { to = key, side = side }
    end
    self:RefreshAllBlocks()
    self:UpdateLayout()
    -- a stretched bar must still fit on the screen
    if stretched then
        local l, _, r = self:GroupRectUI(root)
        if l and (r - l) > UIParent:GetWidth() + 1 then
            self:Undo()
            self:RefreshAllBlocks()
            self.Print(L.SPACER_NO_ROOM)
            return false
        end
    end
    return true
end
