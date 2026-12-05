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
