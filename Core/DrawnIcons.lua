-- Tessera's own block icons (2.1): simple white line drawings, one per block (Media/Icons, drawn by
-- tools/make_block_icons.py). The game tints them: with the block's text color, white, or the color
-- of the block's category (Icons setting: "Simple (text color)", "Simple (white)", "Color").
local _, ns = ...

local PATH = "Interface\\AddOns\\Tessera\\Media\\Icons\\"

-- category -> color (r, g, b), and the blocks of each category
local COLORS = {
    character = { 0.96, 0.78, 0.30 },
    progress = { 0.45, 0.80, 0.45 },
    forever = { 0.72, 0.55, 0.92 },
    system = { 0.42, 0.68, 0.95 },
    social = { 0.95, 0.50, 0.55 },
    world = { 0.30, 0.78, 0.72 },
    professions = { 0.93, 0.62, 0.30 },
}
local CATEGORIES = {
    character = { "gold", "bags", "durability", "xp", "level", "itemLevel", "speed", "regen", "stats", "talents",
        "rested", "pet", "weaponEnchant", "longBuffs", "corpse" },
    progress = { "quests", "reputation", "currency", "ammo", "goal", "reagents", "xpRate", "goldSession" },
    forever = { "weaponSkills", "legacy", "comprehension", "camping", "honor" },
    system = { "fps", "latency", "memory", "volume", "played", "streamer", "microMenu" },
    social = { "friends", "guild", "mail", "loot", "group", "whispers" },
    professions = { "profession1", "profession2", "cooking", "firstAid", "fishing" },
    world = { "time", "serverTime", "date", "coords", "zone", "subzone", "hearthstone", "instances", "reset" },
}
local categoryOf = {}
for category, keys in pairs(CATEGORIES) do
    for _, key in ipairs(keys) do categoryOf[key] = category end
end
ns.DRAWN_ICON_CATEGORY = categoryOf

-- file, r, g, b of the drawn icon of a block under its Icons setting; nil for the usual icon
-- (the setting is "classic", or this block has no drawing)
function ns.DrawnIcon(key, cfg)
    local set = cfg and cfg.iconSet
    local category = key and categoryOf[key]
    if not category or (set ~= "line" and set ~= "lineWhite" and set ~= "color") then return nil end
    if set == "color" then
        local c = COLORS[category]
        return PATH .. key .. ".tga", c[1], c[2], c[3]
    end
    if set == "lineWhite" then return PATH .. key .. ".tga", 1, 1, 1 end
    local r, g, b = ns.TextTint(cfg)
    return PATH .. key .. ".tga", r, g, b
end

-- Icon background (2.2): a filled shape behind the icon, drawn under the icon frame. Shapes:
-- round (a disc), square, rounded (a square with soft corners); "none" removes it. Its color is
-- chosen by iconBgColorMode: custom (iconBgColor, with its opacity), class, or the block's category
-- color (the one of the Color icons). The opacity of iconBgColor applies to class and category too.
local MEDIA = "Interface\\AddOns\\Tessera\\Media\\Looks\\"
local BG_TEXTURE = {
    round = MEDIA .. "hd_disc",
    square = "Interface\\Buttons\\WHITE8X8",
    rounded = MEDIA .. "bg_rounded",
}
function ns.StyleIconBg(f, cfg)
    local shape = cfg.iconBg or "none"
    local texture = BG_TEXTURE[shape]
    local icon = f.icon
    if not texture or not icon or not icon:IsShown() then
        if f.iconBg then f.iconBg:Hide() end
        return
    end
    if not f.iconBg then f.iconBg = f:CreateTexture(nil, "ARTWORK", nil, -2) end
    local bg = f.iconBg
    bg:SetTexture(texture)
    bg:SetTexCoord(0, 1, 0, 1)
    bg:ClearAllPoints()
    bg:SetAllPoints(icon)
    local c = cfg.iconBgColor or {}
    local a = c.a or 0.6
    local r, g, b = c.r or 0, c.g or 0, c.b or 0
    local mode = cfg.iconBgColorMode
    if mode == "class" then
        local cc = ns:GetClassColor(a)
        if cc then r, g, b = cc.r, cc.g, cc.b end
    elseif mode == "category" then
        local color = COLORS[categoryOf[f.key]]
        if color then r, g, b = color[1], color[2], color[3] end
    end
    bg:SetVertexColor(r, g, b, a)
    bg:Show()
end
