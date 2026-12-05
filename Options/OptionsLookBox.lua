local _, ns = ...
local L = ns.L

-- The look settings, gathered (27/11, Braincell1980): under the style come the font, the text
-- size, the corners, the icons and the effects, always in this order, in two places: the Style
-- box of the Style and layouts tab (every block) and the Style box at the top of a block's
-- Appearance tab (this block, its group or every block). The style row itself is built by each
-- page (its own list and buttons); the rows below it come from ns.LOOK_ROWS, so both places
-- keep the same rows in the same order. Nothing here is saved in a new way: each row writes the
-- block field it always wrote.
local Tools = ns.OptionsTools
local CreateCheck, CreateDropdown, CreateSlider = Tools.CreateCheck, Tools.CreateDropdown, Tools.CreateSlider

local function FontChoices() return ns:GetMediaList("font") end
local function EdgeChoices()
    return { { key = "round", name = L.EDGE_SHAPE_ROUND }, { key = "pixel", name = L.EDGE_SHAPE_PIXEL } }
end
local function IconChoices()
    local list = {
        { key = "classic", name = L.ICON_SET_CLASSIC },
        { key = "line", name = L.ICON_SET_LINE },
        { key = "lineWhite", name = L.ICON_SET_LINE_WHITE },
        { key = "color", name = L.ICON_SET_COLOR },
    }
    if ns.HD_ICONS_ON then -- (off since 27/11: the game's own drawings)
        list[#list + 1] = { key = "hd", name = L.ICON_SET_HD }
        list[#list + 1] = { key = "hdTint", name = L.ICON_SET_HD_TINT }
    end
    return list
end
-- separators (27/11): the line, or an ornament in its place, for any style
function ns.SeparatorChoices()
    return {
        { key = "line", name = L.SEPARATOR_LINE },
        { key = "drawn", name = L.SEPARATOR_DRAWN },
        { key = "dash", name = L.SEPARATOR_DASH },
        { key = "diamond", name = L.SEPARATOR_DIAMOND },
        { key = "rune", name = L.SEPARATOR_RUNES },
        { key = "smallDot", name = L.SEPARATOR_SMALL_DOT },
        { key = "dot", name = L.SEPARATOR_DOT },
    }
end

-- Corners only matter with the rounded borders of Gilded, Blue rune, Silver and Brazen
local function HDBorder(cfg) return cfg ~= nil and ns:FindMedia("border", cfg.border).hd and true or false end
local function AnyHDBorder()
    for _, cfg in pairs(ns.db.blocks) do
        if HDBorder(cfg) then return true end
    end
    return false
end
ns.IconChoices = IconChoices -- (the Frame tab's Icon box offers the same choice)
ns.IconBgChoices = function() return IconBgChoices() end
ns.IconBgModeChoices = function() return IconBgModeChoices() end
local function IconBgChoices()
    return {
        { key = "none", name = L.ICON_BG_NONE },
        { key = "round", name = L.ICON_BG_ROUND },
        { key = "square", name = L.ICON_BG_SQUARE },
        { key = "rounded", name = L.ICON_BG_ROUNDED },
    }
end
local function IconBgModeChoices()
    return {
        { key = "custom", name = L.ICON_BG_MODE_CUSTOM },
        { key = "class", name = L.ICON_BG_MODE_CLASS },
        { key = "category", name = L.ICON_BG_MODE_CATEGORY },
    }
end
-- the background's color rows only matter when there is a background (and its own color for the last one)
local function BgOn(cfg) return cfg ~= nil and (cfg.iconBg or "none") ~= "none" end
local function BgCustom(cfg) return BgOn(cfg) and (cfg.iconBgColorMode or "custom") == "custom" end
local function HDIcons() return true end -- (2.1) the Icons setting is back: Tessera's own drawings
-- (27/11) the shape of the separators only matters when they are on; the shape and the color
-- of the glow when it is on
local function Separators(cfg) return cfg ~= nil and cfg.separators and true or false end
local function Glow(cfg) return cfg ~= nil and cfg.hoverGlow and true or false end
-- (the blocks "every block" counts: no spacer, no locked block, as ns:AllBlocksField "blocks")
local function AnyUnlocked(test)
    return function()
        for _, key in ipairs(ns:GetBlockKeys()) do
            local cfg = ns.db.blocks[key]
            if cfg and not ns.IsSpacerKey(key) and not cfg.styleLocked and test(cfg) then return true end
        end
        return false
    end
end
local function GlowShapeChoices()
    return {
        { key = "halo", name = L.GLOW_SHAPE_HALO },
        { key = "edge", name = L.GLOW_SHAPE_EDGE },
        { key = "inner", name = L.GLOW_SHAPE_INNER },
        { key = "pulse", name = L.GLOW_SHAPE_PULSE },
    }
end
local function GlowColorChoices()
    return {
        { key = "style", name = L.GLOW_COLOR_STYLE },
        { key = "class", name = L.GLOW_COLOR_CLASS },
    }
end
-- (the style gallery's workshop uses the same choices and the same test for Corners)
ns.LookHDBorder = HDBorder

-- The rows under the style, in order. look: which blocks "every block" counts (Core.lua,
-- ns:AllBlocksField): true = spacers too (they take the style's frame), "blocks" or "icons" =
-- without the spacers. Locked blocks are never counted nor changed. shownOne / shownAll: when
-- the row is useful for the selection / for every block. (The style gallery's workshop reads
-- this list too.)
ns.LOOK_ROWS = {
    { field = "font", label = "FONT", kind = "list", choices = FontChoices, look = "blocks",
      tip = "TIP_FONT", tipAll = "TIP_FONT_ALL" },
    { field = "fontSize", label = "FONT_SIZE", kind = "slider", min = 6, max = 32, look = "blocks",
      tip = "TIP_FONT_SIZE", tipAll = "TIP_FONT_SIZE_ALL" },
    { field = "edgeShape", label = "EDGE_SHAPE", kind = "list", choices = EdgeChoices, look = true,
      tip = "TIP_EDGE_SHAPE", tipAll = "TIP_EDGE_SHAPE_ALL", shownOne = HDBorder, shownAll = AnyHDBorder },
    { field = "iconSet", label = "ICON_SET", kind = "list", choices = IconChoices, look = "icons",
      tip = "TIP_ICON_SET", tipAll = "TIP_ICON_SET_ALL", shownOne = HDIcons, shownAll = HDIcons },
    -- (2.2) the icon background: its shape (None removes it), then its color
    { field = "iconBg", label = "ICON_BG", kind = "list", choices = IconBgChoices, look = "icons",
      tip = "TIP_ICON_BG", tipAll = "TIP_ICON_BG_ALL" },
    { field = "iconBgColorMode", label = "ICON_BG_COLOR_MODE", kind = "list", choices = IconBgModeChoices, look = "icons",
      tip = "TIP_ICON_BG_COLOR_MODE", tipAll = "TIP_ICON_BG_COLOR_MODE_ALL", shownOne = BgOn, shownAll = AnyUnlocked(BgOn) },
    { field = "iconBgColor", label = "ICON_BG_COLOR", kind = "color", look = "icons",
      tip = "TIP_ICON_BG_COLOR", tipAll = "TIP_ICON_BG_COLOR_ALL", shownOne = BgCustom, shownAll = AnyUnlocked(BgCustom) },
    -- (27/11) the separators between merged blocks: on or off, then their shape
    { field = "separators", label = "SEPARATORS", kind = "check", look = "blocks", separatorBox = true,
      tip = "TIP_SEPARATORS", tipAll = "TIP_SEPARATORS_ALL" },
    { field = "separatorStyle", label = "SEPARATOR_SHAPE", kind = "list", choices = ns.SeparatorChoices, look = "blocks",
      separatorBox = true, tip = "TIP_SEPARATOR_SHAPE", tipAll = "TIP_SEPARATOR_SHAPE_ALL",
      shownOne = Separators, shownAll = AnyUnlocked(Separators) },
    { field = "hoverGlow", label = "HOVER_GLOW", kind = "check", half = true, look = "blocks",
      tip = "TIP_HOVER_GLOW", tipAll = "TIP_HOVER_GLOW_ALL" },
    { field = "valueGlide", label = "VALUE_GLIDE", kind = "check", half = true, look = "blocks",
      tip = "TIP_VALUE_GLIDE", tipAll = "TIP_VALUE_GLIDE_ALL" },
    -- (27/11) the glow's shape and color
    { field = "glowShape", label = "GLOW_SHAPE", kind = "list", choices = GlowShapeChoices, look = "blocks",
      tip = "TIP_GLOW_SHAPE", tipAll = "TIP_GLOW_SHAPE_ALL", shownOne = Glow, shownAll = AnyUnlocked(Glow) },
    { field = "glowColorMode", label = "GLOW_COLOR", kind = "list", choices = GlowColorChoices, look = "blocks",
      tip = "TIP_GLOW_COLOR", tipAll = "TIP_GLOW_COLOR_ALL", shownOne = Glow, shownAll = AnyUnlocked(Glow) },
}

-- The row of a field (look, kind, tips...)
function ns.LookRowOf(field)
    for _, spec in ipairs(ns.LOOK_ROWS) do
        if spec.field == field then return spec end
    end
end

-- A list for every block: "Mixed" first when the blocks differ
local function WithMixed(choices, mixed)
    return function()
        local list = {}
        if mixed() then list[1] = { key = "mixed", name = L.FONT_MIXED } end
        for _, item in ipairs(choices()) do list[#list + 1] = item end
        list.mayGrow = true
        return list
    end
end

-- Adds the rows of ns.LOOK_ROWS to box. all = true: every block (Style and layouts tab); otherwise
-- the selection of the Blocks tab (Cfg: its first block), through the usual block fields, so
-- Reset, Ctrl + Z and the pages with several blocks work as for any other setting.
-- The separators (rows flagged separatorBox) have a box of their own (2.1): only = "separators" adds
-- those rows alone, without it they are left out.
function Tools.AddLookRows(box, parent, all, Cfg, only)
    for _, spec in ipairs(ns.LOOK_ROWS) do
      if (spec.separatorBox and true or false) == (only == "separators") then
        local w
        local label, look = L[spec.label], spec.look
        if all then
            local field = spec.field
            local function get() return ns:AllBlocksField(field, look) end
            local function getFirst() return ns:AllBlocksField(field, look, true) end
            local function set(v)
                if v == "mixed" then return end
                ns:SetAllBlocksField(field, v, look)
                if spec.kind ~= "slider" then ns:RefreshOptions() end -- (a slider: not at each step)
            end
            local tip, shown = L[spec.tipAll], spec.shownAll
            if spec.kind == "list" then
                w = CreateDropdown(parent, label, WithMixed(spec.choices, function() return get() == nil end),
                    function() return get() or "mixed" end, set, shown, nil, tip)
            elseif spec.kind == "slider" then
                w = CreateSlider(parent, label, spec.min, spec.max, 1, getFirst, set, shown, tip)
            elseif spec.kind == "color" then
                w = Tools.CreateColor(parent, label, true, getFirst,
                    function(r, g, b, a) set({ r = r, g = g, b = b, a = a }) end, shown, tip)
            else
                w = CreateCheck(parent, label, function() return getFirst() and true or false end, set, shown, tip)
            end
        else
            local get, set = Tools.Field(spec.field)
            local tip = L[spec.tip]
            local shown = spec.shownOne and function() return spec.shownOne(Cfg()) end
            if spec.kind == "list" then
                w = CreateDropdown(parent, label, spec.choices, get, set, shown, nil, tip)
            elseif spec.kind == "slider" then
                w = CreateSlider(parent, label, spec.min, spec.max, 1, get, set, shown, tip)
            elseif spec.kind == "color" then
                local getC, setC = Tools.ColorField(spec.field)
                w = Tools.CreateColor(parent, label, true, getC, setC, shown, tip)
            else
                w = CreateCheck(parent, label, get, set, shown, tip)
            end
            w.field = spec.field
        end
        w.lookField = spec.field -- (tools/mock_run.lua: the same rows, in the same order, in both places)
        box.Add(w, { half = spec.half })
      end
    end
end
