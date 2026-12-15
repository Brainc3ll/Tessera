local _, ns = ...
local L = ns.L

-- ========================================================================
-- MyLooks.lua: the player's own styles and layouts, saved under a name (2.3)
-- ========================================================================
-- Saved variables (TesseraDB, account-wide, shared by every character):
--   myStyles  = { { name = text, text = style export text }, ... }   (in the player's order)
--   myLayouts = { { name = text, text = layout export text }, ... }
-- Each entry keeps the same line of text as "Export the style" / "Export the layout"
-- (Profiles.lua), so applying one goes through ImportStyle / ImportLayout, with their checks,
-- and a text received from someone else can be kept as it is. Profiles are not touched by
-- saving; an older Tessera simply ignores these two lists, and they are still there after
-- coming back to this version.
-- Applying keeps a copy of the active profile in memory (not saved): "Undo" puts it back,
-- as long as the same profile stays loaded (LoadProfile forgets it). A /reload forgets it too.

local FIELDS = { style = "myStyles", layout = "myLayouts" }
local MAX_NAME = 48 -- bytes; longer names are cut at a whole character

-- A list with holes (a damaged saved file: [1], [3]...) is packed again in the same order, so
-- ipairs sees every entry; nothing is dropped, other keys stay as they are
local function Pack(list)
    local n, max = 0, 0
    for k in pairs(list) do
        if type(k) == "number" then
            n = n + 1
            if k > max then max = k end
        end
    end
    if max == n then
        local hole = false
        for i = 1, n do if list[i] == nil then hole = true break end end
        if not hole then return end -- 1..n, no hole
    end
    local idx = {}
    for k in pairs(list) do
        if type(k) == "number" then idx[#idx + 1] = k end
    end
    table.sort(idx)
    local values = {}
    for i, k in ipairs(idx) do values[i] = list[k]; list[k] = nil end
    for i, v in ipairs(values) do list[i] = v end
end

-- The saved list of a kind ("style" or "layout"), created when first needed
local function List(kind)
    local field = FIELDS[kind]
    local sv = ns.sv
    if not (field and sv) then return {} end
    if type(sv[field]) ~= "table" then sv[field] = {} end
    Pack(sv[field])
    return sv[field]
end

local function IsEntry(e)
    return type(e) == "table" and type(e.name) == "string" and type(e.text) == "string"
end

-- A name without spaces around it, at most MAX_NAME bytes; nil if empty
local function CleanName(name)
    name = strtrim(tostring(name or ""))
    if #name > MAX_NAME then
        name = name:sub(1, MAX_NAME)
        -- never leave half of a multi-byte character at the end
        while #name > 0 do
            local last = name:byte(#name)
            if last < 0x80 then break end
            local start = #name
            while start > 1 and name:byte(start) >= 0x80 and name:byte(start) < 0xC0 do start = start - 1 end
            local lead = name:byte(start)
            local need = lead >= 0xF0 and 4 or lead >= 0xE0 and 3 or lead >= 0xC0 and 2 or 1
            if #name - start + 1 >= need then break end
            name = name:sub(1, start - 1)
        end
        name = strtrim(name)
    end
    return name ~= "" and name or nil
end
ns.CleanMyLookName = CleanName -- (tools/mock_run.lua)

-- The saved entries of a kind, in order (damaged entries are skipped, never deleted)
function ns:GetMyLooks(kind)
    local out = {}
    for _, e in ipairs(List(kind)) do
        if IsEntry(e) then out[#out + 1] = e end
    end
    return out
end

function ns:FindMyLook(kind, name)
    for _, e in ipairs(List(kind)) do
        if IsEntry(e) and e.name == name then return e end
    end
end

-- The current style or layout of the active profile, as a line of text
local function Current(self, kind)
    if kind == "style" then return self:ExportStyle() end
    return self:ExportLayout()
end

-- Adds an entry; text: the current style or layout when nil. Returns true, or false and a message
function ns:SaveMyLook(kind, name, text)
    if not FIELDS[kind] then return false end
    name = CleanName(name)
    if not name then return false, L.MINE_NAME_EMPTY end
    if self:FindMyLook(kind, name) then return false, L.MINE_NAME_TAKEN end
    if text then
        text = strtrim(tostring(text))
        if self:GetExportKind(text) ~= kind then
            return false, kind == "style" and L.MINE_NOT_A_STYLE or L.MINE_NOT_A_LAYOUT
        end
    else
        text = Current(self, kind)
    end
    table.insert(List(kind), { name = name, text = text })
    return true, name
end

-- Replaces what an entry holds with the current style or layout
function ns:UpdateMyLook(kind, name)
    local e = self:FindMyLook(kind, name)
    if not e then return false end
    e.text = Current(self, kind)
    return true
end

function ns:RenameMyLook(kind, name, newName)
    local e = self:FindMyLook(kind, name)
    if not e then return false end
    newName = CleanName(newName)
    if not newName then return false, L.MINE_NAME_EMPTY end
    if newName == e.name then return true, newName end
    if self:FindMyLook(kind, newName) then return false, L.MINE_NAME_TAKEN end
    e.name = newName
    return true, newName
end

function ns:DeleteMyLook(kind, name)
    local list = List(kind)
    for i, e in ipairs(list) do
        if IsEntry(e) and e.name == name then
            table.remove(list, i)
            return true
        end
    end
    return false
end

-- Loads the profile given back. A style tried in game ("Try in game") that was open when the
-- copy was taken stays open: Keep or Cancel still work (LoadProfile would end it).
function ns:ReloadKeepingTrial()
    self.myLookKeepsTrial = true
    local ok, err = pcall(self.LoadProfile, self)
    self.myLookKeepsTrial = nil
    if not ok then error(err, 0) end
end

---------------------------------------------------------------------------
-- Applying, and going back
---------------------------------------------------------------------------
-- Applies an entry to the active profile. The profile as it was is kept in memory for Undo;
-- if applying fails half-way, it comes back at once.
function ns:ApplyMyLook(kind, name)
    local e = self:FindMyLook(kind, name)
    if not (e and self.db and self.profileName) then return false end
    local profile = self.profileName
    local copy = self.DeepCopy(self.sv.profiles[profile])
    local apply = kind == "style" and self.ImportStyle or self.ImportLayout
    local ok, done = pcall(apply, self, e.text)
    if not ok then -- a Lua error half-way: the profile as it was
        copy.styleTrial = self.db.styleTrial -- a style tried in game stays as it is now
        self.sv.profiles[profile] = copy
        self:ReloadKeepingTrial()
        return false
    end
    if not done then return false end -- a damaged text: nothing was changed
    -- the profile table itself is remembered: a demo, the quick tour, a ready-made layout or a
    -- reset puts another table there, and Undo must not overwrite it
    self.myLookUndo = { kind = kind, profile = profile, data = copy, name = e.name, table = self.sv.profiles[profile] }
    return true
end

-- True when the last entry applied of this kind can still be taken back
function ns:CanUndoMyLook(kind)
    local u = self.myLookUndo
    return u ~= nil and u.kind == kind and u.profile == self.profileName
        and self.sv.profiles[u.profile] ~= nil and self.sv.profiles[u.profile] == u.table
end

-- Puts the active profile back as it was before the last entry was applied
function ns:UndoMyLook(kind)
    if not self:CanUndoMyLook(kind) then return false end
    local u = self.myLookUndo
    self.myLookUndo = nil
    -- a style tried in game ("Try in game") stays as it is now: open, kept or given up since
    u.data.styleTrial = self.db.styleTrial
    self.sv.profiles[u.profile] = u.data
    self:ReloadKeepingTrial()
    return true
end
