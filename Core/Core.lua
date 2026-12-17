-- Tessera - Core.lua
-- ===========================================================================
-- Heart of the addon. Tessera shows small movable "blocks" on screen: data
-- blocks (gold, bags, FPS, time...) and launcher blocks (buttons that open
-- something). This file owns everything those blocks have in common.
--
-- Main responsibilities:
--   * Shared namespace `ns` (module registry, frames, runtime state) and Print.
--   * Media lists (backgrounds, borders, fonts), from the game itself and from
--     LibSharedMedia when another addon (e.g. FlareUI) provides some.
--   * Frame skinning (modern Blizzard nine-slice atlases or classic backdrops).
--   * Saved variables (TesseraDB): profiles, per-block defaults, account-wide
--     settings.
--   * Block creation, styling, visibility, text/icon updates, mouse handlers.
--   * Positioning: snapping to other blocks and to an optional grid.
--   * The default layout created on first install (a compact bar at the top).
--   * Event handling, the periodic update timer, slash commands and the
--     minimap / addon compartment button.
--
-- Related files (loaded after this one, see Tessera.toc):
--   Themes.lua       visual themes (ApplyThemeToCfg, theme previews).
--   Merge.lua        docking/merging blocks into groups, drag handling and the
--                    border seams drawn where merged blocks meet
--                    (AnchorDocked, FindDock, GetSubtree, Reroot, RequestLayout).
--   SecureClicks.lua secure click overlays, needed for actions that would be
--                    blocked (tainted) when triggered from insecure addon code.
--   Changelog.lua    version history shown in the options "Version" tab.
--   Modules.lua      data block definitions (registered with ns:RegisterModule).
--   Launchers.lua    launcher blocks (ns.launcherModule).
--   Broker.lua       DataBroker: other addons' data objects shown as blocks
--                    (ns.brokerModule), Tessera's blocks published as data
--                    objects, and the DataBroker mode.
--   Options.lua      the options window, welcome screen and debug report.
--   Locales/         translated strings, exposed as ns.L.
-- ===========================================================================

local ADDON, ns = ...
-- Tessera's confirmation dialogs, shown in its own window (Options/OptionsDialog.lua)
ns.Dialogs = {}
local L = ns.L

ns.modules = {}
ns.order = {}
ns.LocalizeList(ns.modules, "clickHint") -- clickHintKey -> clickHint, see Locales/Language.lua
ns.frames = {}
ns.errors = {}
ns.state = { inCombat = false, inInstance = false }

local DEFAULT_PROFILE = "Default"
local LAUNCHER_PREFIX = "launcher:"
ns.DEFAULT_PROFILE = DEFAULT_PROFILE
ns.LAUNCHER_PREFIX = LAUNCHER_PREFIX

-- Width of a block's text. The game measures inline textures (|T file:h:w:x:y|t, e.g. the
-- coin icons after gold amounts) badly: the icons spilled over the next block. Text with
-- textures is measured without them (on a hidden string with the same font), then each
-- texture adds its own width (w, or h when w is 0) and its horizontal offset.
local measure
local iconsWidth, iconsCount, lastOffset -- filled by AddIconWidth, read right after the gsub
local function AddIconWidth(spec)
    local _, h, w, x = spec:match("^([^:]*):?(%-?%d*):?(%-?%d*):?(%-?%d*)")
    h, w, x = tonumber(h) or 0, tonumber(w) or 0, tonumber(x) or 0
    if w == 0 then w = h end
    -- measured in game (29/10): each icon takes about 3 px more than its size and offset
    iconsWidth = iconsWidth + math.max(0, w) + math.max(0, x) + 3
    iconsCount, lastOffset = iconsCount + 1, math.max(0, x)
    return ""
end
function ns.TextWidth(fontString, text)
    local plain = (fontString.GetUnboundedStringWidth and fontString:GetUnboundedStringWidth())
        or fontString:GetStringWidth() or 0
    if type(text) ~= "string" or not text:find("|T", 1, true) then return plain, 0 end
    iconsWidth, iconsCount, lastOffset = 0, 0, 0
    local stripped = text:gsub("|T([^|]*)|t", AddIconWidth)
    local icons = iconsWidth
    -- the game draws each icon about 3 px wider than it measures it, and the last one past its
    -- offset; it centers or right-aligns with its own measure, so the text goes that far right (6/12)
    local drawnPast = iconsCount * 3 + lastOffset
    if not measure and CreateFrame and UIParent then
        measure = UIParent:CreateFontString(nil, "BACKGROUND")
        measure:Hide()
    end
    local font, size, flags
    if fontString.GetFont then font, size, flags = fontString:GetFont() end
    if not (measure and font) then return plain + icons, drawnPast end
    measure:SetFont(font, size, flags)
    measure:SetText(stripped)
    local textW = (measure.GetUnboundedStringWidth and measure:GetUnboundedStringWidth()) or measure:GetStringWidth() or 0
    return math.max(plain, textW + icons), drawnPast
end

-- Chat output. In quiet mode nothing is printed, except in reply to a typed
-- command (/tessera ...) or in debug mode.
local function Print(msg)
    if ns.sv and ns.sv.quiet and not ns.inCommand and not ns.debug then return end
    print("|cff33aaffTessera|r : " .. msg)
end
ns.Print = Print

-- Streamer mode (account-wide): blocks and tooltips hide other players' names, your
-- other characters, your realm, your guild's name and your gold, for streams and videos
ns.HIDDEN = "***"
-- Streamer mode on; with a kind, whether that kind of information is hidden. Each kind has its
-- checkbox in the Streamer block's own settings (all on by default): "players" (other players'
-- names, notes, zones), "alts" (your other characters), "guild" (its name, message of the day and
-- emblem), "gold" (your gold and money amounts)
local STREAMER_FIELDS = { players = "streamerPlayers", alts = "streamerAlts", guild = "streamerGuild", gold = "streamerGold" }
function ns:IsStreamer(kind)
    if not (self.sv ~= nil and self.sv.streamerMode == true) then return false end
    if kind == nil then return true end
    local cfg = self.db and self.db.blocks and self.db.blocks.streamer
    return not (cfg and cfg[STREAMER_FIELDS[kind] or ""] == false)
end

function ns:SetStreamerMode(on)
    if not self.sv then return end
    self.sv.streamerMode = on and true or nil
    Print(on and ns.L.STREAMER_ON_MSG or ns.L.STREAMER_OFF_MSG)
    if self.built then self:UpdateAll() end
    if self.RefreshOptions then self:RefreshOptions() end
end

---------------------------------------------------------------------------
-- Media shipped with the game
---------------------------------------------------------------------------
ns.backgrounds = {
    { key = "none",       nameKey = "MEDIA_NONE" },
    { key = "solid",      nameKey = "MEDIA_SOLID",       file = "Interface\\Buttons\\WHITE8X8" },
    { key = "tooltip",    nameKey = "MEDIA_TOOLTIP",     file = "Interface\\Tooltips\\UI-Tooltip-Background" },
    { key = "dialog",     nameKey = "MEDIA_DIALOG",      file = "Interface\\DialogFrame\\UI-DialogBox-Background" },
    { key = "dialogDark", nameKey = "MEDIA_DIALOG_DARK", file = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark" },
    { key = "marble",     nameKey = "MEDIA_MARBLE",      file = "Interface\\FrameGeneral\\UI-Background-Marble", tile = true },
    { key = "rock",       nameKey = "MEDIA_ROCK",        file = "Interface\\FrameGeneral\\UI-Background-Rock", tile = true },
}

-- Border fields:
--   insetRatio: share of the border thickness that overlaps the background.
--   reach: length of the seam patch at inner corners of merged blocks (Merge.lua).
--   size: native border thickness in pixels.
ns.borders = {
    { key = "none",    nameKey = "MEDIA_NONE" },
    { key = "solid",   nameKey = "MEDIA_SOLID",   file = "Interface\\Buttons\\WHITE8X8", insetRatio = 1, reach = 1, size = 1 },
    { key = "tooltip", nameKey = "MEDIA_TOOLTIP", file = "Interface\\Tooltips\\UI-Tooltip-Border", insetRatio = 0.25, reach = 0.15, size = 16 },
    { key = "dialog",  nameKey = "MEDIA_DIALOG",  file = "Interface\\DialogFrame\\UI-DialogBox-Border", insetRatio = 0.35, reach = 0.23, size = 32 },
    { key = "gold",    nameKey = "MEDIA_GOLD",    file = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border", insetRatio = 0.35, reach = 0.2, size = 32 },
    -- Modern tooltip (Retail and Forever): Blizzard's atlas-based nine-slice frame
    -- The game's own art: gold on WoW Forever, silver on Retail
    { key = "modernTooltip", nameKey = "MEDIA_MODERN_TOOLTIP", nineSlice = "TooltipDefaultLayout", reach = 0.33, size = 16 },
    -- The same frame without its color (grey), tinted by the border color: silver on WoW Forever
    { key = "modernTooltipGrey", nameKey = "MEDIA_MODERN_TOOLTIP_GREY", nineSlice = "TooltipDefaultLayout", desaturate = true,
      reach = 0.33, size = 16 },
    -- 2.0 styles: Tessera's own rounded drawings (Core/Looks.lua); size = corner size
    { key = "hdLine",   nameKey = "MEDIA_HD_LINE",   hd = "hd_line",   reach = 0.35, size = 10 },
    { key = "hdDouble", nameKey = "MEDIA_HD_DOUBLE", hd = "hd_double", reach = 0.35, size = 10 },
    { key = "hdRune",   nameKey = "MEDIA_HD_RUNE",   hd = "hd_rune",   reach = 0.35, size = 10 },
}

ns.LocalizeList(ns.backgrounds, "name")
ns.LocalizeList(ns.borders, "name")

ns.fonts = {
    { key = "friz",     name = "Friz Quadrata", file = "Fonts\\FRIZQT__.TTF" },
    { key = "arial",    name = "Arial Narrow",  file = "Fonts\\ARIALN.TTF" },
    -- Morpheus draws small letters: shown 2 points larger to read like the others
    { key = "morpheus", name = "Morpheus",      file = "Fonts\\MORPHEUS.TTF", sizeBoost = 2 },
    { key = "skurri",   name = "Skurri",        file = "Fonts\\SKURRI.TTF" },
    -- Accessibility fonts shipped with Tessera (licenses: Licenses folder and the About tab).
    -- share = true: also offered to other addons through LibSharedMedia (ns:ShareFonts)
    { key = "atkinson",     name = "Atkinson Hyperlegible",      share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\AtkinsonHyperlegibleNext-Regular.ttf" },
    { key = "atkinsonbold", name = "Atkinson Hyperlegible Bold", share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\AtkinsonHyperlegibleNext-Bold.ttf" },
    { key = "opendyslexic",     name = "OpenDyslexic",      share = true, scripts = {"latin", "greek", "cyrillic"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\OpenDyslexic-Regular.otf" },
    { key = "opendyslexicbold", name = "OpenDyslexic Bold", share = true, scripts = {"latin", "greek", "cyrillic"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\OpenDyslexic-Bold.otf" },
    { key = "luciole",     name = "Luciole",      share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Luciole-Regular.ttf" },
    { key = "luciolebold", name = "Luciole Bold", share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Luciole-Bold.ttf" },
    { key = "lexend", name = "Lexend", share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Lexend-Regular.ttf" },
    { key = "lexendbold", name = "Lexend Bold", share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Lexend-Bold.ttf" },
    { key = "andika", name = "Andika", share = true, scripts = {"latin", "cyrillic"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Andika-Regular.ttf" },
    { key = "andikabold", name = "Andika Bold", share = true, scripts = {"latin", "cyrillic"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Andika-Bold.ttf" },
    { key = "inclusivesans", name = "Inclusive Sans", share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\InclusiveSans-Regular.ttf" },
    { key = "inclusivesansbold", name = "Inclusive Sans Bold", share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\InclusiveSans-Bold.ttf" },
    -- fonts of the 2.0 styles (blue rune: Cinzel, silver: Inter), also free to pick
    { key = "cinzel", name = "Cinzel", share = true, scripts = {"latin"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Cinzel-Bold.ttf" },
    { key = "inter", name = "Inter", share = true, scripts = {"latin", "greek", "cyrillic"},
      file = "Interface\\AddOns\\Tessera\\Media\\Fonts\\Inter-SemiBold.ttf" },
}

---------------------------------------------------------------------------
-- Frames of known interface addons, treated like Blizzard's own frames: Tessera
-- warns when a block covers one (Layers) and blocks snap to the ones marked snap.
-- One entry per addon: the prefix of its global frame names, and for each frame
-- (name without the prefix) the plain-name key used in the overlap question.
-- Only names read in the interface's own code (never guessed); a missing frame is skipped.
ns.KNOWN_UI_FRAMES = {
    { prefix = "FlareUI_", frames = {
        XPBar = { label = "EM_XP_BAR", snap = true }, Buffs = { label = "EM_BUFFS" },
        Debuffs = { label = "EM_BUFFS" }, ObjectiveTracker = { label = "EM_OBJECTIVES" },
        UF_Player = { label = "EM_UNIT_FRAMES" }, UF_Target = { label = "EM_UNIT_FRAMES" },
        UF_Focus = { label = "EM_UNIT_FRAMES" }, UF_Pet = { label = "EM_UNIT_FRAMES" },
        -- FlareUI 4.0: target of target and of focus, party, raid and boss frames
        UF_TargetOfTarget = { label = "EM_UNIT_FRAMES" }, UF_TargetOfFocus = { label = "EM_UNIT_FRAMES" },
        Party = { label = "EM_UNIT_FRAMES" }, Raid = { label = "EM_UNIT_FRAMES" }, Boss = { label = "EM_UNIT_FRAMES" },
        UF_PlayerCastBar = { label = "EM_CAST_BAR" }, Totems = { label = "EM_TOTEMS" },
        Toasts = { label = "EM_TOASTS" }, LootRolls = { label = "EM_LOOT_ROLLS" },
    } },
    -- EllesmereUI 9.6 (names read in its code; a module turned off has no frame)
    { prefix = "EllesmereUI", frames = {
        UnitFrames_Player = { label = "EM_UNIT_FRAMES" }, UnitFrames_Target = { label = "EM_UNIT_FRAMES" },
        UnitFrames_Focus = { label = "EM_UNIT_FRAMES" }, UnitFrames_Pet = { label = "EM_UNIT_FRAMES" },
        UnitFrames_TargetTarget = { label = "EM_UNIT_FRAMES" }, UnitFrames_FocusTarget = { label = "EM_UNIT_FRAMES" },
        PlayerAuraBars_Buffs = { label = "EM_BUFFS" }, PlayerAuraBars_Debuffs = { label = "EM_BUFFS" },
        QTBackground = { label = "EM_OBJECTIVES" }, MicroMenu = { label = "EM_MENU" },
    } },
    { prefix = "ERB_", frames = { CastBarFrame = { label = "EM_CAST_BAR" } } },
    -- DaylightUI 1.6 (names read in its code; its XP bar has no frame of its own, it lives in the info panel)
    { prefix = "DaylightUI", frames = {
        Frame_player = { label = "EM_UNIT_FRAMES" }, Frame_target = { label = "EM_UNIT_FRAMES" },
        Frame_targettarget = { label = "EM_UNIT_FRAMES" }, Frame_pet = { label = "EM_UNIT_FRAMES" },
        Frame_focus = { label = "EM_UNIT_FRAMES" },
        Buffs = { label = "EM_BUFFS" }, Debuffs = { label = "EM_BUFFS" },
        QuestTracker = { label = "EM_OBJECTIVES" }, Chat = { label = "EM_CHAT" },
        InfoPanel = { label = "EM_INFO_PANEL" }, DataBar = { label = "EM_INFO_PANEL" },
    } },
    -- ElvUI 16 (names read in its code). Some names carry no prefix: only with ElvUI loaded
    { addon = "ElvUI", prefix = "", frames = {
        ElvUF_Player = { label = "EM_UNIT_FRAMES" }, ElvUF_Target = { label = "EM_UNIT_FRAMES" },
        ElvUF_TargetTarget = { label = "EM_UNIT_FRAMES" }, ElvUF_Focus = { label = "EM_UNIT_FRAMES" },
        ElvUF_Pet = { label = "EM_UNIT_FRAMES" },
        ElvUIPlayerBuffs = { label = "EM_BUFFS" }, ElvUIPlayerDebuffs = { label = "EM_BUFFS" },
        ElvUI_ExperienceBar = { label = "EM_XP_BAR", snap = true }, ElvUI_ReputationBar = { label = "EM_XP_BAR" },
        ElvUI_MinimapHolder = { label = "EM_MINIMAP" }, ObjectiveFrameHolder = { label = "EM_OBJECTIVES" },
        LeftChatPanel = { label = "EM_CHAT" }, RightChatPanel = { label = "EM_CHAT" },
        ElvUI_MicroBar = { label = "EM_MENU" }, ElvUI_StanceBar = { label = "EM_ACTION_BARS" },
        ElvUI_BarPet = { label = "EM_ACTION_BARS" },
    } },
}
-- ElvUI's action bars: ElvUI_Bar1 to ElvUI_Bar15
for i = 1, 15 do ns.KNOWN_UI_FRAMES[#ns.KNOWN_UI_FRAMES].frames["ElvUI_Bar" .. i] = { label = "EM_ACTION_BARS" } end
-- GW2 UI 12.0 (names read in its code)
table.insert(ns.KNOWN_UI_FRAMES, { addon = "GW2_UI", prefix = "", frames = {
    GwPlayerUnitFrame = { label = "EM_UNIT_FRAMES" }, GwTargetUnitFrame = { label = "EM_UNIT_FRAMES" },
    GwFocusUnitFrame = { label = "EM_UNIT_FRAMES" }, GwPlayerPetFrame = { label = "EM_UNIT_FRAMES" },
    GwPlayerPowerBar = { label = "EM_UNIT_FRAMES" }, GwPlayerClassPower = { label = "EM_UNIT_FRAMES" },
    GwQuestTracker = { label = "EM_OBJECTIVES" }, GwExperienceFrame = { label = "EM_XP_BAR", snap = true },
    Gw2MicroBarFrame = { label = "EM_MENU" }, GwStanceBar = { label = "EM_ACTION_BARS" },
    GwTotemBar = { label = "EM_TOTEMS" },
} })

---------------------------------------------------------------------------
-- First-run windows of other interfaces (setup guide, tour): Tessera's own popups wait for
-- them to close, then follow. Names read in each addon's code (docs/etudes/SOURCES.md).
---------------------------------------------------------------------------
ns.FIRST_RUN_WINDOWS = {
    "DaylightUIInstaller", "DaylightUITour", "DaylightUITourAsk", -- DaylightUI
    "FlareUI_Tour", "FlareUI_Welcome",                             -- FlareUI
    "ElvUIInstallFrame", "PluginInstallFrame", "ElvUITutorialWindow", -- ElvUI
    "EUIFirstInstallPopup",                                        -- EllesmereUI
    "GwWelcomePage",                                               -- GW2 UI
}
local WAIT_POLL, WAIT_SETTLE, WAIT_MAX = 2, 2, 1800 -- seconds: check, pause after a close, give up

-- True while one of those windows is open
function ns:OtherUIBusy()
    for _, name in ipairs(self.FIRST_RUN_WINDOWS) do
        local f = _G[name]
        if type(f) == "table" and type(f.IsShown) == "function" then
            local ok, shown = pcall(f.IsShown, f)
            if ok and shown then return true end
        end
    end
    return false
end

-- Runs fn at once when no such window is open; otherwise when the last one has closed and
-- stayed closed for a moment (a tour often follows a setup guide). Gives up waiting after 30 minutes.
function ns:WhenOtherUIFree(fn)
    local waited, sawBusy = 0, false
    local function Step()
        if ns:OtherUIBusy() and waited < WAIT_MAX then
            waited, sawBusy = waited + WAIT_POLL, true
            C_Timer.After(WAIT_POLL, Step)
        elseif sawBusy then
            sawBusy = false
            C_Timer.After(WAIT_SETTLE, Step)
        else
            fn()
        end
    end
    Step()
end

-- Calls fn(frame, info) for every existing frame of ns.KNOWN_UI_FRAMES
function ns:ForEachKnownUIFrame(fn)
    local loaded = C_AddOns and C_AddOns.IsAddOnLoaded
    for _, ui in ipairs(self.KNOWN_UI_FRAMES) do
        local skip = ui.addon and not (loaded and loaded(ui.addon))
        for short, info in pairs(skip and {} or ui.frames) do
            local f = _G[ui.prefix .. short]
            if type(f) == "table" and f.GetRect and not (f.IsForbidden and f:IsForbidden()) then fn(f, info) end
        end
    end
end

-- Media from other addons (FlareUI, etc.) via LibSharedMedia, if present
---------------------------------------------------------------------------
local BUILTIN = { background = ns.backgrounds, border = ns.borders, font = ns.fonts }
-- Saved media keys starting with this prefix refer to a LibSharedMedia entry
local LSM_PREFIX = "lsm:"
ns.LSM_PREFIX = LSM_PREFIX -- media from LibSharedMedia (checked on import, Profiles.lua)

-- Returns LibSharedMedia if some addon loaded it (silent = true: no error if missing)
function ns:GetLSM()
    return LibStub and LibStub("LibSharedMedia-3.0", true)
end

-- Normalizes a texture path so the same file is detected under any spelling
local function NormalizePath(path)
    return type(path) == "string" and path:gsub("/", "\\"):lower() or path
end

-- Gap between border and background, depending on the border image
local function LSMInsetRatio(file)
    if type(file) == "string" and file:find("FlareUI%-Thin") then
        return 3 / 8  -- FlareUI: 8 px Thin border, 3 px gap
    end
    return 3 / 16     -- FlareUI: 16 px borders, 3 px gap
end

-- Offers Tessera's own fonts to other addons (ElvUI, Details, WeakAuras...) when some addon
-- already loaded LibSharedMedia. A name another addon registered first is left alone.
function ns:ShareFonts()
    local LSM = self:GetLSM()
    if not (LSM and LSM.Register) then return end
    for _, item in ipairs(ns.fonts) do
        if item.share then pcall(LSM.Register, LSM, "font", item.name, item.file) end
    end
end

-- Value of a field shared by all the blocks (nil when they differ), as "All blocks" in the
-- Blocks tab sees it. The font: the Accessibility tab's Font setting is the same as "Font"
-- under "All blocks", so each follows the other (also "Corners" in the Look tab, 2.0).
-- look = true: a setting of the style's look (Corners): blocks whose style is locked keep
-- theirs, spacers follow (the styles give them the same frame)
-- look = "icons" or "blocks" (the Style box, 27/11): the same, without the spacers (no icon,
-- no value, no separator of their own), so they do not make the setting look mixed
local function Counts(self, key, cfg, look)
    if not cfg then return false end
    if type(look) == "string" and self.IsSpacerKey(key) then return false end
    if look then return not cfg.styleLocked end
    -- spacers keep their own look: "All blocks" does not change them
    return not self.IsSpacerKey(key)
end
-- (first = true: the first block's value even when they differ, for a slider or a check)
function ns:AllBlocksField(field, look, first)
    local value
    for _, key in ipairs(self:GetBlockKeys()) do
        local cfg = self.db.blocks[key]
        if Counts(self, key, cfg, look) then
            if value ~= nil and cfg[field] ~= value then return first and value or nil end
            value = cfg[field]
        end
    end
    return value
end
function ns:AllBlocksFont() return self:AllBlocksField("font") end

-- Sets a field of all the blocks (what "All blocks" does in the Blocks tab), also for blocks
-- and launchers created later
local function CopyOf(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in pairs(value) do copy[k] = v end
    return copy
end
function ns:SetAllBlocksField(field, value, look)
    for _, key in ipairs(self:GetBlockKeys()) do
        local cfg = self.db.blocks[key]
        if Counts(self, key, cfg, look) then
            cfg[field] = CopyOf(value) -- (a color table is never shared between blocks)
            self:ApplyStyle(key)
        end
    end
    self.db.groupDefaults[field] = CopyOf(value)
    self.db.launcherDefaults[field] = CopyOf(value)
end
function ns:SetAllBlocksFont(value) self:SetAllBlocksField("font", value) end

-- Menu text of a media entry: its name, then in grey the alphabets it covers (set for
-- Tessera's own fonts only, measured on the font files: other fonts show no note)
function ns:MediaLabel(opt)
    if not opt.scripts then return opt.name end
    local texts = { latin = L.SCRIPT_LATIN, greek = L.SCRIPT_GREEK, cyrillic = L.SCRIPT_CYRILLIC }
    local names = {}
    for _, script in ipairs(opt.scripts) do
        table.insert(names, texts[script] or script)
    end
    return opt.name .. "  |cff999999(" .. table.concat(names, ", ") .. ")|r"
end

-- Full list for one media kind: the game's media, then LibSharedMedia's
-- (files already listed are skipped to avoid duplicates)
function ns:GetMediaList(kind)
    local list, known = {}, {}
    for _, item in ipairs(BUILTIN[kind]) do
        table.insert(list, item)
        if item.file then known[NormalizePath(item.file)] = true end
    end
    local LSM = self:GetLSM()
    if LSM then
        for _, name in ipairs(LSM:List(kind)) do
            local file = LSM:Fetch(kind, name, true)
            if file and not known[NormalizePath(file)] then
                known[NormalizePath(file)] = true
                table.insert(list, { key = LSM_PREFIX .. name, name = name })
            end
        end
    end
    -- other addons can add media at any time: the options show it as a plain list, never ◄ ►
    list.mayGrow = true
    return list
end

-- The eight border pieces (corners and edges) of a frame's nine-slice / backdrop
ns.EDGE_PIECES = {
    "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
    "TopEdge", "BottomEdge", "LeftEdge", "RightEdge",
}

-- Frame skin (block or options window): "modern" (Blizzard atlases),
-- "backdrop" (classic textures) or "none". Both systems use the same texture
-- pieces; when switching systems we reset them so nothing of the old one is
-- left over (edge tiling, positions, colors).
local ALL_PIECES = {
    "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
    "TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center",
}

-- Clears every skin piece of a frame back to a blank, hidden state
local function ResetPieces(frame)
    for _, name in ipairs(ALL_PIECES) do
        local piece = frame[name]
        if piece then
            piece:ClearAllPoints()
            piece:SetTexture(nil)
            piece:SetTexCoord(0, 1, 0, 1)
            if piece.SetHorizTile then piece:SetHorizTile(false) end
            if piece.SetVertTile then piece:SetVertTile(false) end
            piece:SetVertexColor(1, 1, 1, 1)
            piece:Hide()
        end
    end
end

-- Unpacks a color given as {r=,g=,b=,a=} or {1,2,3,4}; missing values default to 1
local function Rgba(c)
    if not c then return 1, 1, 1, 1 end
    return c.r or c[1] or 1, c.g or c[2] or 1, c.b or c[3] or 1, c.a or c[4] or 1
end

-- Applies a skin to a frame. spec.kind is "modern" (spec.layout = nine-slice
-- layout name), "backdrop" (spec.info = backdrop table), "hd" (2.0 styles, see
-- ns.ApplyHDSkin in Core/Looks.lua) or "none"; spec.border
-- and spec.bg are colors. Returns the border thickness for "modern" skins
-- (used to compute insets and seams), 0 otherwise.
-- Expansion frame art (The War Within, Midnight): one sliced border atlas over a tiled
-- background atlas, as Blizzard draws its own windows of those expansions
local function AtlasArt(frame, spec)
    if not frame.tesseraArtBg then
        -- a solid base under the tile: the expansion's background tile is partly see-through,
        -- and the game's texts behind the window showed through it
        frame.tesseraArtBase = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
        frame.tesseraArtBg = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
        frame.tesseraArtBorder = frame:CreateTexture(nil, "BORDER", nil, 7)
    end
    local base, bgTex, border = frame.tesseraArtBase, frame.tesseraArtBg, frame.tesseraArtBorder
    if not spec then base:Hide(); bgTex:Hide(); border:Hide(); return end
    base:ClearAllPoints()
    base:SetPoint("TOPLEFT", spec.bgInset or 8, -(spec.bgInset or 8))
    base:SetPoint("BOTTOMRIGHT", -(spec.bgInset or 8), spec.bgInset or 8)
    base:SetColorTexture(0.03, 0.025, 0.02, 1)
    base:Show()
    bgTex:ClearAllPoints()
    bgTex:SetPoint("TOPLEFT", spec.bgInset or 8, -(spec.bgInset or 8))
    bgTex:SetPoint("BOTTOMRIGHT", -(spec.bgInset or 8), spec.bgInset or 8)
    bgTex:SetAtlas(spec.bgAtlas, false)
    if bgTex.SetHorizTile then bgTex:SetHorizTile(true); bgTex:SetVertTile(true) end
    bgTex:SetVertexColor(Rgba(spec.bg))
    bgTex:Show()
    border:ClearAllPoints()
    border:SetAllPoints(frame)
    border:SetAtlas(spec.borderAtlas, false)
    border:Show()
end

function ns:ApplySkin(frame, spec)
    if spec.kind ~= "atlas" and frame.tesseraArtBg then AtlasArt(frame, nil) end
    -- 2.0 styles: their rounded fill is not one of the usual pieces (Core/Looks.lua)
    if spec.kind ~= "hd" and frame.tesseraHD then ns.HideHDSkin(frame) end
    -- DaylightUI draws its look on a child frame it keeps for good: hide it when the look changes
    if spec.kind ~= "daylight" and frame.tesseraDaylightShell then
        frame.tesseraDaylightShell:Hide()
    end
    if frame.skinKind and frame.skinKind ~= spec.kind then
        if frame.backdropInfo then frame:SetBackdrop(nil) end
        ResetPieces(frame)
    end
    frame.skinKind = spec.kind

    if spec.kind == "modern" then
        if frame.backdropInfo then frame:SetBackdrop(nil) end
        NineSliceUtil.ApplyLayoutByName(frame, spec.layout)
        for _, name in ipairs(ns.EDGE_PIECES) do
            local piece = frame[name]
            if piece then
                if piece.SetDesaturated then piece:SetDesaturated(spec.desaturate == true) end
                piece:SetVertexColor(Rgba(spec.border))
                piece:Show()
            end
        end
        if frame.Center then
            frame.Center:SetVertexColor(Rgba(spec.bg))
            frame.Center:SetShown(spec.showCenter ~= false)
        end
        -- Thickness: read from the corner's atlas info. Right after applying the
        -- layout, the corner's size may still be the previous theme's (or 0).
        local corner = frame.TopLeftCorner
        local atlas = corner and corner.GetAtlas and corner:GetAtlas()
        local info = atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
        if info and info.width and info.width > 0 then return info.width end
        return corner and corner:GetWidth() or 0
    elseif spec.kind == "atlas" then
        if frame.backdropInfo then frame:SetBackdrop(nil) end
        ResetPieces(frame)
        AtlasArt(frame, spec)
    elseif spec.kind == "hd" then
        -- 2.0 styles: rounded frame in 9 pieces (Core/Looks.lua); returns the corner size
        if frame.backdropInfo then frame:SetBackdrop(nil) end
        return ns.ApplyHDSkin(frame, spec)
    elseif spec.kind == "daylight" then
        if frame.backdropInfo then frame:SetBackdrop(nil) end
        ResetPieces(frame)
        -- the shell (shadow, rounded border, background) comes from DaylightUI's own API;
        -- the border thickness is the block's, the colors are the player's DaylightUI settings
        local api = self:GetDaylightAPI()
        local ok, shell = false, nil
        if api then
            ok, shell = pcall(api.Skin, frame, { borderPx = spec.borderPx, bgAlpha = spec.bgAlpha })
        end
        if ok and type(shell) == "table" and shell.Show then
            frame.tesseraDaylightShell = shell
            shell:Show()
        end
    elseif spec.kind == "backdrop" then
        frame:SetBackdrop(spec.info)
        if spec.info.bgFile then
            frame:SetBackdropColor(Rgba(spec.bg))
            if frame.Center then frame.Center:Show() end
        end
        if spec.info.edgeFile then
            frame:SetBackdropBorderColor(Rgba(spec.border))
            for _, name in ipairs(ns.EDGE_PIECES) do
                if frame[name] then frame[name]:Show() end
            end
        end
    else
        if frame.backdropInfo then frame:SetBackdrop(nil) end
        ResetPieces(frame)
    end
    return 0
end

-- Resolves a saved media key to its description table. "lsm:" keys are
-- looked up in LibSharedMedia; unknown keys fall back to the first entry.
function ns:FindMedia(kind, key)
    if type(key) == "string" and key:sub(1, #LSM_PREFIX) == LSM_PREFIX then
        local LSM = self:GetLSM()
        local file = LSM and LSM:Fetch(kind, key:sub(#LSM_PREFIX + 1), true)
        if file then
            -- Values tuned in game: FlareUI Thick and Frames 0.10, FlareUI Thin 0.4; otherwise the middle
            local reach = 0.5
            if type(file) == "string" then
                if file:find("FlareUI%-Thick") or file:find("FlareUI%-Frames") then reach = 0.10
                elseif file:find("FlareUI") then reach = 0.4 end
            end
            -- Native thickness: 8 px for FlareUI Thin (as in FlareUI), 16 px otherwise
            local size = (type(file) == "string" and file:find("FlareUI%-Thin")) and 8 or 16
            return { key = key, file = file, insetRatio = LSMInsetRatio(file), reach = reach, size = size }
        end
        -- Providing addon missing: fall back to a game media
        key = (kind == "font") and "friz" or "solid"
    end
    -- DaylightUI's own look (not in the lists: only its style sets it); without it, the plain one
    if key == "daylight" then
        local api = self:GetDaylightAPI()
        if kind == "border" and api then
            return { key = key, daylight = true, insetRatio = 0, reach = 0.5, size = 2 }
        elseif kind == "font" and api and type(api.Font) == "function" then
            local ok, file = pcall(api.Font)
            if ok and type(file) == "string" and file ~= "" then return { key = key, file = file } end
        end
        key = (kind == "font") and "arial" or "solid"
    end
    local list = BUILTIN[kind]
    for _, item in ipairs(list) do
        if item.key == key then return item end
    end
    return list[1]
end

-- DaylightUI's public API (version 1), or nil. Read through _G: it is another addon's global.
-- Only the calls its API.md promises are used: Skin, Font, Accent.
function ns:GetDaylightAPI()
    local dui = _G["DaylightUI"]
    local api = type(dui) == "table" and dui.API
    if type(api) == "table" and api.major == 1 and type(api.Skin) == "function" then return api end
end

-- True when FlareUI's media are registered (used to pick the FlareUI-style default layout)
function ns:HasFlareUIMedia()
    local LSM = self:GetLSM()
    return LSM and LSM:Fetch("border", "FlareUI Thin", true) ~= nil
end

---------------------------------------------------------------------------
-- Utilities
---------------------------------------------------------------------------
local function DeepCopy(src)
    if type(src) ~= "table" then return src end
    local t = {}
    for k, v in pairs(src) do t[k] = DeepCopy(v) end
    return t
end
ns.DeepCopy = DeepCopy

-- Fills missing values of dst from src (recursively), never overwriting existing ones
local function CopyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

-- Launcher blocks are stored under keys like "launcher:<id>"
function ns.IsLauncherKey(key)
    return type(key) == "string" and key:sub(1, #LAUNCHER_PREFIX) == LAUNCHER_PREFIX
end

-- DataBroker blocks (another addon's LibDataBroker object) use keys like "broker:<object name>"
local BROKER_PREFIX = "broker:"
ns.BROKER_PREFIX = BROKER_PREFIX
function ns.IsBrokerKey(key)
    return type(key) == "string" and key:sub(1, #BROKER_PREFIX) == BROKER_PREFIX
end

-- Launchers and DataBroker blocks pass every click on to the other addon
function ns.IsForwardingKey(key)
    return ns.IsLauncherKey(key) or ns.IsBrokerKey(key)
end

-- Sort key of a displayed name: lower case, accents removed ("Épuré" next to "Epic")
local ACCENTS = { ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
    ["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c",
    ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["À"] = "a", ["Ç"] = "c", ["Ô"] = "o", ["Î"] = "i" }
function ns.SortKey(name)
    local key = tostring(name)
    for accented, plain in pairs(ACCENTS) do key = key:gsub(accented, plain) end
    return key:lower()
end

-- A group can hang below (second row) or above (bottom bar) another block:
-- cfg.anchor.below / cfg.anchor.above = that block's key. Returns that key.
function ns.HangTarget(anchor)
    return anchor and (anchor.below or anchor.above) or nil
end

-- What makes the place of a block: its position (free point, dock, anchor) and, for
-- the first block of a group, the group's own settings (scale, frozen state, screen
-- edges, stretch, group look).
-- (2.3) with the group's fixed point (GroupPin.lua): the block that takes the head's seat
-- takes its fixed point too; "does not move the group" (pinIgnore) stays with its block
local PLACE_FIELDS = { "point", "dock", "anchor", "scale", "frozen", "edges", "stretch", "look", "pinH", "pinV", "pinAt" }

-- Takes a block out of its group, in the saved data only (no frame is touched):
--   * one of the blocks docked to it (its heir) takes its seat: the same dock, or the
--     group's place and settings if it headed the group. The heir is the block that
--     carried on its row, else the first one docked to it. The others follow the heir
--     (at the end of the row if the heir already has a block on that side);
--   * a row hanging on it hangs on the heir, or takes its place when it was alone;
--   * the block itself keeps its look and settings but has no place left.
-- Keys are walked in sorted order: the same data always gives the same result.
-- Damaged data (loops, docks to nothing) raises no error. Returns true when something changed.
-- Known limit: a block with several branches around it (three blocks docked to it on
-- different sides) can make two of them meet; the player moves one with the mouse.
function ns.LeaveGroupData(blocks, key)
    local me = type(blocks) == "table" and blocks[key]
    if type(me) ~= "table" then return false end
    local function Dock(cfg) return type(cfg) == "table" and type(cfg.dock) == "table" and cfg.dock or nil end
    local function Anchor(cfg) return type(cfg) == "table" and type(cfg.anchor) == "table" and cfg.anchor or nil end
    local keys = {}
    for k, cfg in pairs(blocks) do
        if k ~= key and type(k) == "string" and type(cfg) == "table" then keys[#keys + 1] = k end
    end
    table.sort(keys)
    -- the last block of the row that already leaves `to` on `side` (or `to` itself)
    local function RowEnd(to, side, mover)
        for _ = 1, #keys + 1 do
            local nextKey
            for _, k in ipairs(keys) do
                local d = Dock(blocks[k])
                if k ~= mover and d and d.to == to and d.side == side then nextKey = k break end
            end
            if not nextKey then break end
            to = nextKey
        end
        return to
    end
    local changed = false
    local myDock = Dock(me)
    local upTo = myDock and myDock.to ~= key and type(blocks[myDock.to]) == "table" and myDock.to or nil
    local dependents = {}
    for _, k in ipairs(keys) do
        local d = Dock(blocks[k])
        if d and d.to == key then dependents[#dependents + 1] = k end
    end
    local heir = dependents[1]
    if heir and upTo then
        for _, k in ipairs(dependents) do
            if blocks[k].dock.side == myDock.side then heir = k break end
        end
    end
    if not heir and not upTo and (me.point ~= nil or Anchor(me)) then
        -- alone in its row, but another row may hang on it: that row takes its place
        for _, k in ipairs(keys) do
            local a = Anchor(blocks[k])
            if a and (a.below == key or a.above == key) and not Dock(blocks[k]) then heir = k break end
        end
        if heir then
            for _, field in ipairs(PLACE_FIELDS) do blocks[heir][field] = ns.DeepCopy(me[field]) end
            blocks[heir].dock = nil
            changed = true
        end
    elseif heir then
        if upTo then
            blocks[heir].dock = { to = upTo, side = myDock.side }
        else
            for _, field in ipairs(PLACE_FIELDS) do blocks[heir][field] = ns.DeepCopy(me[field]) end
            blocks[heir].dock = nil
        end
        changed = true
        for _, k in ipairs(dependents) do
            if k ~= heir then
                blocks[k].dock.to = RowEnd(heir, blocks[k].dock.side, k)
            end
        end
    end
    if heir then
        -- damaged data (a loop): the place it takes must not hang on itself
        local a = Anchor(blocks[heir])
        if a and a.below == heir then a.below = nil end
        if a and a.above == heir then a.above = nil end
    end
    -- rows hanging on it now hang on the heir (never on themselves)
    for _, k in ipairs(keys) do
        local a = Anchor(blocks[k])
        if a then
            local target = heir or upTo
            if target == k then target = nil end
            if a.below == key then a.below = target changed = true end
            if a.above == key then a.above = target changed = true end
        end
    end
    for _, field in ipairs(PLACE_FIELDS) do
        if me[field] ~= nil then me[field] = nil changed = true end
    end
    return changed
end

-- A block that is turned off has no place: profiles made before 1.3 (and texts exported
-- from them) kept one, which left a gap in the bar. Does nothing the second time.
function ns.TidyRemovedBlocks(blocks)
    if type(blocks) ~= "table" then return false end
    local keys = {}
    for k, cfg in pairs(blocks) do
        if type(k) == "string" and type(cfg) == "table" and cfg.enabled == false then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local changed = false
    for _, k in ipairs(keys) do
        -- it had a place, so the player has had it on screen: its look is the player's
        if ns.LeaveGroupData(blocks, k) then
            blocks[k].keepLook = true
            changed = true
        end
    end
    return changed
end

-- Spacer blocks (empty, separator line or free text) use keys like "spacer:<n>"
local SPACER_PREFIX = "spacer:"
ns.SPACER_PREFIX = SPACER_PREFIX
function ns.IsSpacerKey(key)
    return type(key) == "string" and key:sub(1, #SPACER_PREFIX) == SPACER_PREFIX
end

-- Threshold colors: 1 = good, 2 = warning, 3 = critical. Account-wide choice
-- (sv.levelPalette): "bright", "soft" (FlareUI's unit frame tones), "colorblind"
-- (blue / orange / purple) or nil = automatic: soft with a FlareUI style, bright otherwise.
ns.LEVEL_COLORS = { "4dff4d", "ffd933", "ff4d4d" }
local PALETTES = {
    bright = { "4dff4d", "ffd933", "ff4d4d" },
    -- FlareUI 2.1's "FlareUI" colour palette: health 0.15/0.82/0.15, neutral 0.93/0.78/0.25,
    -- hostile 0.87/0.27/0.27
    soft = { "26d126", "edc740", "de4545" },
    colorblind = { "4da6ff", "ffb000", "c060ff" },
}
function ns:GetLevelPalette()
    local sv = self.sv
    if not sv then return "bright" end
    -- before 1.0.0 the colorblind palette was a checkbox
    if sv.colorblind then sv.levelPalette, sv.colorblind = "colorblind", nil end
    return sv.levelPalette or "auto"
end
function ns:ApplyLevelPalette()
    local key = self:GetLevelPalette()
    if key == "auto" then
        local theme = self.db and self.GetTheme and self:GetTheme()
        key = (ns.IsFlareTheme and ns.IsFlareTheme(theme)) and "soft" or "bright"
    end
    for i, hex in ipairs(PALETTES[key] or PALETTES.bright) do ns.LEVEL_COLORS[i] = hex end
    -- "soft" also tones the class colors down (the colorblind palette leaves them as they are)
    ns.softColors = (key == "soft") or nil
end

-- r, g, b of a class ("WARRIOR"...): the game's class colors, as FlareUI uses them.
-- With the soft colors (General tab) they are 15% darker, the way they look on FlareUI's
-- textured bars. nil for an unknown class.
local SOFT_CLASS = 0.85
function ns:ClassColorRGB(class)
    local c = class and ((C_ClassColor and C_ClassColor.GetClassColor(class)) or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]))
    if not c then return nil end
    if ns.softColors then return c.r * SOFT_CLASS, c.g * SOFT_CLASS, c.b * SOFT_CLASS end
    return c.r, c.g, c.b
end

-- Color of the player's class (for the "class color" options). alpha: the opacity to keep
-- (e.g. the background's own opacity), 1 by default.
function ns:GetClassColor(alpha)
    local _, class = UnitClass("player")
    local r, g, b = self:ClassColorRGB(class)
    if r then return { r = r, g = g, b = b, a = alpha or 1 } end
end

-- Sets a texture from an icon spec: a file path / file ID, or a table
-- { file | atlas, coords, color }. 134400 is the "question mark" icon.
function ns:SetIcon(tex, icon)
    tex:SetVertexColor(1, 1, 1)
    tex:SetTexCoord(0, 1, 0, 1)
    if type(icon) ~= "table" then icon = { file = icon } end
    if tex.SetRotation then tex:SetRotation(icon.rotation or 0) end
    if icon.atlas then
        tex:SetAtlas(icon.atlas)
    else
        tex:SetTexture(icon.file or 134400)
        if icon.coords and #icon.coords >= 4 then
            tex:SetTexCoord(unpack(icon.coords))
        elseif type(icon.file) == "string" and icon.file:gsub("/", "\\"):lower():find("interface\\icons\\", 1, true) then
            tex:SetTexCoord(0.07, 0.93, 0.07, 0.93) -- crops the built-in frame of spell icons
        end
    end
    if icon.color then
        tex:SetVertexColor(icon.color[1] or 1, icon.color[2] or 1, icon.color[3] or 1)
    end
end

-- Icon frame, shape and color (Frame tab, "Icon" section), applied after SetIcon:
--   square: icon cropped (no built-in edge) inside a thin colored square
--   round:  icon cut into a circle inside a thin colored ring
--   black and white: desaturated icon
local CIRCLE_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
function ns:StyleIcon(f, cfg)
    local tex, shape = f.icon, cfg.iconShape or "none"
    -- HD icons (Core/Looks.lua): drawn over the icon, which stays in place for the layout
    local atlas, info = ns.HDIconAtlas(f.key, cfg)
    if atlas and tex:IsShown() then
        local c = cfg.iconBorderColor or {}
        if cfg.classColorIcon then c = self:GetClassColor(c.a) or c end
        ns.DrawHDIcon(f, cfg, atlas, info, c)
        if f.iconBorder then f.iconBorder:Hide() end
        return
    end
    ns.HideHDIcon(f)
    if tex.SetDesaturated then tex:SetDesaturated((cfg.iconDesaturate or cfg.monochrome) and true or false) end
    -- Tessera's own drawing (Core/DrawnIcons.lua): a white line icon the game tints; no drawing: the usual icon
    local drawn, dr, dg, db = ns.DrawnIcon(f.key, cfg)
    if drawn then
        tex:SetTexture(drawn)
        tex:SetTexCoord(0, 1, 0, 1)
        tex:SetVertexColor(dr, dg, db)
        if tex.SetDesaturated then tex:SetDesaturated(false) end
    end
    -- crop the icon's own edge when it gets a frame (only if it is not cropped already)
    if shape ~= "none" and tex.GetTexCoord then
        local l, t, _, _, _, _, r, b = tex:GetTexCoord()
        if l and r and b and l <= 0.01 and r >= 0.99 then
            local dx, dy = (r - l) * 0.08, (b - t) * 0.08
            tex:SetTexCoord(l + dx, r - dx, t + dy, b - dy)
        end
    end
    -- the frame: a colored texture just larger than the icon, behind it
    if not f.iconBorder then
        f.iconBorder = f:CreateTexture(nil, "ARTWORK", nil, -1)
        f.iconBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    end
    local border = f.iconBorder
    local edge = self:PixelSize(1, f)
    border:ClearAllPoints()
    border:SetPoint("TOPLEFT", tex, "TOPLEFT", -edge, edge)
    border:SetPoint("BOTTOMRIGHT", tex, "BOTTOMRIGHT", edge, -edge)
    local c = cfg.iconBorderColor or {}
    if cfg.classColorIcon then c = self:GetClassColor(c.a) or c end
    border:SetVertexColor(c.r or 0, c.g or 0, c.b or 0, c.a or 1)
    border:SetShown(shape ~= "none" and tex:IsShown())
    -- round: a circle mask on both the icon and its frame
    if f.CreateMaskTexture and tex.AddMaskTexture then
        if not f.iconMask then
            f.iconMask = f:CreateMaskTexture()
            if not f.iconMask then return end
            f.iconMask:SetTexture(CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            f.iconMask:SetAllPoints(tex)
            f.borderMask = f:CreateMaskTexture()
            f.borderMask:SetTexture(CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            f.borderMask:SetAllPoints(border)
        end
        local round = shape == "round"
        if round ~= (f.iconMasked or false) then
            if round then
                tex:AddMaskTexture(f.iconMask)
                border:AddMaskTexture(f.borderMask)
            else
                tex:RemoveMaskTexture(f.iconMask)
                border:RemoveMaskTexture(f.borderMask)
            end
            f.iconMasked = round
        end
    end
end

-- Places the tooltip below or above the block, toward the screen center
-- Tooltip size chosen in the General tab ("Tooltip size"), for block tooltips only.
-- GameTooltip is shared with the whole game: its own scale is remembered and given
-- back as soon as it hides, so other tooltips are never affected.
local tooltipBaseScale, tooltipHooked = {}, {}
local function ScaleTooltip(owner, tooltip)
    local scale = (owner and owner.key and ns.db and ns.db.tooltipScale) or 1
    if scale == 1 and not tooltipBaseScale[tooltip] then return end
    if not tooltipHooked[tooltip] then
        tooltipHooked[tooltip] = true
        tooltip:HookScript("OnHide", function(self)
            if tooltipBaseScale[self] then
                self:SetScale(tooltipBaseScale[self])
                tooltipBaseScale[self] = nil
            end
        end)
    end
    tooltipBaseScale[tooltip] = tooltipBaseScale[tooltip] or tooltip:GetScale()
    tooltip:SetScale(tooltipBaseScale[tooltip] * scale)
end

-- A blank line between two parts of a tooltip (title / info / help), unless the player turned
-- the spacing off. Returns true when it added the line. Used by every block's tooltip.
function ns.TooltipGap(tt)
    if ns.db and ns.db.tooltipSpacing == false then return false end
    tt:AddLine(" ")
    return true
end

function ns.AnchorTooltip(owner, tooltip)
    tooltip = tooltip or GameTooltip
    tooltip:SetOwner(owner, "ANCHOR_NONE")
    ScaleTooltip(owner, tooltip)
    ns.MoveTooltip(owner, tooltip)
end

-- Which side of the block a tooltip (or a list) opens on, from the block's "tooltip alignment" and
-- "tooltip position" settings: h is "LEFT", "RIGHT" or "" (centered), below is true under the block
local function TooltipSide(owner)
    -- center of the block in UIParent units (the block may have its own scale)
    local l, b, r, t = ns:GetRectUI(owner)
    if not l then return nil end
    local x, y = (l + r) / 2, (b + t) / 2
    local cfg = owner.key and ns.db and ns.db.blocks[owner.key]
    -- the block's "tooltip alignment" option: left edge, centered or right edge of the block;
    -- automatic keeps the edge on the side of the screen's middle where the block is
    local align = cfg and cfg.tooltipAlign
    local h = x > UIParent:GetWidth() / 2 and "RIGHT" or "LEFT"
    if align == "left" then h = "LEFT" elseif align == "right" then h = "RIGHT" elseif align == "center" then h = "" end
    -- the block's "tooltip position" option can force above or below
    local below = y > UIParent:GetHeight() / 2
    if cfg and cfg.tooltipAnchor == "top" then below = false end
    if cfg and cfg.tooltipAnchor == "bottom" then below = true end
    return h, below
end

-- Repositions an already-owned tooltip (also used when the block moves)
function ns.MoveTooltip(owner, tooltip)
    tooltip = tooltip or GameTooltip
    local h, below = TooltipSide(owner)
    if not h then return end
    tooltip:ClearAllPoints()
    if below then
        tooltip:SetPoint("TOP" .. h, owner, "BOTTOM" .. h, 0, -4)
    else
        tooltip:SetPoint("BOTTOM" .. h, owner, "TOP" .. h, 0, 4)
    end
end

-- Places a list that opens in place of the tooltip: the same side and alignment as the tooltip would
-- have (the block's own settings), a few pixels from the block like the tooltip
function ns.PlaceHoverList(list, owner)
    list:ClearAllPoints()
    local h, below = TooltipSide(owner)
    if not h then h, below = "LEFT", true end
    if below then
        list:SetPoint("TOP" .. h, owner, "BOTTOM" .. h, 0, -2)
    else
        list:SetPoint("BOTTOM" .. h, owner, "TOP" .. h, 0, 2)
    end
end

---------------------------------------------------------------------------
-- Default settings
---------------------------------------------------------------------------
-- Per-block settings (stored in profile.blocks[key])
local BLOCK_DEFAULTS = {
    enabled = true,
    keepLook = false, -- true once the block has been on screen: it keeps its own look when it comes back
    showLabel = false, -- icon + value, like the stock bar
    showIcon = true,
    showValue = true,       -- false: the icon alone (tooltip and clicks unchanged)
    tooltip = true,
    colorize = true,
    hideInCombat = false,
    hideInInstance = false,
    hideEmpty = true,       -- friends, guild: hidden when there is nothing to show
    timeSource = "auto",    -- time: auto (the one WoW does not display), local, server
    shiftClick = "chat",    -- Shift + click: none, chat, options, hide
    middleClick = "none",   -- middle click: none, open, chat, options, hide (+ module action)
    clock24 = true,         -- time blocks: 24-hour clock
    goldFormat = "full",    -- gold: full, gold, short
    progressBar = false,    -- background fills with the block's progress (XP, reputation...)
    alpha = 1,              -- opacity of the block
    fadeOut = false,        -- hidden (or faint) until the mouse is over its group
    fadeAlpha = 0,          -- opacity while faded out
    fadeShowCombat = true,  -- faded blocks are fully shown in combat
    alert = true,           -- flash when the block turns red, or when it appears (mail...)
    tooltipAnchor = "auto", -- tooltip: auto, top, bottom
    tooltipAlign = "auto",  -- tooltip: auto, left, center, right (against the block's edges)
    hideInVehicle = false,
    hideWhenResting = false, -- in an inn or a capital city
    classColorText = false,
    textShadow = false,      -- a soft black shadow under the text (with or without the outline)
    classColorBorder = false,
    classColorBg = false,        -- background in the class color (keeps its own opacity)
    classColorIcon = false,      -- icon frame in the class color
    classColorSeparator = false, -- lines between merged blocks in the class color
    iconSize = 0,             -- icon size in pixels, 0 = follows the block's height
    iconShape = "none",       -- icon frame: none (as is), square, round
    iconSet = "classic",      -- icons: "classic" (each block's own), "hd" (the game's big drawings
                              -- in a ring, Core/Looks.lua), "hdTint" (the same, in the text's color)
    iconBorderColor = { r = 0, g = 0, b = 0, a = 1 },
    iconDesaturate = false,   -- black and white icon
    separators = false,       -- thin line between merged blocks (see Merge.lua, DrawSeparators)
    separatorColor = { r = 0.8, g = 0.6, b = 0.34, a = 0.5 },
    separatorStyle = "line",  -- "diamond", "rune" or "dot": an ornament in place of the line (any style)
    hoverGlow = false,        -- the edge lights up under the mouse (Core/Looks.lua)
    glowColor = { r = 1, g = 0.85, b = 0.5, a = 1 }, -- its color (set by the style)
    glowShape = "halo",       -- (27/11) "halo" (soft, around the edge), "edge" (the edge alone lights up),
                              -- "inner" (from the edge inward) or "pulse" (the halo breathes under the mouse)
    glowColorMode = "style",  -- (27/11) "style": glowColor; "class": the character's class color
    valueGlide = false,       -- a number that changes counts to its new value
    progressLook = "fill",    -- progress bar: "fill" (a band behind the text) or "thin" (a line under it)
    progressByStyle = false,  -- the progress bar was turned on by a style (Gilded...), not by the player
    edgeShape = "round",      -- 2.0 borders: "round" corners or "pixel" (a plain line, one screen pixel)
    barTexture = false,       -- progress bar texture ("lsm:<name>"; false = plain color)
    -- set by some styles (Themes.lua), cleared by the others:
    hideIcons = false,        -- text only (launchers keep their icon)
    monochrome = false,       -- black and white: grey text, no colors in the values, grey icons
    inkColors = false,        -- light background: the colors in the values darkened like ink
    textTint = { r = 1, g = 1, b = 1, a = 0 }, -- text color of the style (a = 0: none), used
                                               -- while the block's own text color is white
    width = 60,   -- minimum width: the block grows if its text is longer
    autoWidth = true, -- false: fixed width, overly long text is cut off
    height = 24,
    justify = "CENTER",
    strata = "HIGH",        -- above Blizzard's action bars and their ornaments (gryphons)
    font = "friz",
    fontSize = 12,
    outline = "OUTLINE",
    textColor = { r = 1, g = 1, b = 1, a = 1 },
    bg = "solid",
    bgColor = { r = 0, g = 0, b = 0, a = 0.6 },
    border = "solid",
    borderSize = 1,
    borderColor = { r = 0.35, g = 0.35, b = 0.35, a = 1 },
    -- point = { point, relativePoint, x, y } (nil = default position)
    -- launcher = { kind, source, label } (launcher blocks only)
    -- broker = { name, label, kind, addon } (DataBroker blocks only, see Broker.lua)
    -- brokerShare = published as a DataBroker object (data blocks only, see Broker.lua)
}

-- Appearance settings copied by "Copy this style to all blocks"
local STYLE_KEYS = {
    "height", "justify", "strata", "font", "fontSize", "outline", "textShadow", "textColor",
    "bg", "bgColor", "border", "borderSize", "borderColor", "classColorText", "classColorBorder", "classColorBg", "classColorIcon",
    "classColorSeparator", "alpha",
    "iconSize", "iconShape", "iconBorderColor", "iconDesaturate", "separators", "separatorColor",
    "barTexture", "hideIcons", "monochrome", "textTint", "inkColors", "separatorStyle", "edgeShape", "iconSet",
    "hoverGlow", "glowColor", "valueGlide", "progressLook", "glowShape", "glowColorMode",
}
ns.STYLE_KEYS = STYLE_KEYS -- also what a style export carries (Profiles.lua)

-- Gives block "to" the look of block "from" (size, font, frame...): used for spacers
-- added to a bar so they blend in
function ns:CopyBlockStyle(from, to)
    local a, b = self.db.blocks[from], self.db.blocks[to]
    if not a or not b then return end
    for _, k in ipairs(STYLE_KEYS) do b[k] = DeepCopy(a[k]) end
end

-- Per-profile settings
local PROFILE_DEFAULTS = {
    locked = true,
    lockInCombat = true,     -- blocks frozen in combat
    tooltipInCombat = true,  -- tooltips shown in combat
    tooltipHints = true,     -- blue help lines about clicks at the bottom of tooltips
    tooltipSpacing = true,   -- a blank line between a tooltip's title, its sections and its help lines
    tooltipAltOnly = false,  -- tooltips only while Alt is held
    tooltipScale = 1,        -- size of block tooltips (1 = the game's size)
    snap = true,
    snapBlizzard = true,     -- also snap to some Blizzard frames (minimap, chat, bars...)
    editModeSync = true,     -- Blizzard's Edit Mode also unlocks the blocks
    edgeSnap = "ask",        -- a group dropped against a screen edge: "ask", "always" or "never" stick it
    scale = 1,               -- global scale of all blocks
    merge = true,
    dropMerge = true,        -- a block dropped against another one merges with it (and aligns with it)
    grid = 0,
    gridSnap = true,         -- blocks snap to the grid lines (off: the grid stays shown, nothing snaps)
    groupDefaults = {},      -- settings made on "All blocks", inherited by new blocks
    launcherDefaults = { tooltip = true, showLabel = true, showIcon = true },
    blocks = {},
}

ns.PROFILE_DEFAULTS = PROFILE_DEFAULTS -- used to validate imported profiles (Profiles.lua)

-- Locked by the user, or frozen automatically in combat
function ns:IsLocked()
    return self.db.locked or (self.db.lockInCombat and self.state.inCombat) or false
end

-- Called by Modules.lua for each data block definition (order of calls = display order)
function ns:RegisterModule(key, def)
    def.key = key
    self.modules[key] = def
    table.insert(self.order, key)
end

-- Default values for a block: the profile's style (see Themes.lua),
-- plus the shared launcher settings for a new launcher
function ns:GetBlockDefaults(key)
    local d = DeepCopy(BLOCK_DEFAULTS)
    self:ApplyThemeToCfg(d)
    local launcher = ns.IsLauncherKey(key)
    if launcher then
        d.showIcon = true
        d.showLabel = true
        d.colorize = false
    elseif ns.IsBrokerKey(key) then
        d.showIcon = true
        d.showLabel = false -- the other addon's text usually says what it is
        d.colorize = false
    elseif self.modules[key] and self.modules[key].defaultEnabled == false then
        d.enabled = false
    end
    -- data blocks shown by default are also the ones shared with DataBroker addons
    if self.modules[key] then d.brokerShare = self.modules[key].defaultEnabled ~= false end
    -- Module-specific defaults (e.g. progress bar on for XP), before the user's choices
    local mod = self:GetModule(key)
    for field, value in pairs(mod and mod.defaults or {}) do d[field] = DeepCopy(value) end
    -- Shared settings chosen by the user: "All blocks", then "All launchers"
    local db = self.db
    for field, value in pairs(db and db.groupDefaults or {}) do d[field] = DeepCopy(value) end
    if launcher then
        for field, value in pairs(db and db.launcherDefaults or {}) do d[field] = DeepCopy(value) end
    end
    -- Settings a module always forces (e.g. a spacer never shows an icon)
    for field, value in pairs(mod and mod.forced or {}) do d[field] = DeepCopy(value) end
    -- a bar the block has anyway (XP, reputation, "All blocks") is not the style's: the next
    -- style keeps it
    if (mod and mod.defaults and mod.defaults.progressBar) or (db and db.groupDefaults and db.groupDefaults.progressBar)
        or (launcher and db and db.launcherDefaults and db.launcherDefaults.progressBar) then
        d.progressByStyle = false
    end
    return d
end

-- All launchers share one module definition (Launchers.lua)
function ns:GetModule(key)
    if ns.IsLauncherKey(key) then return self.launcherModule end
    if ns.IsSpacerKey(key) then return self.spacerModule end
    if ns.IsBrokerKey(key) then return self.brokerModule end
    return self.modules[key]
end

-- Display name: the launcher's own label, or the module's localized label
function ns:GetBlockName(key)
    -- a name the player typed (Display tab, "Custom name") comes first
    local own = self.db and self.db.blocks[key] and self.db.blocks[key].customName
    if type(own) == "string" and own ~= "" and not ns.IsSpacerKey(key) then return own end
    if ns.IsLauncherKey(key) then
        local cfg = self.db.blocks[key]
        return cfg and cfg.launcher and cfg.launcher.label or key
    end
    if ns.IsBrokerKey(key) then
        local cfg = self.db.blocks[key]
        return cfg and cfg.broker and cfg.broker.label or key:sub(#BROKER_PREFIX + 1)
    end
    if ns.IsSpacerKey(key) then
        local cfg = self.db.blocks[key]
        if cfg and cfg.spacerMode == "text" and cfg.spacerText and cfg.spacerText ~= "" then
            return cfg.spacerText
        end
        return L.SPACER_NAME:format(tonumber(key:sub(#SPACER_PREFIX + 1)) or 0)
    end
    local mod = self.modules[key]
    return mod and L[mod.label] or key
end

-- Blocks of the active profile: game data modules, then launchers and DataBroker
-- blocks sorted by name, then spacers by number
function ns:GetBlockKeys()
    local keys = {}
    for _, key in ipairs(self.order) do table.insert(keys, key) end
    local launchers, brokers, spacers = {}, {}, {}
    for key in pairs(self.db.blocks) do
        if ns.IsLauncherKey(key) then table.insert(launchers, key) end
        if ns.IsBrokerKey(key) then table.insert(brokers, key) end
        if ns.IsSpacerKey(key) then table.insert(spacers, key) end
    end
    local function byName(a, b) return self:GetBlockName(a):lower() < self:GetBlockName(b):lower() end
    table.sort(launchers, byName)
    table.sort(brokers, byName)
    table.sort(spacers, function(a, b)
        return (tonumber(a:sub(#SPACER_PREFIX + 1)) or 0) < (tonumber(b:sub(#SPACER_PREFIX + 1)) or 0)
    end)
    for _, key in ipairs(launchers) do table.insert(keys, key) end
    for _, key in ipairs(brokers) do table.insert(keys, key) end
    for _, key in ipairs(spacers) do table.insert(keys, key) end
    return keys
end

---------------------------------------------------------------------------
-- Profiles
---------------------------------------------------------------------------
-- Saved variables layout (TesseraDB):
--   profiles[name]       profile tables (see PROFILE_DEFAULTS)
--   useGlobal            true: one profile for the whole account
--   globalProfile        profile used when useGlobal is true
--   charProfiles[char]   per-character profile when useGlobal is false
--   chars[char]          gold and class of each character (gold tooltip)
--   myStyles, myLayouts  the player's own styles and layouts under a name (Core/MyLooks.lua)
--   Account-wide options: borderReach[border] (corner join tuning), quiet (no chat
--   output), streamerMode (names, realm, guild and gold hidden), hideMinimapButton, welcomed (welcome popup shown), demoBackup (the
--   player's profile while the demo mode is on, see Demo.lua), tourBackup (the same while
--   the quick tour tries ready-made layouts, see Options.lua).
local function InitDB()
    TesseraDB = TesseraDB or {}
    local sv = TesseraDB

    sv.profiles = sv.profiles or {}
    sv.profiles[DEFAULT_PROFILE] = sv.profiles[DEFAULT_PROFILE] or {}
    if sv.useGlobal == nil then sv.useGlobal = true end
    sv.globalProfile = sv.globalProfile or DEFAULT_PROFILE
    sv.charProfiles = sv.charProfiles or {}
    sv.chars = sv.chars or {}

    ns.sv = sv
    ns:ApplySavedLanguage() -- the saved language of Tessera (Locales/Language.lua)
    ns.charKey = ns.CharacterKey()
    ns:MigrateCharacterKey(ns.RealmCharacterKey())
    ns:MigrateCharacterKey(ns.LegacyCharacterKey())
    ns:MigrateFullNameKeys()
    ns:ApplyLevelPalette()
    -- already in a dungeon at login / reload: start directly with its profile
    if ns.GetSituationProfile then ns.profileOverride = ns:GetSituationProfile() end
    -- a demo left open (reload, logout): the player's profile comes back (Demo.lua)
    if ns.RestoreDemoBackup then ns:RestoreDemoBackup() end
    -- a quick tour left while a ready-made layout was being tried: same (Options.lua)
    if ns.RestoreTourBackup then ns:RestoreTourBackup() end
    ns:LoadProfile()
end

-- The key that names this character in the saved variables (gold of each character,
-- profile of each character). WoW Forever names characters "First name Surname",
-- unique in the whole region and across all rulesets: the full name alone is the key
-- there, as AceDB does. GetRealmName() is not used on WoW Forever: it returns a ruleset
-- label ("Classic Beta PvP") that may change. Elsewhere: "Name-Realm".
-- (RegionalUniqueNamesEnabled is WoW Forever's own.)
-- WoW Forever's full name ("Ellen Kemp", first name and surname) when the game uses
-- regional unique names, otherwise nil
function ns.IsForeverClient()
    local regional = _G["RegionalUniqueNamesEnabled"]
    local ok, on = pcall(function() return regional and regional() end)
    return ok and on == true
end

function ns.FullCharName()
    local regional = _G["RegionalUniqueNamesEnabled"]
    local ok, on = pcall(function() return regional and regional() end)
    if ok and on and UnitNameUnmodified then
        local name, surname = UnitNameUnmodified("player")
        if name and name ~= "" then
            return (surname and surname ~= "") and (name .. " " .. surname) or name
        end
    end
end

-- The character's key in Tessera's saved data: the full name on WoW Forever, else
-- "Name-Realm"
function ns.CharacterKey()
    return ns.FullCharName() or ((UnitName("player") or "?") .. "-" .. (GetRealmName() or "?"))
end

-- Keys of earlier versions, converted at login:
-- "Name-Realm", the first name only on WoW Forever (before 1.0.0-rc)
function ns.LegacyCharacterKey()
    return (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?")
end

-- "Full name-Realm" (1.0.0-rc versions on WoW Forever), or nil elsewhere
function ns.RealmCharacterKey()
    local full = ns.FullCharName()
    return full and (full .. "-" .. (GetRealmName() or "?"))
end

-- Data saved under an earlier key moves to the new one. The new key keeps its value
-- when it already has one; the old key is removed either way, so running it again does
-- nothing (nothing is lost: the character keeps its profile, its gold and its history)
local KEYED_TABLES = { "charProfiles", "chars", "goldHistory" }
function ns:MigrateCharacterKey(old)
    local new, sv = self.charKey, self.sv
    if not old or old == new or not sv then return end
    for _, field in ipairs(KEYED_TABLES) do
        local t = sv[field]
        if type(t) == "table" and t[old] ~= nil then
            if t[new] == nil then t[new] = t[old] end
            t[old] = nil
        end
    end
end

-- On WoW Forever, data saved as "Full name-<ruleset label>" by the 1.0.0-rc versions
-- (the label may have changed since: "Classic Beta PvE" on the beta) moves to the full
-- name, for every character at once: full names are unique on WoW Forever and contain a
-- space, and character names never contain "-". Keys of other characters that are not a
-- full name (first name only, from the first test versions) stay as they are.
function ns:MigrateFullNameKeys()
    local sv = self.sv
    if not self.FullCharName() or not sv then return end
    local moves = {}
    for _, field in ipairs(KEYED_TABLES) do
        local t = sv[field]
        if type(t) == "table" then
            for key in pairs(t) do
                local full = type(key) == "string" and key:match("^([^%-]+ [^%-]+)%-.+$")
                if full then table.insert(moves, { field = field, old = key, new = full }) end
            end
        end
    end
    -- the same order on every login: the current label's data first, then by name
    local label = "-" .. (GetRealmName() or "")
    table.sort(moves, function(a, b)
        local ca, cb = a.old:sub(-#label) == label, b.old:sub(-#label) == label
        if ca ~= cb then return ca end
        return a.old < b.old
    end)
    for _, m in ipairs(moves) do
        local t = sv[m.field]
        if t[m.new] == nil then t[m.new] = t[m.old] end
        t[m.old] = nil
    end
end

-- Fills in missing settings of a profile and of each of its blocks
function ns:PrepareProfile(p)
    -- Brand-new profile (first install or reset): apply the default layout
    local fresh = not p.initialized and (type(p.blocks) ~= "table" or next(p.blocks) == nil)
    CopyDefaults(PROFILE_DEFAULTS, p)
    if self.SplitBlizzardModernTheme then self:SplitBlizzardModernTheme(p) end
    local created = {}
    for _, key in ipairs(self.order) do
        if not p.blocks[key] then created[key] = true end
        -- a block saved before 2.0.0 never had a bar turned on by a style (not taken from
        -- the current style's defaults: switching style would turn the player's bar off)
        local saved = p.blocks[key]
        if saved and saved.progressByStyle == nil then saved.progressByStyle = false end
        p.blocks[key] = CopyDefaults(self:GetBlockDefaults(key), saved or {})
    end
    for key, cfg in pairs(p.blocks) do
        if ns.IsLauncherKey(key) or ns.IsBrokerKey(key) or ns.IsSpacerKey(key) then CopyDefaults(self:GetBlockDefaults(key), cfg) end
    end
    -- 1.7.0: the Talents block's middle click changes spec; a profile saved before keeps "none" for it,
    -- so it moves to the new action once (a choice made since stays)
    if not p.talentsSpecClick and p.blocks.talents then
        p.talentsSpecClick = true
        if p.blocks.talents.middleClick == "none" then p.blocks.talents.middleClick = "switchSpec" end
    end
    if fresh then
        self:ApplyBaseLayout(p, p.pendingPreset)
        p.pendingPreset = nil
    elseif p.initialized then
        -- a block added by an update: shown in the second row if it belongs there
        for key in pairs(created) do self:AttachNewBlock(p, key) end
    end
    -- since 1.3 a block that is turned off has left its group (see TidyRemovedBlocks)
    ns.TidyRemovedBlocks(p.blocks)
    p.initialized = true
end

-- Name of the profile in use (account-wide or per character), falling back to Default
-- The player's usual profile (account-wide or this character's)
function ns:GetBaseProfileName()
    local sv = self.sv
    local name
    if sv.useGlobal then
        name = sv.globalProfile
    else
        name = sv.charProfiles[self.charKey]
    end
    if not name or not sv.profiles[name] then name = DEFAULT_PROFILE end
    return name
end

-- Profile in use: the usual one, or the automatic profile for the situation
-- (dungeon / raid, see Profiles.lua)
function ns:GetActiveProfileName()
    if self.profileOverride and self.sv.profiles[self.profileOverride] then return self.profileOverride end
    return self:GetBaseProfileName()
end

-- Makes the active profile current (ns.db) and redraws everything
function ns:LoadProfile()
    self.myLookUndo = nil -- (MyLooks.lua) an Undo belongs to the profile as it was loaded
    self.profileName = self:GetActiveProfileName()
    self.db = self.sv.profiles[self.profileName]
    -- safety net: a damaged profile (e.g. a bad import) falls back to Default
    local ok, err = pcall(self.PrepareProfile, self, self.db)
    if not ok and self.profileName ~= DEFAULT_PROFILE then
        Print(L.PROFILE_DAMAGED:format(self.profileName, tostring(err)))
        self.profileOverride = nil
        if self.sv.useGlobal then self.sv.globalProfile = DEFAULT_PROFILE
        else self.sv.charProfiles[self.charKey] = DEFAULT_PROFILE end
        self.profileName = DEFAULT_PROFILE
        self.db = self.sv.profiles[DEFAULT_PROFILE]
        self:PrepareProfile(self.db)
    elseif not ok then
        error(err)
    end
    -- a style tried in game and never kept (a /reload or logout during the try): the old look
    -- (not when My styles / My layouts gives the profile back: a try that was open then goes on)
    if self.EndStyleTrial and not self.myLookKeepsTrial then pcall(self.EndStyleTrial, self, false, true) end
    -- the automatic style follows the installed UI (e.g. FlareUI 1.x updated to 2.x)
    if self.SyncAutoTheme then pcall(self.SyncAutoTheme, self) end
    if self.FollowFlareFont then pcall(self.FollowFlareFont, self) end
    self:ApplyLevelPalette() -- the automatic palette follows the profile's style
    if self.ClearUndo then self:ClearUndo() end
    if self.built then
        self:RefreshAllBlocks()
        C_Timer.After(1, function() ns:MigratePositions() end)
        C_Timer.After(1.5, function() ns:FreezeAnchoredGroups() end) -- (a ready-made layout)
    end
    if self.SkinOptions then self:SkinOptions() end
    -- each profile chooses which blocks are shared with DataBroker addons
    if self.built and self.UpdatePublishing then self:UpdatePublishing() end
end

-- Profile names sorted alphabetically, with Default first
function ns:GetProfileNames()
    local names = {}
    for name in pairs(self.sv.profiles) do table.insert(names, name) end
    table.sort(names, function(a, b)
        if a == DEFAULT_PROFILE then return true end
        if b == DEFAULT_PROFILE then return false end
        return a:lower() < b:lower()
    end)
    return names
end

function ns:ProfileDisplayName(name)
    return name == DEFAULT_PROFILE and L.DEFAULT_PROFILE or name
end

function ns:SetProfile(name)
    if not self.sv.profiles[name] then return end
    -- placing to the pixel ends first: its group belongs to the profile being left
    if self.nudge and self.FinishNudge then self:FinishNudge(true) end
    -- an explicit choice wins over the automatic profile until the next zone change
    self.profileOverride = nil
    if self.sv.useGlobal then
        self.sv.globalProfile = name
    else
        self.sv.charProfiles[self.charKey] = name
    end
    self:LoadProfile()
end

-- Switches between account-wide and per-character profiles, keeping the current one
function ns:SetUseGlobal(value)
    local current = self:GetBaseProfileName()
    self.sv.useGlobal = value
    if value then
        self.sv.globalProfile = current
    elseif not self.sv.charProfiles[self.charKey] then
        self.sv.charProfiles[self.charKey] = current
    end
    self:LoadProfile()
end

-- New profile, starting from the default layout; returns false if the name is invalid or taken
function ns:CreateProfile(name)
    name = name and strtrim(name) or ""
    if name == "" or name == DEFAULT_PROFILE or self.sv.profiles[name] then return false end
    self.sv.profiles[name] = {} -- a new profile starts from the default layout
    self:SetProfile(name)
    return true
end

-- Deletes a profile (never Default); characters using it go back to Default
function ns:DeleteProfile(name)
    if name == DEFAULT_PROFILE or not self.sv.profiles[name] then return false end
    self.sv.profiles[name] = nil
    if self.sv.globalProfile == name then self.sv.globalProfile = DEFAULT_PROFILE end
    if self.sv.instanceProfile == name then self.sv.instanceProfile = nil end
    if self.profileOverride == name then self.profileOverride = nil end
    for char, profile in pairs(self.sv.charProfiles) do
        if profile == name then self.sv.charProfiles[char] = nil end
    end
    self:LoadProfile()
    return true
end

---------------------------------------------------------------------------
-- Positioning, snapping and grid
---------------------------------------------------------------------------
local SNAP_DISTANCE = 10

-- Position of a block that was never placed: data blocks in a row at the top
-- of the screen, launchers and DataBroker blocks stacked around the screen center
local function DefaultPoint(key)
    if ns.IsForwardingKey(key) then
        local i = 0
        for k in pairs(ns.db.blocks) do
            if ns.IsForwardingKey(k) and k <= key then i = i + 1 end
        end
        return "CENTER", "CENTER", 0, 60 - i * 30
    end
    -- data blocks never placed: rows of 10 under the top center of the screen
    local index = 1
    for i, k in ipairs(ns.order) do
        if k == key then index = i end
    end
    local col, row = (index - 1) % 10, math.floor((index - 1) / 10)
    return "TOP", "TOP", math.floor((col - 4.5) * 106 + 0.5), -60 - row * 30
end

-- Called at the end of a drag: aligns the block with the edges of other blocks,
-- then with the grid, merges it if it touches another block, saves the
-- position and re-anchors the whole moved group
function ns:SnapAndSave(f)
    if not f:GetLeft() then return end
    local group = self:GetSubtree(f.key) -- the block and its group
    -- blocks that move along (the group and any second row hanging below it):
    -- they must not be snapped to or merged with
    local exclude = self:GetDragSet(f.key)

    -- Rectangle of each block of the moved group, in UIParent units (blocks can
    -- have different scales, so every comparison below is done in these units)
    local members = {}
    for key in pairs(group) do
        local m = self.frames[key]
        if m and m:IsShown() then
            local l, b, r, t = self:GetRectUI(m)
            if l then members[key] = { left = l, top = t, w = r - l, h = t - b } end
        end
    end
    if not members[f.key] then return end

    -- Snapping: the whole group counts as one rectangle (its outer edges), against
    -- other blocks (and Blizzard frames if that option is on); never an inner block
    local dx, dy, snappedX, snappedY = 0, 0, false, false
    local dropMerge = self.db.merge and self.db.dropMerge ~= false
    if self.db.snap or dropMerge then
        local bestX, bestY = SNAP_DISTANCE + 1, SNAP_DISTANCE + 1
        local box
        for _, m in pairs(members) do
            if not box then
                box = { left = m.left, top = m.top, right = m.left + m.w, bottom = m.top - m.h }
            else
                box.left, box.top = math.min(box.left, m.left), math.max(box.top, m.top)
                box.right, box.bottom = math.max(box.right, m.left + m.w), math.min(box.bottom, m.top - m.h)
            end
        end
        for _, o in ipairs(box and self:GetSnapRects(exclude) or {}) do
            local ol, ob, or_, ot = o[1], o[2], o[3], o[4]
            local bw, bh = box.right - box.left, box.top - box.bottom
            for _, x in ipairs({ ol, or_, ol - bw, or_ - bw }) do
                local d = math.abs(box.left - x)
                if d < bestX then bestX, dx = d, x - box.left end
            end
            for _, y in ipairs({ ot, ob, ot + bh, ob + bh }) do
                local d = math.abs(box.top - y)
                if d < bestY then bestY, dy = d, y - box.top end
            end
        end
        snappedX, snappedY = bestX <= SNAP_DISTANCE, bestY <= SNAP_DISTANCE
        if not snappedX then dx = 0 end
        if not snappedY then dy = 0 end
    end

    -- Grid: only on the axes that did not snap to another block
    local grid = self.db.grid or 0
    if grid > 0 and self.db.gridSnap ~= false then
        local root = members[f.key]
        -- (2.2.0) on the lines as drawn: from the middle of the screen
        local ox, oy = self:GridOffset(grid)
        if not snappedX then dx = math.floor((root.left - ox) / grid + 0.5) * grid + ox - root.left end
        if not snappedY then dy = math.floor((root.top - oy) / grid + 0.5) * grid + oy - root.top end
    end

    -- Merging: the group's block closest to another block becomes the group head
    local headKey, dock = f.key, nil
    if dropMerge then
        local bestDist
        -- a single block may be slipped between two merged blocks (FindDock)
        local alone = next(group) ~= nil and next(group, next(group)) == nil
        for key, m in pairs(members) do
            local d, dist = self:FindDock(m.left + dx, m.top + dy, m.w, m.h, exclude, alone)
            if d and (not bestDist or dist < bestDist) then headKey, dock, bestDist = key, d, dist end
        end
    end

    -- A second row (hanging below or above another group) dropped back against that
    -- group, roughly where it hangs: it keeps hanging there (centered, full width), as if
    -- it had not moved. Otherwise it would become an ordinary group and lose its place.
    -- This also applies when the drop would merge it into that group (dropped right
    -- against it): merging would make it a narrow column of the bar.
    do
        local rowRoot = self:GetRoot(f.key)
        local rowCfg = self.db.blocks[rowRoot]
        local base = rowCfg and rowCfg.anchor and ns.HangTarget(rowCfg.anchor)
        local baseGroup = base and self.db.blocks[base] and self:GetSubtree(self:GetRoot(base))
        if baseGroup and not group[base] and (not dock or baseGroup[dock.to]) then
            local gl, gb, gr, gt
            for _, m in pairs(members) do
                local l, t = m.left + dx, m.top + dy
                gl, gr = math.min(gl or l, l), math.max(gr or l + m.w, l + m.w)
                gt, gb = math.max(gt or t, t), math.min(gb or t - m.h, t - m.h)
            end
            local bl, bb, br, bt
            for k in pairs(self:GetSubtree(self:GetRoot(base))) do
                local o = self.frames[k]
                local l, b, r, t
                if o and o:IsShown() then l, b, r, t = self:GetRectUI(o) end
                if l and b and r and t then
                    bl, bb = math.min(bl or l, l), math.min(bb or b, b)
                    br, bt = math.max(br or r, r), math.max(bt or t, t)
                end
            end
            if gl and bl then
                local gap = rowCfg.anchor.below and math.abs(gt - bb) or math.abs(gb - bt)
                local overlap = math.min(gr, br) - math.max(gl, bl)
                if gap <= 2 * SNAP_DISTANCE and overlap > (gr - gl) / 2 then
                    self:ReanchorAll()
                    self:RequestLayout()
                    return
                end
            end
        end
    end

    -- A moved group is no longer tied to the automatic default-layout anchor, nor
    -- stuck to a screen edge (it may be stuck again below, once dropped)
    for key in pairs(group) do
        local c = self.db.blocks[key]
        if c then c.anchor, c.edges, c.stretch = nil, nil, nil end
    end
    if headKey ~= f.key then self:Reroot(headKey) end
    if dock then
        -- merged into another group: it takes that group's scale (stored on its root)
        for key in pairs(group) do
            if self.db.blocks[key] then self.db.blocks[key].scale = nil end
        end
    end

    local head = members[headKey]
    local cfg = self.db.blocks[headKey]
    -- saved relative to the nearest screen anchor (fallback position if docked)
    local hl, ht = head.left + dx, head.top + dy
    cfg.point = self:MakeRelativePoint(hl, ht - head.h, hl + head.w, ht,
        self.frames[headKey]:GetEffectiveScale() / UIParent:GetEffectiveScale())
    local pushed = dock and dock.insert
    cfg.dock = dock and { to = dock.to, side = dock.side }
    -- slipped between two blocks: the block that was on that side now docks to this one
    if pushed and self.db.blocks[pushed] then
        self.db.blocks[pushed].dock = { to = headKey, side = dock.side }
    end

    -- Re-anchor the whole group (merges may have changed direction): first
    -- detach everything, then anchor from the head outward (never a loop)
    for key in pairs(group) do
        if self.frames[key] then
            self.frames[key]:ClearAllPoints()
            self.frames[key]:SetScale(self:GetBlockScale(key))
        end
    end
    local done, queue = {}, { headKey }
    while #queue > 0 do
        local key = table.remove(queue, 1)
        if not done[key] then
            done[key] = true
            local m, mcfg = self.frames[key], self.db.blocks[key]
            if m and mcfg and not self:AnchorDocked(m, mcfg) then
                local pt = mcfg.point or cfg.point
                m:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
            end
            for k in pairs(group) do
                if not done[k] and self:GetDockTarget(k) == key then table.insert(queue, k) end
            end
        end
    end
    if pushed then self:ReanchorAll() end
    -- an anchored group keeps its point where it was dropped; merged into another group, that
    -- group's point moves here too (8/12: it kept the old one and pulled the bar back there)
    self:RecordPin(self:GetRoot(headKey))
    self:RequestLayout()
    -- dropped against a screen edge: offer to stick it there (once the layout settled)
    if not dock then
        C_Timer.After(0.1, function() ns:CheckScreenEdges(headKey) end)
    end
end

-- Draws (or hides) the placement grid; only visible while blocks are unlocked.
-- Line textures are reused between redraws.
-- Where the grid starts (UIParent units): its lines run through the middle of the screen
function ns:GridOffset(grid)
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    return (w / 2) % grid, (h / 2) % grid
end

function ns:UpdateGrid()
    if self.UpdatePinMarkers then self:UpdatePinMarkers() end
    local grid = self.db.grid or 0
    local g = self.gridFrame
    -- (Blizzard's Edit Mode draws its own grid)
    if self:IsLocked() or grid <= 0 or self.brokerModeActive or self.db.unlockedByEditMode then
        if g then g:Hide() end
        return
    end
    if not g then
        g = CreateFrame("Frame", nil, UIParent)
        g:SetAllPoints()
        g:SetFrameStrata("BACKGROUND")
        g.lines = {}
        self.gridFrame = g
    end
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    if g.size ~= grid or g.w ~= w or g.h ~= h then
        for _, t in ipairs(g.lines) do t:Hide() end
        local n = 0
        local function Line(vertical, pos, center)
            n = n + 1
            local t = g.lines[n] or g:CreateTexture(nil, "BACKGROUND")
            g.lines[n] = t
            -- the middle of the screen: a red cross through it (2.2.0)
            if center then t:SetColorTexture(1, 0.15, 0.15, 0.55) else t:SetColorTexture(1, 1, 1, 0.12) end
            t:ClearAllPoints()
            local thick = center and 2 or 1
            if vertical then
                t:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", pos - (thick - 1) / 2, 0)
                t:SetSize(thick, h)
            else
                t:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", 0, pos - (thick - 1) / 2)
                t:SetSize(w, thick)
            end
            t:Show()
        end
        -- the lines start from the middle of the screen, whatever the size: one always runs
        -- through the middle (ns.GridOffset, also used by the grid magnet)
        local ox, oy = self:GridOffset(grid)
        for x = ox, w, grid do Line(true, x, math.abs(x - w / 2) < 0.5) end
        for y = oy, h, grid do Line(false, y, math.abs(y - h / 2) < 0.5) end
        g.size, g.w, g.h = grid, w, h
    end
    g:Show()
end

---------------------------------------------------------------------------
-- Blocks
---------------------------------------------------------------------------
-- Placement mode: reminder of the available gestures on the block
-- (in the panel under the placement banner, so nothing covers the block's buttons;
-- in a tooltip when the banner is not shown, e.g. while the options window is open)
local function ShowPlacementHelp(self)
    local lines = { L.HINT_DRAG, L.HINT_SHIFT_DRAG, L.HINT_CTRL_CLICK, L.HINT_REPLACE_BUTTON,
        L.HINT_QUICK_MENU_PLACEMENT, L.HINT_UNDO }
    if ns:IsFrozen(self.key) then lines = { L.HINT_FROZEN } end
    if ns.ShowPlacementInfo and ns:ShowPlacementInfo(lines, ns:GetBlockName(self.key)) then return end
    ns.AnchorTooltip(self)
    GameTooltip:AddLine(ns:GetBlockName(self.key), 1, 0.82, 0)
    for _, line in ipairs(lines) do GameTooltip:AddLine(line, 1, 1, 1, true) end
    GameTooltip:Show()
end

-- Mouse-over: placement help when unlocked, otherwise the module's tooltip.
-- Module callbacks run in pcall so a broken module cannot break the addon.
-- The lists that open under the mouse in place of a tooltip (guild, friends, group, whispers) each
-- register a function here; hovering another block closes the others, so two lists or a list and a
-- tooltip never overlap. Asked with onlyAsk, the function closes nothing and returns its list and
-- that list's block when it is open for another block than except.
ns.hoverListHiders = {}
function ns:HideHoverLists(except)
    for _, hide in ipairs(ns.hoverListHiders) do hide(except) end
end

local function OtherHoverList(except)
    for _, hide in ipairs(ns.hoverListHiders) do
        local list, owner = hide(except, true)
        if list then return list, owner end
    end
end

-- Gives a list the look of the game's tooltip: the same backdrop and colors as GameTooltip when it
-- has them (other interface addons restyle it), else the game's own nine-slice tooltip layout, else
-- the classic tooltip texture.
-- The colors of the game's tooltip pieces, read while it shows something neutral (no unit, no item):
-- the game tints its border for a unit (green for a friendly one), and a list opened just after must
-- not take that tint.
local TIP_PIECES = { "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner", "TopEdge",
                     "BottomEdge", "LeftEdge", "RightEdge", "Center" }
local tipColors
function ns.CaptureTooltipLook()
    local tip = GameTooltip
    local src = tip and (tip.NineSlice or tip)
    if not (src and src.TopLeftCorner) then return end
    if tip.GetUnit and tip:GetUnit() then return end
    if tip.GetItem and tip:GetItem() then return end
    tipColors = {}
    for _, name in ipairs(TIP_PIECES) do
        local piece = src[name]
        if piece and piece.GetVertexColor then tipColors[name] = { piece:GetVertexColor() } end
    end
end
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnShow", function(self)
        -- a moment later: the game and interface addons have set its look by then
        C_Timer.After(0, function() if self:IsShown() then ns.CaptureTooltipLook() end end)
    end)
end

function ns.ApplyTooltipLook(frame)
    local tip = GameTooltip
    if tip and tip.GetBackdrop and frame.SetBackdrop then
        local ok, info = pcall(tip.GetBackdrop, tip)
        if ok and type(info) == "table" and (info.bgFile or info.edgeFile) then
            frame:SetBackdrop(info)
            local r, g, b, a = tip:GetBackdropColor()
            frame:SetBackdropColor(r or 0.07, g or 0.07, b or 0.1, a or 0.96)
            r, g, b, a = tip:GetBackdropBorderColor()
            frame:SetBackdropBorderColor(r or 1, g or 1, b or 1, a or 1)
            return
        end
    end
    -- the game's tooltip made of nine pieces: the same layout, then each piece takes the texture, the
    -- color and the size the tooltip's piece has now (this is where an interface addon restyles it)
    local src = tip and (tip.NineSlice or tip)
    if src and src.TopLeftCorner and NineSliceUtil and NineSliceUtil.ApplyLayoutByName then
        if not frame.tesseraTipNine then
            local layout = (tip.NineSlice and tip.NineSlice.layoutType) or "TooltipDefaultLayout"
            if pcall(NineSliceUtil.ApplyLayoutByName, frame, layout) and frame.TopLeftCorner then
                if frame.backdropInfo then frame:SetBackdrop(nil) end
                frame.tesseraTipNine = true
            end
        end
        if frame.tesseraTipNine then
            for _, name in ipairs(TIP_PIECES) do
                local from, to = src[name], frame[name]
                if from and to then
                    local atlas = from.GetAtlas and from:GetAtlas()
                    if atlas then
                        to:SetAtlas(atlas, false)
                    elseif from.GetTexture and from:GetTexture() then
                        to:SetTexture(from:GetTexture())
                        if from.GetTexCoord then to:SetTexCoord(from:GetTexCoord()) end
                    end
                    local kept = tipColors and tipColors[name]
                    if kept then
                        to:SetVertexColor(unpack(kept))
                    elseif from.GetVertexColor then
                        to:SetVertexColor(from:GetVertexColor())
                    end
                    if name:find("Corner") and from.GetSize then to:SetSize(from:GetSize()) end
                    if to.Show then to:Show() end
                end
            end
            return
        end
    end
    if frame.tesseraTipNine then return end -- the nine-slice look stays
    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        frame:SetBackdropColor(0.07, 0.07, 0.1, 0.96)
        frame:SetBackdropBorderColor(1, 1, 1, 1)
    end
end

-- A list under the mouse takes the look of a tooltip or of Tessera's windows (its "List look"
-- setting). Going from one to the other first clears the previous look: the two share the frame's
-- nine pieces, so a look left half in place would show through the new one.
function ns.ApplyListLook(frame, window)
    if window then
        frame.tesseraTipNine = nil -- (the window skin resets the pieces: skinKind is "tooltip")
        frame.keepThemeSkin = true -- a list keeps the style's own window, like the blocks
        if ns.SkinWindow then ns:SkinWindow(frame) end
    else
        if frame.skinKind and frame.skinKind ~= "tooltip" then
            ns:ApplySkin(frame, { kind = "tooltip" }) -- a kind of its own: clears the window's skin
            frame.tesseraTipNine = nil
        end
        ns.ApplyTooltipLook(frame)
        frame.skinKind = "tooltip"
    end
end

-- The blue help lines about clicks of a block's tooltip (a list under the mouse shows the same ones):
-- its own click, Shift and middle click actions, right click, the quick menu. Empty when the player
-- turned the hints off (General tab).
function ns:BlockHints(key, cfg)
    local lines = {}
    local mod = ns:GetModule(key)
    if not mod or ns.db.tooltipHints == false then return lines end
    -- a block whose click depends on its settings gives its hint as a function of them
    local hint = mod.clickHintFor and mod.clickHintFor(cfg) or mod.clickHint
    if hint then lines[#lines + 1] = hint end
    if not ns.IsForwardingKey(key) then
        local shift = ns:GetActionName(key, cfg.shiftClick)
        if shift then lines[#lines + 1] = L.HINT_SHIFT_ACTION:format(shift) end
        local middle = ns:GetActionName(key, cfg.middleClick)
        if middle then lines[#lines + 1] = L.HINT_MIDDLE_ACTION:format(middle) end
        lines[#lines + 1] = L.HINT_RIGHT_CLICK
    end
    lines[#lines + 1] = L.HINT_QUICK_MENU
    return lines
end

-- The help under a list that replaces a tooltip, in two parts with a title each, so you know what a
-- click does where: "In the list" (a click on a row), then "On the block" (the block's own clicks).
-- Nothing when the player turned the hints off (General tab).
function ns:ListHintText(rowLines, key, cfg)
    if ns.db and ns.db.tooltipHints == false then return "" end
    local out = {}
    if rowLines and #rowLines > 0 then
        out[#out + 1] = "|cffffffff" .. L.HINTS_IN_LIST .. "|r"
        for _, line in ipairs(rowLines) do out[#out + 1] = "  " .. line end
    end
    local block = key and self:BlockHints(key, cfg or {}) or {}
    if #block > 0 then
        if #out > 0 then out[#out + 1] = " " end
        out[#out + 1] = "|cffffffff" .. L.HINTS_ON_BLOCK .. "|r"
        for _, line in ipairs(block) do out[#out + 1] = "  " .. line end
    end
    return table.concat(out, "\n")
end

-- what the block shows under the mouse: its tooltip, or its clickable list
local function ShowHover(self)
    local key = self.key
    local cfg, mod = ns.db.blocks[key], ns:GetModule(key)
    if not cfg or not mod or not cfg.tooltip then return end
    if ns.db.tooltipAltOnly and not IsAltKeyDown() then return end
    if ns.state.inCombat and not ns.db.tooltipInCombat then return end
    if mod.customTooltip then
        pcall(mod.customTooltip, self, cfg)
        return
    end
    -- a block that shows a clickable list in place of the tooltip (the Guild block's member list)
    if mod.hoverList then
        local ok, shown = pcall(mod.hoverList, self, cfg)
        if ok and shown then return end
    end
    if not mod.tooltip and not mod.clickHint and not mod.clickHintFor then return end
    ns.AnchorTooltip(self)
    GameTooltip:AddLine(ns:GetBlockName(key), 1, 0.82, 0)
    local bodyEmpty = false
    if mod.tooltip then
        local gap = ns.TooltipGap(GameTooltip)
        pcall(mod.tooltip, GameTooltip, cfg)
        bodyEmpty = gap and GameTooltip:NumLines() <= 2
    end
    -- blue help lines about clicks (can be turned off in the General tab); the blank line
    -- before them is already there when the title is followed by an empty body
    local hints = ns:BlockHints(key, cfg)
    if #hints > 0 then
        if not bodyEmpty then GameTooltip:AddLine(" ") end
        for _, line in ipairs(hints) do GameTooltip:AddLine(line, 0.5, 0.8, 1) end
    end
    GameTooltip:Show()
end

-- With blocks stacked in a column, the way from a block to its list crosses its neighbour: an open
-- list waits this long (seconds) for the mouse to reach it before the neighbour takes over.
local HOVER_GRACE = 0.2
local hoverTurn = 0 -- a later hover cancels the wait of an earlier one

local function OnEnter(self)
    local key = self.key
    -- hover glow (Core/Looks.lua); here, not hooked: the click overlay of locked blocks
    -- forwards only this handler
    ns.GlowTo(self, 1)
    local cfg, mod = ns.db.blocks[key], ns:GetModule(key)
    if not cfg or not mod then return end
    ns.hoveredBlock = self -- for "tooltips only while Alt is held" (watcher below)
    hoverTurn = hoverTurn + 1
    if ns:IsLocked() and OtherHoverList(self) then
        local turn = hoverTurn
        C_Timer.After(HOVER_GRACE, function()
            if turn ~= hoverTurn then return end
            local list, owner = OtherHoverList(self)
            -- reached the list, or went back to its block: it stays
            if list and (list:IsMouseOver() or (owner and owner:IsMouseOver())) then return end
            ns:HideHoverLists(self)
            if self:IsShown() and self:IsMouseOver() then ShowHover(self) end
        end)
        return
    end
    ns:HideHoverLists(self) -- a list of another block closes: no overlap
    if not ns:IsLocked() then
        ShowPlacementHelp(self)
        ns:ShowBlockControls(self)
        return
    end
    ShowHover(self)
end

local function OnLeave(self)
    ns.GlowTo(self, 0)
    if ns.hoveredBlock == self then ns.hoveredBlock = nil end
    if not ns:IsLocked() and ns.ClearPlacementInfo then ns:ClearPlacementInfo() end
    local cfg, mod = ns.db.blocks[self.key], ns:GetModule(self.key)
    if mod and mod.onLeave then pcall(mod.onLeave, self, cfg) end
    GameTooltip:Hide()
end

-- "Tooltips only while Alt is held": pressing or releasing Alt over a block shows or
-- hides its tooltip without having to move the mouse again
local altWatcher = CreateFrame("Frame")
altWatcher:RegisterEvent("MODIFIER_STATE_CHANGED")
altWatcher:SetScript("OnEvent", function(_, _, key, down)
    local f = ns.hoveredBlock
    if not (f and ns.db and ns.db.tooltipAltOnly) or (key ~= "LALT" and key ~= "RALT") then return end
    if not (f:IsShown() and f:IsMouseOver()) then
        ns.hoveredBlock = nil
        return
    end
    if down == 1 then
        OnEnter(f)
    else
        OnLeave(f)
        ns.hoveredBlock = f -- still under the mouse: Alt can show it again
    end
end)

-- dragMoved is set by the drag code (Merge.lua) so a drag is not taken for a click
local function OnMouseDown(self)
    self.dragMoved = false
end

-- Click: when unlocked, Ctrl + left click hides the block and right click (with or
-- without Alt) opens the quick menu; when locked, right click opens its options and
-- other clicks go to the module's onClick
local function OnMouseUp(self, button)
    if self.itemDropped then self.itemDropped = nil; return end
    if not ns:IsLocked() then
        if button == "LeftButton" and IsControlKeyDown() and not self.dragMoved
            and not ns:IsFrozen(self.key) then
            ns:PushUndo()
            ns:HideBlock(self.key)
        elseif button == "LeftButton" and ns.nudge and not self.dragMoved and not IsShiftKeyDown() and not IsAltKeyDown() then
            ns:SetNudgeTarget(self.key) -- placing to the pixel: this block's group now
        elseif button == "RightButton" then
            ns:OpenQuickMenu(self.key)
        end
        return
    end
    -- Right click (settings), Alt + right click (quick menu), Shift + click and
    -- middle click (configurable actions): see Placement.lua
    if ns:HandleLockedClick(self.key, button, self) then return end
    if button ~= "LeftButton" and not ns.IsForwardingKey(self.key) then return end
    local cfg, mod = ns.db.blocks[self.key], ns:GetModule(self.key)
    if mod and mod.onClick then
        GameTooltip:Hide()
        local ok, err = pcall(mod.onClick, self, button, cfg)
        if not ok then Print(tostring(err)) end
        ns:UpdateBlock(self.key)
    end
end

-- Mouse wheel (e.g. volume): only while blocks are locked
local function OnMouseWheel(self, delta)
    local mod = ns:GetModule(self.key)
    if not (mod and mod.onWheel) or not ns:IsLocked() then return end
    local ok, err = pcall(mod.onWheel, delta, ns.db.blocks[self.key])
    if not ok then Print(tostring(err)) end
    ns:UpdateBlock(self.key)
    if GameTooltip:IsOwned(self) then OnEnter(self) end
end

-- Placement mode: two small buttons on the hovered block, so nobody has to know the
-- shortcuts: a cross (top-right corner) hides the block, an arrow (top-left corner)
-- puts another block in its place. They show while the mouse is over the block or
-- over them, and go away on their own (OnUpdate) when it leaves, when the blocks
-- are locked, during a drag or a fight.
local function ControlsWanted(f)
    if ns:IsLocked() or ns:IsFrozen(f.key) or InCombatLockdown() or ns.dragging
        or not f:IsShown() then
        return false
    end
    return f:IsMouseOver() or f.closeBtn:IsMouseOver() or f.replaceBtn:IsMouseOver()
end

function ns:ShowBlockControls(f)
    if not f.closeBtn then return end
    local show = ControlsWanted(f)
    f.closeBtn:SetShown(show)
    f.replaceBtn:SetShown(show)
end

local function ControlTooltip(btn, text, f)
    if ns.ShowPlacementInfo and ns:ShowPlacementInfo({ text }, ns:GetBlockName(f.key)) then return end
    GameTooltip:SetOwner(btn, "ANCHOR_TOP")
    GameTooltip:AddLine(text, 1, 1, 1, true)
    GameTooltip:Show()
end

local function CreateControl(f, path, corner, x, tip, onClick)
    local b = CreateFrame("Button", nil, f)
    b:SetSize(20, 20)
    b:SetPoint("CENTER", f, corner, x, -2)
    b:SetFrameStrata("FULLSCREEN_DIALOG")
    b:SetNormalTexture(path .. "-Up")
    b:SetPushedTexture(path .. "-Down")
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Round", "ADD")
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("OnEnter", function(self) ControlTooltip(self, L[tip], f) end)
    b:SetScript("OnLeave", function()
        GameTooltip:Hide()
        if f:IsMouseOver() then OnEnter(f) elseif ns.ClearPlacementInfo then ns:ClearPlacementInfo() end
    end)
    b:SetScript("OnClick", function(self)
        if ns:IsLocked() or ns:IsFrozen(f.key) or InCombatLockdown() then return end
        GameTooltip:Hide()
        onClick(self)
    end)
    b:Hide()
    return b
end

local function CreateControls(f)
    f.closeBtn = CreateControl(f, "Interface\\Buttons\\UI-Panel-MinimizeButton", "TOPRIGHT", -2,
        "CLOSE_BUTTON_TIP", function()
            ns:PushUndo()
            ns:HideBlock(f.key)
        end)
    f.replaceBtn = CreateControl(f, "Interface\\Buttons\\UI-RotationRight-Button", "TOPLEFT", 2,
        "REPLACE_BUTTON_TIP", function()
            -- the menu belongs to the block, not to the arrows: they hide as soon as the
            -- mouse leaves the block, and a menu closes with the frame it belongs to
            ns:OpenReplaceMenu(f.key, f)
        end)
    -- the cross watches the mouse while shown and hides both buttons when it leaves
    f.closeBtn:SetScript("OnUpdate", function()
        if not ControlsWanted(f) then
            f.closeBtn:Hide()
            f.replaceBtn:Hide()
        end
    end)
end

-- Creates the frame of a block (icon, text, unlock highlight and name tag).
-- Styling and positioning are done afterwards by ApplyStyle.
local function CreateBlock(key)
    local f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    f.key = key
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) ns:BeginDrag(self) end)
    f:SetScript("OnDragStop", function(self) ns:EndDrag(self) end)
    f:SetScript("OnEnter", OnEnter)
    f:SetScript("OnLeave", OnLeave)
    f:SetScript("OnMouseDown", OnMouseDown)
    f:SetScript("OnMouseUp", OnMouseUp)
    -- an item dropped from the bags (Goal block): the click that drops it is handled there
    if ns.modules[key] and ns.modules[key].onItemDrop then
        local function Drop(fromClick)
            local kind, id = GetCursorInfo()
            if kind ~= "item" or not id then return false end
            ClearCursor()
            f.itemDropped = fromClick -- the mouse-up of this click must not also open the menu
            local ok, err = pcall(ns.modules[key].onItemDrop, id)
            if not ok then Print(tostring(err)) end
            return true
        end
        f:SetScript("OnReceiveDrag", function() Drop(false) end)
        f:HookScript("OnMouseDown", function() if GetCursorInfo() == "item" then Drop(true) end end)
    end
    if ns.modules[key] and ns.modules[key].onWheel then
        f:EnableMouseWheel(true)
        f:SetScript("OnMouseWheel", OnMouseWheel)
    end

    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.text = f:CreateFontString(nil, "OVERLAY")
    f.text:SetWordWrap(false)

    -- Visual cue while blocks are unlocked
    f.highlight = f:CreateTexture(nil, "OVERLAY")
    f.highlight:SetAllPoints()
    f.highlight:SetColorTexture(0.2, 0.6, 1, 0.25)
    f.highlight:Hide()

    f.tag = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.tag:SetPoint("BOTTOM", f, "TOP", 0, 2)
    f.tag:Hide()

    CreateControls(f)

    ns.frames[key] = f
    return f
end

function ns:EnsureFrame(key)
    return self.frames[key] or CreateBlock(key)
end

-- Background, border and font of a block frame from its settings (also used for the
-- style previews of Options.lua). f needs a .text FontString. Returns the inset: the
-- space the border takes inside the frame.
function ns:SkinBlockFrame(f, cfg)
    -- the border pieces copied at the joins of merged blocks (Merge.lua, ApplySeams) carry
    -- the previous look: a new skin always rebuilds them (switching styles left pieces of
    -- the old border, with its colors, at the joins)
    f.seamKey = nil
    local bg = self:FindMedia("background", cfg.bg)
    local border = self:FindMedia("border", cfg.border)
    local borderSize = cfg.borderSize
    -- a 2.0 border with "1 pixel" corners: a plain line one screen pixel wide
    if border.hd and cfg.edgeShape == "pixel" then
        border, borderSize = self:FindMedia("border", "solid"), 1
    end
    -- colors after the class-color and high-contrast options
    local sv = self.sv or {}
    local borderColor = (cfg.classColorBorder and self:GetClassColor()) or cfg.borderColor
    local bgColor = (cfg.classColorBg and self:GetClassColor(cfg.bgColor and cfg.bgColor.a)) or cfg.bgColor
    if sv.highContrast then
        bgColor = { r = bgColor.r, g = bgColor.g, b = bgColor.b, a = math.max(bgColor.a or 1, 0.9) }
    end
    local inset = border.file and math.floor(borderSize * border.insetRatio + 0.5) or 0

    f.nineSliceInfo = nil
    if border.hd then
        -- 2.0 styles: rounded corners of whole screen pixels, never more than half the
        -- block's height; the seams of fused groups treat the pieces as a nine-slice frame
        local e = math.max(2, math.min(borderSize or 10, math.floor(math.min(cfg.height or 24, cfg.width or 60) / 2)))
        e = self:PixelSize(e, f)
        self:ApplySkin(f, {
            kind = "hd", file = border.hd, size = e,
            border = borderColor, bg = bgColor, showFill = bg.file ~= nil,
        })
        f.nineSliceInfo = { edge = e }
        inset = math.floor(e * 0.25 + 0.5)
    elseif border.daylight then
        -- DaylightUI draws the whole frame: its background opacity follows the block's
        local px = math.max(1, math.min(4, borderSize or 2))
        self:ApplySkin(f, { kind = "daylight", borderPx = px, bgAlpha = bgColor and bgColor.a })
        inset = px
    elseif border.nineSlice and NineSliceUtil and NineSliceUtil.ApplyLayoutByName then
        -- Modern Blizzard frame: border and background come from its atlases, tinted
        -- with the block's colors (the chosen background only decides whether it shows)
        local edge = self:ApplySkin(f, {
            kind = "modern", layout = border.nineSlice,
            border = borderColor, bg = bgColor, showCenter = bg.file ~= nil, desaturate = border.desaturate,
        })
        inset = math.max(0, math.floor(edge - 4 + 0.5))
        f.nineSliceInfo = { edge = edge }
    elseif bg.file or border.file then
        self:ApplySkin(f, {
            kind = "backdrop",
            info = {
                bgFile = bg.file,
                edgeFile = border.file,
                edgeSize = border.file and self:PixelSize(borderSize, f) or nil,
                tile = bg.tile or false,
                tileSize = bg.tile and 32 or nil,
                insets = { left = inset, right = inset, top = inset, bottom = inset },
            },
            border = borderColor, bg = bgColor,
        })
    else
        self:ApplySkin(f, { kind = "none" })
    end

    -- SetFont returns false if the font file cannot be loaded: fall back to the game font
    -- accessibility: minimum text size, thick outline in high contrast mode
    local font = self:FindMedia("font", cfg.font)
    local flags = cfg.outline ~= "NONE" and cfg.outline or ""
    if sv.highContrast then flags = "THICKOUTLINE" end
    local size = math.max(cfg.fontSize + (font.sizeBoost or 0), sv.minFontSize or 0)
    if not f.text:SetFont(font.file, size, flags) then
        f.text:SetFont(STANDARD_TEXT_FONT, size, flags)
    end
    -- right after a change the game can still measure with the previous font (the block comes
    -- out too narrow and looks empty): every block is measured again a little later
    local fontSig = tostring(font.file) .. "|" .. size .. "|" .. flags
    if f.fontSig ~= fontSig then
        f.fontSig = fontSig
        self:RemeasureSoon()
    end
    if cfg.textShadow then
        f.text:SetShadowColor(0, 0, 0, 0.9)
        f.text:SetShadowOffset(1, -1)
    else
        f.text:SetShadowOffset(0, 0)
    end
    local tc = (cfg.classColorText and self:GetClassColor()) or cfg.textColor
    -- the style's text color, unless the block has a text color of its own
    local tint = cfg.textTint
    if tint and (tint.a or 0) > 0 and tc == cfg.textColor and tc.r == 1 and tc.g == 1 and tc.b == 1 then
        tc = tint
    end
    if cfg.monochrome then
        local v = 0.3 * tc.r + 0.59 * tc.g + 0.11 * tc.b
        tc = { r = v, g = v, b = v, a = tc.a }
    end
    f.text:SetTextColor(tc.r, tc.g, tc.b, tc.a or 1)
    f.text:SetJustifyH(cfg.justify)
    return inset
end

-- The text's right edge. Centered or right-aligned text with icons (coins) ends a few pixels to the
-- left, as far as the game draws past its own measure: Center and Right then sit where they say
-- (6/12: Right went over the edge, Center leaned right)
function ns:PlaceTextRight(f, cfg)
    if not f.textRightX then return end
    local shift = (cfg.justify == "CENTER" or cfg.justify == "RIGHT") and (f.textDrawnPast or 0) or 0
    f.text:SetPoint("RIGHT", f, "RIGHT", f.textRightX - shift, 0)
end

-- Applies a block's saved settings to its frame: size, strata, position
-- (docked, default-layout anchor, saved point or default point), skin,
-- font, icon/text layout. Then refreshes visibility and the group layout.
function ns:ApplyStyle(key)
    local f, cfg = self.frames[key], self.db.blocks[key]
    if not f or not cfg then return end

    f:SetScale(self:GetBlockScale(key))
    f:SetSize(cfg.width, cfg.height)
    -- in front of or behind Blizzard's frames; placement mode can change it for a while
    f:SetFrameStrata(self.tempStrata or cfg.strata)

    f:ClearAllPoints()
    if not self:AnchorDocked(f, cfg) and not self:AnchorToFrame(f, cfg) then
        if cfg.point then
            f:SetPoint(cfg.point[1], UIParent, cfg.point[2], cfg.point[3], cfg.point[4])
        else
            local p, rp, x, y = DefaultPoint(key)
            f:SetPoint(p, UIParent, rp, x, y)
        end
    end

    local inset = self:SkinBlockFrame(f, cfg)

    -- Icon to the left of the text, or alone in the center (launcher without label)
    local launcherLike = ns.IsLauncherKey(key) or (cfg.broker and cfg.broker.kind == "launcher")
    -- a "text only" style hides the icons, except the launchers' (they are the point)
    local showIcon = cfg.showIcon and not (cfg.hideIcons and not launcherLike)
    local iconOnly = showIcon and not cfg.showLabel and (launcherLike or cfg.showValue == false)
    -- icon size: chosen in pixels (to make every icon the same), or following the height
    -- (a size bigger than the height makes the block grow: see NeededSize in Merge.lua)
    local iconSize = (cfg.iconSize or 0) > 0 and cfg.iconSize
        or math.max(8, cfg.height - 2 * inset - 4)
    -- HD icons (Core/Looks.lua) draw a frame around a thin drawing: following the height, they
    -- take the block's whole height but 2 pixels on each side, whatever the border (27/11:
    -- they looked tiny at the usual size)
    if (cfg.iconSize or 0) <= 0 and ns.HDIconAtlas(f.key, cfg) then
        iconSize = math.max(iconSize, cfg.height - 4)
    end
    f.inset, f.iconSize, f.iconOnly = inset, iconSize, iconOnly
    -- an ornament between merged blocks (diamond, dot...) gets some room on both sides of the
    -- block (27/11: it touched the icons and the text); a plain line needs none
    local gap = (cfg.separators and ns.SEPARATOR_FILES[cfg.separatorStyle or "line"]) and 3 or 0
    f.sepGap = gap
    f.borderKey = cfg.border
    f.lineReach = self:GetBorderReach(cfg.border)
    f.icon:SetSize(self:IconPixelSize(f, iconSize), self:IconPixelSize(f, iconSize))
    f.icon:ClearAllPoints()
    f.text:ClearAllPoints()
    -- the anchor is kept: ns:SnapIcon (Merge.lua) puts the icon on whole pixels once placed
    f.iconPoint = nil
    if iconOnly then
        f.iconPoint = { "CENTER", 0, 0 }
        f.icon:SetPoint("CENTER")
    elseif showIcon then
        f.iconPoint = { "LEFT", 4 + inset + gap, 0 }
        f.icon:SetPoint("LEFT", f, "LEFT", 4 + inset + gap, 0)
        f.text:SetPoint("LEFT", f.icon, "RIGHT", 4, 0)
    else
        f.text:SetPoint("LEFT", f, "LEFT", 4 + inset + gap, 0)
    end
    f.textRightX = -4 - inset - gap
    self:PlaceTextRight(f, cfg)
    f.icon:SetShown(showIcon and true or false)
    self:StyleIcon(f, cfg)
    f.text:SetShown(not iconOnly)

    -- separator line of a spacer block in "line" mode
    if ns.IsSpacerKey(key) and cfg.spacerMode == "line" then
        f.sep = f.sep or f:CreateTexture(nil, "ARTWORK")
        local c = cfg.spacerColor or {}
        if cfg.spacerClassColor then c = self:GetClassColor(c.a or 0.6) or c end
        f.sep:SetColorTexture(c.r or 1, c.g or 0.82, c.b or 0, c.a or 0.6)
        f.sep:ClearAllPoints()
        -- whole screen pixels: a line thinner than a pixel can vanish when it moves
        local thin = self:PixelSize(cfg.spacerThickness or 2, f)
        if cfg.spacerOrientation == "horizontal" then
            f.sep:SetPoint("LEFT", f, "LEFT", 4 + inset, 0)
            f.sep:SetPoint("RIGHT", f, "RIGHT", -4 - inset, 0)
            f.sep:SetHeight(thin)
        else
            f.sep:SetPoint("TOP", f, "TOP", 0, -4 - inset)
            f.sep:SetPoint("BOTTOM", f, "BOTTOM", 0, 4 + inset)
            f.sep:SetWidth(thin)
        end
        f.sep:Show()
    elseif f.sep then
        f.sep:Hide()
    end

    -- progress bar: a band behind the text, filled by UpdateBlock
    f.bar = f.bar or f:CreateTexture(nil, "BACKGROUND", nil, 7)
    f.bar:ClearAllPoints()
    f.bar:SetPoint("TOPLEFT", f, "TOPLEFT", inset, -inset)
    f.bar:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", inset, inset)
    f.bar:Hide()
    f.barFraction = nil
    -- thin bar under the value instead (Core/Looks.lua), and the hover glow
    do
        local mod = self:GetModule(key)
        local left = (showIcon and not iconOnly) and (4 + inset + iconSize + 4) or (4 + inset)
        ns.PlaceThinBar(f, cfg, inset, left, cfg.progressBar and mod and mod.progress and not iconOnly)
        local e = f.nineSliceInfo and f.nineSliceInfo.edge or self:PixelSize(6, f)
        ns.PrepareLife(f, cfg, e)
    end

    f.tag:SetText(self:GetBlockName(key))
    f.lastText = nil -- the text will be rewritten (otherwise the alignment does not follow)
    f.fade = f.fade or 1
    self:ApplyAlpha(f)
    self:ApplyLock(f)
    self:UpdateVisibility(key, true)
    self:RequestLayout()
end

-- Shows the unlock highlight and name tag while blocks are unlocked
-- (tagHidden is set by Merge.lua to avoid overlapping tags in a group)
function ns:ApplyLock(f)
    local unlocked = not self:IsLocked()
    -- placement mode: blue tint, grey for a frozen group
    if self:IsFrozen(f.key) then
        f.highlight:SetColorTexture(0.6, 0.6, 0.6, 0.3)
    else
        f.highlight:SetColorTexture(0.2, 0.6, 1, 0.25)
    end
    f.highlight:SetShown(unlocked)
    f.tag:SetShown(unlocked and not f.tagHidden)
    if not unlocked and f.closeBtn then
        f.closeBtn:Hide()
        f.replaceBtn:Hide()
    end
end

-- Should this block be visible right now (enabled, combat/instance/empty rules)?
function ns:ShouldShow(key)
    local cfg = self.db.blocks[key]
    if not cfg or not cfg.enabled then return false end
    if self.allHidden then return false end -- key binding "show / hide all blocks"
    if self.brokerModeActive then return false end -- DataBroker mode: another addon shows the data
    local locked = self:IsLocked()
    if locked then -- when unlocked, everything is visible for placement
        if cfg.hideInCombat and self.state.inCombat then return false end
        if cfg.hideInInstance and self.state.inInstance then return false end
        if cfg.hideInVehicle and self.state.inVehicle then return false end
        if cfg.hideWhenResting and IsResting and IsResting() then return false end
    end
    -- empty blocks: hidden when locked; while placing, hidden only if the player chose to
    -- (the "Empty blocks" button of the placement banners, ns.placeHideEmpty)
    if locked or self.placeHideEmpty then
        -- a spacer merged with other blocks hides when none of them is shown
        -- (e.g. in the second row when every block in it is empty)
        if ns.IsSpacerKey(key) and not self.previewMode then
            local others, anyShown = 0, false
            for k in pairs(self:GetSubtree(self:GetRoot(key))) do
                if not ns.IsSpacerKey(k) then
                    others = others + 1
                    if self:ShouldShow(k) then anyShown = true break end
                end
            end
            if others > 0 and not anyShown then return false end
        end
        local mod = self:GetModule(key)
        if cfg.hideEmpty and mod and mod.isEmpty and not self.previewMode then
            local ok, empty = pcall(mod.isEmpty, cfg)
            if ok and empty then return false end
        end
    end
    return true
end

-- Shows or hides a block; refreshes its content when it appears (or when forced)
function ns:UpdateVisibility(key, forceUpdate)
    local f = self.frames[key]
    if not f then return end
    local show = self:ShouldShow(key)
    local wasShown = f:IsShown()
    f:SetShown(show)
    if show ~= wasShown then self:RequestLayout() end
    if show and (forceUpdate or not wasShown) then self:UpdateBlock(key) end
end

function ns:UpdateAllVisibility()
    for _, key in ipairs(self:GetBlockKeys()) do self:UpdateVisibility(key) end
end

-- Everything that depends on the locked state: highlights, visibility, grid,
-- placement banner, and the secure click overlays (SecureClicks.lua)
function ns:RefreshLockState()
    for _, f in pairs(self.frames) do self:ApplyLock(f) end
    self:UpdateAllVisibility()
    self:UpdateGrid()
    if self.UpdatePlacementBanner then self:UpdatePlacementBanner() end
    self:RequestOverlaySync()
end

-- (silent: no chat message, e.g. when Blizzard's Edit Mode opens or closes)
-- Placing: show or hide the blocks that hide when empty (Friends, Guild...). Not saved:
-- they show again the next time the blocks are unlocked.
function ns:SetPlaceHideEmpty(on)
    on = on and true or nil
    if self.placeHideEmpty == on then return end
    self.placeHideEmpty = on
    self:UpdateAllVisibility()
    if self.RefreshPlaceEmptyButtons then self:RefreshPlaceEmptyButtons() end
    if self.RequestLayout then self:RequestLayout() end
end

function ns:SetLocked(locked, silent)
    if not locked and self.DemoBlocksUnlock and self:DemoBlocksUnlock() then return end
    if locked then self.placeHideEmpty = nil end -- (the lock redraws everything below)
    self.db.locked = locked
    self:RefreshLockState()
    -- in front of or behind the Blizzard frames the blocks cover? (Layers.lua)
    if locked and self.OnBlocksLocked then self:OnBlocksLocked() end
    if self.RefreshOptions then self:RefreshOptions() end
    if not silent then Print(locked and L.CMD_LOCKED or L.CMD_UNLOCKED) end
    -- back to the game: free at once what placing the blocks left in memory (layouts,
    -- moves), instead of waiting for the game's slow cleaning; never in combat
    if locked then self:CleanMemorySoon() end
end

-- Frees what the options window or placing the blocks left in memory, one second later,
-- when the blocks are locked and the player is not in combat. The cleaning runs in small
-- steps, a few times a second, instead of one full pass: a full pass froze the game for a moment
local CLEAN_STEPS, CLEAN_STEP_SIZE = 200, 1500
local function CleanStep(left)
    local panel = _G["TesseraOptions"]
    if left <= 0 or not ns:IsLocked() or InCombatLockdown() or (panel and panel:IsShown()) then return end
    if collectgarbage("step", CLEAN_STEP_SIZE) then return end -- a whole cycle is done
    C_Timer.After(0.05, function() CleanStep(left - 1) end)
end
function ns:CleanMemorySoon()
    if self.lockCleanPending then return end
    self.lockCleanPending = true
    C_Timer.After(1, function()
        ns.lockCleanPending = nil
        CleanStep(CLEAN_STEPS)
    end)
end

-- Refreshes a block's text and icon from its module. mod.update(cfg, key)
-- returns the value to display and an optional threshold level (1-3).
-- Errors are reported once per block, then the block shows "N/A".
-- Helpers of UpdateBlock, kept outside it so no function is created on each update
local function InkColor(a, r, g, b)
    return ("|c%s%02x%02x%02x"):format(a,
        math.floor(tonumber(r, 16) * 0.38), math.floor(tonumber(g, 16) * 0.38), math.floor(tonumber(b, 16) * 0.38))
end
local function BlockIcon(mod, cfg)
    if mod.getIcon then return mod.getIcon(cfg) end
    return mod.icon
end

-- Measures every block again shortly after a font change. Several changes in a row (browsing
-- the font list) share the timers of the last one.
function ns:RemeasureSoon()
    if not C_Timer then return end
    self.remeasureToken = (self.remeasureToken or 0) + 1
    local token = self.remeasureToken
    local function Run()
        if token ~= self.remeasureToken then return end
        for _, key in ipairs(self:GetBlockKeys()) do
            local f = self.frames[key]
            if f and f.text then
                f.lastText = nil -- the text is written and measured again
                self:UpdateBlock(key)
            end
        end
    end
    C_Timer.After(0.15, Run)
    C_Timer.After(0.8, Run)
end

function ns:UpdateBlock(key)
    local f, cfg = self.frames[key], self.db.blocks[key]
    if not f or not cfg then return end
    local mod = self:GetModule(key)
    if not mod then return end
    -- Block that hides itself when empty: re-check its visibility on every update
    if mod.isEmpty and cfg.enabled then
        local show = self:ShouldShow(key)
        if show ~= f:IsShown() then
            f:SetShown(show)
            self:RequestLayout()
            -- e.g. new mail: flash the block once when it appears (not at login)
            if show and mod.alertOnShow and cfg.alert and self.alertsReady then self:Flash(f) end
            -- spacers merged with it may have to appear / disappear too
            for k in pairs(self.db.blocks) do
                if ns.IsSpacerKey(k) then self:UpdateVisibility(k) end
            end
        end
    end
    if not f:IsShown() then return end

    local ok, value, level
    if self.previewMode and mod.sample then
        -- preview mode: sample value (a function or a plain text)
        if type(mod.sample) == "function" then
            ok, value, level = pcall(mod.sample, cfg)
        else
            ok, value, level = true, mod.sample, 1
        end
    else
        ok, value, level = pcall(mod.update, cfg, key)
    end
    if not ok then
        if not self.errors[key] then
            self.errors[key] = tostring(value) -- kept for /tessera bug
            Print("[" .. self:GetBlockName(key) .. "] " .. tostring(value))
        end
        value, level = nil, nil
    end
    -- turning red: flash once (not at login, nor while placing blocks)
    -- (at most once a minute per block, so a value hovering around the threshold does not blink)
    if cfg.alert and level == 3 and f.lastLevel ~= 3 and self.alertsReady and self:IsLocked()
        and GetTime() - (f.lastFlash or 0) > 60 then
        f.lastFlash = GetTime()
        self:Flash(f)
    end
    f.lastLevel = level
    self:UpdateBar(f, cfg, mod, level)
    if value == nil then value = L.NA end
    value = tostring(value)
    -- "Show the value" unchecked: the icon alone, or the name when the icon is hidden too
    if cfg.showValue == false and not ns.IsLauncherKey(key) then
        value = ""
        if not cfg.showIcon and not cfg.showLabel then value = self:GetBlockName(key) end
    end
    if cfg.monochrome then
        -- black and white style: the colors and the small pictures (coins, currencies)
        -- written into the value go away
        value = value:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
    elseif cfg.colorize and level and self.LEVEL_COLORS[level] and value ~= "" then
        value = "|cff" .. self.LEVEL_COLORS[level] .. value .. "|r"
    end
    if cfg.inkColors then
        -- light background (Parchment): bright colors would not read, they get darker
        value = value:gsub("|c(%x%x)(%x%x)(%x%x)(%x%x)", InkColor)
    end

    local text = value
    if cfg.showLabel then
        local label = self:GetBlockName(key)
        text = (value ~= "") and L.LABEL_FORMAT:format(label, value) or label
    end
    -- Only touch the FontString when the text changed (avoids needless relayouts)
    if f.lastText ~= text then
        if f.lastText == nil then f.text:SetText("") end -- forces a redraw
        f.lastText = text
        f.text:SetText(text)
        -- a new layout only when the text needs another size: values that change every
        -- second (FPS, latency, coordinates, clock) would otherwise rebuild every bar each
        -- time, and that garbage made Tessera look like it used tens of megabytes
        local text_ = f.text
        local tw, drawnPast = ns.TextWidth(text_, text)
        if (drawnPast or 0) ~= (f.textDrawnPast or 0) then
            f.textDrawnPast = drawnPast
            self:PlaceTextRight(f, cfg)
        end
        local th = text_:GetStringHeight() or 0
        tw, th = math.ceil(tw), math.ceil(th)
        -- measured on the final text; a number then counts to it (Core/Looks.lua)
        ns.SetBlockText(f, cfg, text)
        -- a font the game has not loaded yet can measure 0 wide for a moment: measure again
        -- soon, or the block keeps that width and stays empty until its text changes
        if tw == 0 and text ~= "" and (f.measureTries or 0) < 5 and C_Timer then
            f.measureTries = (f.measureTries or 0) + 1
            f.lastText = nil
            C_Timer.After(0.2, function() self:UpdateBlock(key) end)
        elseif tw > 0 then
            f.measureTries = 0
        end
        if f.textW ~= tw or f.textH ~= th then
            f.textW, f.textH = tw, th
            self:RequestLayout()
        end
    end

    if cfg.showIcon then
        local okIcon, icon = pcall(BlockIcon, mod, cfg)
        if okIcon and icon then
            self:SetIcon(f.icon, icon)
            -- an icon can ask to be drawn bigger than the icon size (the corpse arrow: x1.5)
            local k = type(icon) == "table" and icon.scale or 1
            if f.iconSize then
                local size = self:IconPixelSize(f, f.iconSize * k)
                f.icon:SetSize(size, size)
            end
            self:StyleIcon(f, cfg)
        end
    end
end

-- Progress bar behind the text (option "progress bar", for modules with progress()).
-- Colored like the block's level, or blue-grey when the module gives no level.
function ns:UpdateBar(f, cfg, mod, level)
    if not f.bar then return end
    local fraction
    if cfg.progressBar and mod.progress then
        local ok, value = pcall(mod.progress, cfg)
        if ok and type(value) == "number" then fraction = math.max(0, math.min(1, value)) end
    end
    if not fraction then
        f.bar:Hide()
        if f.barTrack then f.barTrack:Hide() end
        f.barFraction = nil
        return
    end
    f.barFraction = fraction
    local hex = level and not cfg.monochrome and self.LEVEL_COLORS[level]
    if f.barThin then
        ns.ColorThinBar(f, cfg, hex)
        self:ResizeBar(f)
        return
    end
    local r, g, b, a
    if cfg.monochrome then
        r, g, b, a = 0.7, 0.7, 0.7, 0.3
    elseif hex then
        r, g, b, a = tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
            tonumber(hex:sub(5, 6), 16) / 255, 0.35
    else
        r, g, b, a = 0.35, 0.6, 1, 0.35
    end
    -- a bar texture from LibSharedMedia (the FlareUI style's "FlareUI Forever"), tinted
    -- by the color; without it (addon missing), the plain color
    local file = self:GetBarTextureFile(cfg.barTexture)
    if file then
        f.bar:SetTexture(file)
        f.bar:SetVertexColor(r, g, b, math.min(1, a + 0.15))
        f.barTextured = true
    else
        f.bar:SetVertexColor(1, 1, 1, 1)
        f.bar:SetColorTexture(r, g, b, a)
        f.barTextured = nil
    end
    self:ResizeBar(f)
end

-- Bar width follows the block's width (also called after a layout pass)
function ns:ResizeBar(f)
    if not (f.bar and f.barFraction) then return end
    local inner = f.barThin and (f:GetWidth() - f.barThin.left - f.barThin.right)
        or (f:GetWidth() - 2 * (f.inset or 0))
    local w = math.max(0, inner) * f.barFraction
    f.bar:SetWidth(math.max(0.01, w))
    -- a texture is cut at the fill, as a status bar does, not squeezed
    if f.barTextured then f.bar:SetTexCoord(0, math.max(0.001, f.barFraction), 0, 1)
    else f.bar:SetTexCoord(0, 1, 0, 1) end
    f.bar:SetShown(w >= 0.5)
end

-- File of a bar texture setting ("lsm:<name>", a LibSharedMedia status bar), nil if missing
function ns:GetBarTextureFile(setting)
    if type(setting) ~= "string" or setting:sub(1, 4) ~= "lsm:" then return nil end
    local LSM = self:GetLSM()
    return LSM and LSM:Fetch("statusbar", setting:sub(5), true) or nil
end

-- Short flash (three pulses) to draw attention to a block; with "Fewer animations"
-- (Accessibility tab) a still light for a moment instead
function ns:Flash(f)
    if self.sv and self.sv.reduceMotion then
        if not f.stillFlash then
            f.stillFlash = f:CreateTexture(nil, "OVERLAY")
            f.stillFlash:SetAllPoints()
            f.stillFlash:SetColorTexture(1, 1, 1, 0.3)
            f.stillFlash:SetBlendMode("ADD")
        end
        f.stillFlash:Show()
        C_Timer.After(1.5, function() f.stillFlash:Hide() end)
        return
    end
    if not f.flash then
        f.flash = f:CreateTexture(nil, "OVERLAY")
        f.flash:SetAllPoints()
        f.flash:SetColorTexture(1, 1, 1, 1)
        f.flash:SetBlendMode("ADD")
        f.flash:SetAlpha(0)
        local group = f.flash:CreateAnimationGroup()
        for i = 1, 3 do
            local up = group:CreateAnimation("Alpha")
            up:SetFromAlpha(0)
            up:SetToAlpha(0.5)
            up:SetDuration(0.2)
            up:SetOrder(2 * i - 1)
            local down = group:CreateAnimation("Alpha")
            down:SetFromAlpha(0.5)
            down:SetToAlpha(0)
            down:SetDuration(0.3)
            down:SetOrder(2 * i)
        end
        f.flashGroup = group
    end
    f.flashGroup:Stop()
    f.flashGroup:Play()
end

-- Opacity of a block: its own opacity x the hover-fade factor
function ns:ApplyAlpha(f)
    local cfg = self.db.blocks[f.key]
    if not cfg then return end
    f:SetAlpha((cfg.alpha or 1) * (f.fade or 1))
end

-- Hover fade: blocks with "fade out" stay faint until the mouse is over their
-- group (a merged group, plus its second row, reacts as one), and show in combat
-- if asked. Always fully shown while placing blocks.
local FADE_TIME = 0.3 -- seconds from shown to faint (or back), alpha changed every frame
local hovered = {} -- reused: UpdateFades runs 10 times a second
local fader -- frame whose OnUpdate moves every block's alpha toward its target

-- One step of the fade: each block's alpha moves toward f.fadeTarget at a steady
-- speed, every drawn frame, so it looks smooth; stops when every block is there
local function StepFades(_, elapsed)
    local step, busy = math.min(1, (elapsed or 0) / FADE_TIME), false
    if ns.sv and ns.sv.reduceMotion then step = 1 end -- "Fewer animations": at once
    for _, f in pairs(ns.frames) do
        local target, current = f.fadeTarget, f.fade or 1
        if target and math.abs(current - target) > 0.001 then
            if current < target then
                f.fade = math.min(target, current + step)
            else
                f.fade = math.max(target, current - step)
            end
            ns:ApplyAlpha(f)
            if math.abs(f.fade - target) > 0.001 then busy = true end
        end
    end
    if not busy then fader:SetScript("OnUpdate", nil) end
end

-- True when no shown block fades out and none is still moving or aiming away from full opacity:
-- UpdateFades then has nothing to do (no mouse test per block, 10 times a second)
local function NothingFades(self)
    for key, f in pairs(self.frames) do
        local cfg = self.db.blocks[key]
        if cfg and f:IsShown()
            and (cfg.fadeOut or math.abs((f.fade or 1) - 1) > 0.001 or (f.fadeTarget or 1) ~= 1) then
            return false
        end
    end
    return true
end

function ns:UpdateFades()
    if NothingFades(self) then return end
    wipe(hovered)
    for key, f in pairs(self.frames) do
        if f:IsShown() and f:IsMouseOver() then hovered[self:GetVisualRoot(key)] = true end
    end
    local locked = self:IsLocked()
    local moving = false
    for key, f in pairs(self.frames) do
        local cfg = self.db.blocks[key]
        if cfg and f:IsShown() then
            local target = 1
            if cfg.fadeOut and locked and not hovered[self:GetVisualRoot(key)]
                and not (cfg.fadeShowCombat and self.state.inCombat) then
                target = cfg.fadeAlpha or 0
            end
            f.fadeTarget = target
            if math.abs((f.fade or 1) - target) > 0.001 then moving = true end
        end
    end
    if moving then
        fader = fader or CreateFrame("Frame")
        self.fadeDriver = fader -- (read by the tests)
        if not fader:GetScript("OnUpdate") then fader:SetScript("OnUpdate", StepFades) end
    end
end

-- In a vehicle, or on a flight path (taxi): used by "Hide in a vehicle / on a flight"
function ns:UpdateVehicleState()
    self.state.inVehicle = (UnitHasVehicleUI and UnitHasVehicleUI("player"))
        or (UnitInVehicle and UnitInVehicle("player"))
        or (UnitOnTaxi and UnitOnTaxi("player")) or false
end

-- Preview mode: every block shows a sample value (and the blocks that hide when
-- empty are shown), to take screenshots for the addon's page
function ns:SetPreview(on)
    self.previewMode = on or nil
    self:UpdateAllVisibility()
    self:UpdateAll()
    Print(on and L.PREVIEW_ON or L.PREVIEW_OFF)
end

function ns:UpdateAll()
    for _, key in ipairs(self:GetBlockKeys()) do self:UpdateBlock(key) end
end

-- Creates, skins or hides blocks according to the active profile
function ns:RefreshAllBlocks()
    local active = {}
    local keys = self:GetBlockKeys()
    for _, key in ipairs(keys) do
        active[key] = true
        self:EnsureFrame(key)
    end
    -- forget every old anchor first: after a profile or layout change, a block may
    -- now be docked to a block that was docked to it before, and anchoring it while
    -- the old anchor still exists would make a loop (the game refuses it)
    for _, f in pairs(self.frames) do f:ClearAllPoints() end
    for _, key in ipairs(keys) do self:ApplyStyle(key) end
    for key, f in pairs(self.frames) do
        if not active[key] then f:Hide() end
    end
    self:UpdateGrid()
    if self.RefreshOptions then self:RefreshOptions() end
end

-- Seam length at inner corners, specific to each border: the value chosen by
-- the user (saved account-wide) or the border's original value
function ns:GetBorderReach(borderKey)
    local custom = self.sv and self.sv.borderReach and self.sv.borderReach[borderKey]
    if custom then return custom end
    return self:FindMedia("border", borderKey).reach or 0.5
end

function ns:HasCustomBorderReach(borderKey)
    return self.sv and self.sv.borderReach and self.sv.borderReach[borderKey] ~= nil
end

-- value = nil: back to the original value
function ns:SetBorderReach(borderKey, value)
    self.sv.borderReach = self.sv.borderReach or {}
    self.sv.borderReach[borderKey] = value
    for _, key in ipairs(self:GetBlockKeys()) do self:ApplyStyle(key) end
end

-- Disables a block (Ctrl+click in placement mode); it can be re-enabled in the options
-- Takes a block off the screen: it leaves its group (the blocks around it close the
-- gap), keeps its look and settings, and goes on following the game in the background.
-- The caller pushes the undo state.
function ns:RemoveBlock(key)
    local cfg = self.db.blocks[key]
    if not cfg then return end
    local regroup = ns.LeaveGroupData(self.db.blocks, key)
    if cfg.enabled then cfg.keepLook = true end
    cfg.enabled = false
    if regroup then
        self:RefreshAllBlocks()
        self:RequestLayout()
    else
        self:ApplyStyle(key)
    end
end

function ns:HideBlock(key)
    local cfg = self.db.blocks[key]
    if not cfg then return end
    GameTooltip:Hide()
    self:RemoveBlock(key)
    Print(L.BLOCK_HIDDEN:format(self:GetBlockName(key)))
    if self.RefreshOptions then self:RefreshOptions() end
end

-- Restores a block's default settings (a launcher keeps what it launches)
-- Puts a block's settings back to their defaults. Its place is kept (position,
-- merges, visibility, group scale): otherwise the block and every block merged
-- with it would jump to a default spot.
local KEEP_ON_RESET = { "point", "dock", "anchor", "enabled", "scale", "frozen", "launcher", "broker", "brokerShare" }
-- Puts block newKey exactly where block oldKey is, without moving anything else:
--   * newKey takes oldKey's place (its dock, or its free position / anchor if it
--     heads a group, with the group's scale and frozen state), and every block
--     docked or hanging on oldKey now follows newKey;
--   * newKey takes oldKey's look (size, font, frame...) so it fits in the group;
--   * oldKey is hidden. If newKey was shown somewhere else, the two blocks swap
--     places instead (each keeps its own look).
--   * a spacer replaced by a block is deleted (the ready-made layouts leave spacers
--     in their bars for this); the block takes its font and frame, not its size.
-- Undoable with Ctrl + Z in placement mode. Returns true when done.
-- The group's own settings (screen edges, stretch, group look) are carried by its
-- first block, so they move with the place too.
function ns:ReplaceBlock(oldKey, newKey)
    local blocks = self.db.blocks
    local old, new = blocks[oldKey], blocks[newKey]
    if not old or not new or oldKey == newKey or InCombatLockdown() then return false end
    self:PushUndo()
    local swap = new.enabled and self.frames[newKey] ~= nil
    -- A hidden block can still hold its old place in a chain (other hidden blocks docked
    -- on it). It leaves that chain first: what was docked or hung on it now follows what
    -- it followed. Otherwise, once it takes its new place, the old chain can loop back on
    -- it and the layout cuts the loop somewhere else: a whole bar came apart.
    if not swap then ns.LeaveGroupData(blocks, newKey) end
    -- every reference to one of the two blocks now points to the other
    -- (a swap) or to the new one (a replacement)
    local function Relabel(k)
        if k == oldKey then return newKey end
        if swap and k == newKey then return oldKey end
        return k
    end
    for _, cfg in pairs(blocks) do
        if cfg.dock then cfg.dock.to = Relabel(cfg.dock.to) end
        if cfg.anchor then
            if cfg.anchor.below then cfg.anchor.below = Relabel(cfg.anchor.below) end
            if cfg.anchor.above then cfg.anchor.above = Relabel(cfg.anchor.above) end
        end
    end
    -- then the place itself moves (both ways for a swap)
    local oldPlace, newPlace = {}, {}
    for _, field in ipairs(PLACE_FIELDS) do
        oldPlace[field], newPlace[field] = old[field], new[field]
    end
    for _, field in ipairs(PLACE_FIELDS) do
        new[field] = oldPlace[field]
        old[field] = swap and newPlace[field] or nil
    end
    new.enabled = true
    local spacer = not swap and ns.IsSpacerKey(oldKey)
    if not swap then
        old.enabled = false
        old.keepLook = true
        -- the new block blends in: same size and look as the one it replaces
        -- (a spacer only gives its look: its size is just some room)
        for _, k in ipairs(STYLE_KEYS) do
            if not (spacer and k == "height") then new[k] = DeepCopy(old[k]) end
        end
        if not spacer then new.width = old.width end
    end
    if spacer then
        blocks[oldKey] = nil
        if self.frames[oldKey] then self.frames[oldKey]:Hide() end
    end
    self:RefreshAllBlocks()
    self:RequestLayout()
    if swap then
        Print(L.REPLACE_SWAPPED:format(self:GetBlockName(oldKey), self:GetBlockName(newKey)))
    else
        Print(L.REPLACE_DONE:format(self:GetBlockName(newKey), self:GetBlockName(oldKey)))
    end
    return true
end

function ns:ResetBlock(key)
    local cfg = self:GetBlockDefaults(key)
    local old = self.db.blocks[key]
    if old then
        for _, field in ipairs(KEEP_ON_RESET) do cfg[field] = self.DeepCopy(old[field]) end
    end
    self.db.blocks[key] = cfg
    self:ApplyStyle(key)
end

-- Blocks (other than the source) whose style is locked, among some keys
local function CountLocked(self, keys, sourceKey)
    local n = 0
    for _, key in ipairs(keys) do
        local cfg = self.db.blocks[key]
        if key ~= sourceKey and cfg and cfg.styleLocked then n = n + 1 end
    end
    return n
end

-- Copies the appearance settings (STYLE_KEYS) of one block to all others. A locked block takes
-- the style only after a warning (it stays locked); confirmed = true once the player said yes.
function ns:CopyStyleToAll(sourceKey, confirmed)
    local src = self.db.blocks[sourceKey]
    if not src then return end
    if not confirmed then
        local locked = CountLocked(self, self:GetBlockKeys(), sourceKey)
        if locked > 0 and ns.ShowDialog then
            ns:ShowDialog("TESSERA_STYLE_LOCKED_COPY", locked, nil, { source = sourceKey })
            return
        end
    end
    if self.PushUndo then self:PushUndo(true) end -- Undo brings the old looks back
    for _, key in ipairs(self:GetBlockKeys()) do
        local cfg = self.db.blocks[key]
        -- confirmed = "unlocked": the locked blocks keep their look (27/11)
        if key ~= sourceKey and not (confirmed == "unlocked" and cfg.styleLocked) then
            for _, k in ipairs(STYLE_KEYS) do cfg[k] = DeepCopy(src[k]) end
            self:ApplyStyle(key)
        end
    end
end

-- Same, limited to the block's group (GetStyleGroup: the bar and its rows, spacers
-- included so they keep blending in). Returns false when the block is alone.
function ns:CopyStyleToGroup(sourceKey, confirmed)
    local src = self.db.blocks[sourceKey]
    local members = self:GetStyleGroup(sourceKey)
    if not src or #members < 2 then return false end
    if not confirmed then
        local locked = CountLocked(self, members, sourceKey)
        if locked > 0 and ns.ShowDialog then
            ns:ShowDialog("TESSERA_STYLE_LOCKED_COPY", locked, nil, { source = sourceKey, group = true })
            return true
        end
    end
    if self.PushUndo then self:PushUndo(true) end
    for _, key in ipairs(members) do
        local cfg = self.db.blocks[key]
        if key ~= sourceKey and not (confirmed == "unlocked" and cfg.styleLocked) then
            for _, k in ipairs(STYLE_KEYS) do cfg[k] = DeepCopy(src[k]) end
            self:ApplyStyle(key)
        end
    end
    if self.RequestLayout then self:RequestLayout() end
    return true
end

---------------------------------------------------------------------------
-- Default layout: a compact bar centered at the top of the screen
-- (icon + value), in FlareUI style if FlareUI is installed
---------------------------------------------------------------------------
-- Total width 568 px and position (top, centered, 6 px from the edge): those of
-- FlareUI's default XP bar. Without FlareUI, the bar takes that spot;
-- with FlareUI, it sits 6 px below its XP bar.
-- Widths are minimums; below FlareUI's XP bar, the visible blocks share its
-- full width (friends and guild hide themselves when empty)
local BASE_ROW = {
    { key = "gold",       width = 120 },
    { key = "bags",       width = 64 },
    { key = "durability", width = 64 },
    { key = "fps",        width = 72 },
    { key = "latency",    width = 72 },
    { key = "guild",      width = 64 },
    { key = "friends",    width = 52 },
    { key = "time",       width = 60 },
}
-- "Essentials" (the layout of a first install, 1.6.1): one bar of blocks that are always shown, so
-- a new player sees every block placed for them; the others wait in the options
local ESSENTIAL_ROW = {
    { key = "talents",    width = 52 },
    { key = "gold",       width = 120 },
    { key = "bags",       width = 64 },
    { key = "durability", width = 64 },
    { key = "guild",      width = 64 },
    { key = "friends",    width = 52 },
    { key = "fps",        width = 72 },
    { key = "played",     width = 60 },
    { key = "whispers",   width = 52 },
}
-- Second row, under the base bar: blocks that hide themselves when they have
-- nothing to show. The row only appears when one of them has something to show,
-- and its visible blocks share the base bar's width.
local SECOND_ROW = { "mail", "whispers", "reputation", "currency", "reagents", "ammo", "instances" }
local SECOND_ROW_WIDTH = 60
-- "Double bar" layout: the same top bar, a second bar always shown with WoW Forever's
-- own blocks, and under it the usual row of blocks that hide when empty
local FOREVER_ROW = { "legacy", "comprehension", "camping", "honor", "weaponSkills" }
local IN_SECOND_ROW = {}
for _, key in ipairs(SECOND_ROW) do IN_SECOND_ROW[key] = true end
local BASE_TOP, BASE_HEIGHT = -6, 24
local BASE_GAP = 6                     -- space below FlareUI's XP bar
local FLAREUI_XPBAR = "FlareUI_XPBar"

-- Default group, centered automatically (cfg.anchor = { frame, gap, top }):
--   frame exists and is shown: below that frame (FlareUI's XP bar), "gap" px away
--   frame hidden (max level):  in its place
--   no frame:                  at the top of the screen, "top" px from the edge
-- f.centerOffset (computed by UpdateLayout) centers the whole group on the reference.
-- Returns false when the block has no such anchor (caller then uses cfg.point).
-- The frame a top bar follows: its own, or FlareUI's XP bar for a bar of the default
-- layout made before this was saved (anchor.top without a frame)
function ns.AnchorFrameName(anchor)
    if not anchor then return nil end
    return anchor.frame or (anchor.top and FLAREUI_XPBAR) or nil
end

local hookedFrames = {}
function ns:AnchorToFrame(f, cfg)
    local anchor = cfg.anchor
    if not anchor then return false end
    local offset = f.centerOffset or 0
    -- second row: below another group's head block (centering offset from Merge.lua)
    -- bottom bar: centered at the bottom of the screen
    if anchor.bottom then
        f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOM", offset, anchor.bottom)
        return true
    end
    local hang = ns.HangTarget(anchor)
    if hang then
        local base = self.frames[hang]
        if base and hang ~= f.key then
            -- row aligned on one edge of the block below instead of centered
            -- (above a group in a screen corner: starts at the screen's edge)
            if anchor.align == "LEFT" then
                f:SetPoint("BOTTOMLEFT", base, "TOPLEFT", 0, (anchor.gap or 0) + (f.hangDrop or 0))
            elseif anchor.align == "RIGHT" then
                f:SetPoint("BOTTOMRIGHT", base, "TOPRIGHT", 0, (anchor.gap or 0) + (f.hangDrop or 0))
            elseif anchor.above then
                f:SetPoint("BOTTOMLEFT", base, "TOPLEFT", offset, (anchor.gap or 0) + (f.hangDrop or 0))
            else
                f:SetPoint("TOPLEFT", base, "BOTTOMLEFT", offset, -(anchor.gap or 0) - (f.hangDrop or 0))
            end
            return true
        end
        return false
    end
    local name = ns.AnchorFrameName(anchor)
    local target = name and _G[name]
    if not target or not target.GetBottom then
        f:SetPoint("TOPLEFT", UIParent, "TOP", offset, anchor.top or BASE_TOP)
        return true
    end
    -- Follow the target showing/hiding (e.g. XP bar hidden at max level).
    -- HookScript is used rather than SetScript so the other addon's frame is not tainted.
    if not hookedFrames[target] then
        hookedFrames[target] = true
        local function Reanchor()
            if ns.built then
                for _, key in ipairs(ns:GetBlockKeys()) do
                    local c = ns.db.blocks[key]
                    if c and c.anchor and not c.dock then ns:ApplyStyle(key) end
                end
            end
        end
        target:HookScript("OnShow", Reanchor)
        target:HookScript("OnHide", Reanchor)
        -- its width changes (FlareUI's settings): the bar is laid out again
        target:HookScript("OnSizeChanged", function() if ns.built then ns:RequestLayout() end end)
    end
    if target:IsShown() then
        f:SetPoint("TOPLEFT", target, "BOTTOMLEFT", offset, -(anchor.gap or BASE_GAP))
    else
        f:SetPoint("TOPLEFT", target, "TOPLEFT", offset, 0)
    end
    return true
end

-- A group placed relative to a frame or the screen center (the ready-made bars:
-- centered at the top or the bottom, under FlareUI's XP bar) is placed once, then
-- keeps a fixed position like any group dropped by the player: no recentering when
-- blocks hide or grow, nothing follows another addon's frame. Second rows hanging
-- under a bar (anchor.below / above) stay hanging. Not in combat.
function ns:FreezeAnchoredGroups()
    if not self.db or InCombatLockdown() then return end
    for key, cfg in pairs(self.db.blocks) do
        local f, a = self.frames[key], cfg.anchor
        -- a second row keeps hanging under its bar (their borders stay joined), at the
        -- offset it has now, its blocks at the width they have now: breaking the bar
        -- or hiding a block no longer moves it
        if f and type(a) == "table" and ns.HangTarget(a) and not a.fixed and not self:GetDockTarget(key)
            and f.centerOffset then
            a.offset, a.fixed, a.fill = f.centerOffset, true, nil
            for member in pairs(self:GetSubtree(key)) do
                local m, mcfg = self.frames[member], self.db.blocks[member]
                if m and mcfg and m:GetWidth() > 1 then mcfg.width = math.floor(m:GetWidth() + 0.5) end
            end
        end
        if f and type(a) == "table" and not ns.HangTarget(a) and not self:GetDockTarget(key) then
            local l, b, r, t = self:GetRectUI(f)
            if l then
                cfg.point = self:MakeRelativePoint(l, b, r, t, f:GetEffectiveScale() / UIParent:GetEffectiveScale())
                cfg.anchor = nil
                f.centerOffset = nil
                f:ClearAllPoints()
                f:SetPoint(cfg.point[1], UIParent, cfg.point[2], cfg.point[3], cfg.point[4])
            end
        end
    end
    self:RequestLayout()
end

-- Horizontal offset that centers the group (width groupWidth, head at headX
-- from the group's left edge) on its anchor's reference
function ns:GetCenterOffset(cfg, groupWidth, headX, f)
    local name = ns.AnchorFrameName(cfg.anchor)
    local target = name and _G[name]
    if target and target.GetWidth and target:GetWidth() > 0 then
        -- the target's width, converted to the block's own units (it may have its own scale)
        local width = target:GetWidth()
        if f then width = width * target:GetEffectiveScale() / f:GetEffectiveScale() end
        return (width - groupWidth) / 2 + headX
    end
    return -groupWidth / 2 + headX
end

-- Builds the default layout (BASE_ROW) into profile p: one row of merged blocks
-- Ready-made layouts (Profiles tab). "essentials" is the default one (a first install).
--   essentials one bar at the top, every block always shown (nothing hidden when empty)
--   top      bar at the top of the screen (under FlareUI's XP bar if present)
--   forever  the same bar, and a second bar always shown with WoW Forever's own blocks
--   bottom   bar at the bottom of the screen, its second row above it
--   left     column on the left of the screen, every block stacked
--   compact  top bar with small blocks, sized to their content
--   gryphons two groups in the bottom corners of the screen, WoW Forever blocks included
--   rampart  a bar stuck to the top edge, stretched over the whole width (see EDGE_LAYOUTS)
ns.PRESETS = { "essentials", "top", "forever", "bottom", "left", "compact", "gryphons", "rampart" }

-- Last step of every ready-made layout: icon without label on all data blocks
-- (even hidden ones), the theme's look, remembered for future blocks
local function FinishBaseLayout(self, p)
    for key, cfg in pairs(p.blocks) do
        -- spacers (the Rampart bar makes some) keep no icon and no label (Braincell1980, 27/11)
        if not cfg.launcher and not self.IsSpacerKey(key) then cfg.showIcon, cfg.showLabel = true, false end
        self:ApplyThemeToCfg(cfg)
    end
    p.groupDefaults = p.groupDefaults or {}
    p.groupDefaults.showIcon, p.groupDefaults.showLabel = true, false
    p.initialized = true
end

-- "Around the gryphons": one group in each bottom corner of the screen, on both
-- sides of the action bars. Anchored to the screen's corners (a plain cfg.point),
-- so it fits every resolution and interface, whatever the action bars look like.
-- Each group is a clean rectangle, 2 blocks wide and 3 rows high (about the height
-- of two action bars). "rows" go from the bottom up, each row from the corner toward
-- the center. The group is built as two columns: blocks merged vertically share one
-- width (Merge.lua), so each column is as wide as its widest block and the edges stay
-- straight; no block of the group hides when empty, so no hole either.
-- Blocks that do not exist on this client (WoW Forever ones elsewhere) are skipped.
local GRYPHON_GROUPS = {
    { corner = "BOTTOMLEFT", x = 4, inward = "RIGHT",
      rows = { { "legacy", "comprehension" }, { "durability", "camping" }, { "gold", "bags" } } },
    { corner = "BOTTOMRIGHT", x = -4, inward = "LEFT",
      rows = { { "time", "date" }, { "latency", "fps" }, { "honor", "weaponSkills" } } },
}
local GRYPHON_WIDTH, GRYPHON_Y = 56, 4

function ns:ApplyGryphonsLayout(p)
    local used = {}
    local function Present(list)
        local out = {}
        for _, key in ipairs(list) do
            if p.blocks[key] and self.modules[key] then table.insert(out, key) end
        end
        return out
    end
    local function Prepare(key)
        local cfg = p.blocks[key]
        cfg.enabled = true
        cfg.width, cfg.height = GRYPHON_WIDTH, BASE_HEIGHT
        cfg.anchor, cfg.point, cfg.dock = nil, nil, nil
        cfg.hideEmpty = false -- a hidden block would leave a hole in the rectangle
        used[key] = true
        return cfg
    end
    for _, g in ipairs(GRYPHON_GROUPS) do
        local corner, inner -- previous block of each column (corner side, center side)
        for _, row in ipairs(g.rows) do
            local keys = Present(row)
            local a, b = keys[1], keys[2]
            if a then
                local cfg = Prepare(a)
                if corner then
                    cfg.dock = { to = corner, side = "TOP" }
                else
                    cfg.point = { g.corner, g.corner, g.x, GRYPHON_Y }
                end
                corner = a
            end
            if b then
                local cfg = Prepare(b)
                if inner then
                    cfg.dock = { to = inner, side = "TOP" }
                else
                    cfg.dock = { to = a, side = g.inward }
                end
                inner = b
            end
        end
    end
    -- every other data block starts hidden (the player can turn it on in the Blocks tab)
    for key, cfg in pairs(p.blocks) do
        if self.modules[key] and not used[key] then cfg.enabled = false end
    end
end

-- Bars stuck to a screen edge. Each bar is a list of blocks from left to right (or top
-- to bottom for a column); SPACER marks an empty spacer block, several in a row rather
-- than one huge one, so each can later be replaced by a block ("Replace with..."). A bar
-- along the top or bottom edge is stuck to it and stretched over the whole width: only
-- its spacers stretch (see Merge.lua), the blocks keep their size.
local SPACER = "|spacer"
local EDGE_LAYOUTS = {
    -- Rampart Walk ("Chemin de ronde"): the character on the left, WoW Forever in the
    -- center, system information (FPS, latency, clock, date) on the right
    rampart = {
        { edge = "TOP", items = { "zone", "gold", "bags", "durability", SPACER, SPACER, SPACER,
            "legacy", "comprehension", "camping", SPACER, SPACER, SPACER,
            "mail", "fps", "latency", "time", "date" } },
    },
}
local EDGE_WIDTH = 56

function ns:ApplyEdgeLayout(p, preset)
    local used = {}
    local function NewSpacer()
        local n = 1
        while p.blocks[self.SPACER_PREFIX .. n] do n = n + 1 end
        local key = self.SPACER_PREFIX .. n
        p.blocks[key] = self:GetBlockDefaults(key)
        p.blocks[key].width = 8 -- a stretched bar gives its spacers the room left
        return key
    end
    for _, bar in ipairs(EDGE_LAYOUTS[preset] or {}) do
        local keys = {}
        for _, item in ipairs(bar.items) do
            if item == SPACER then
                table.insert(keys, NewSpacer())
            elseif p.blocks[item] and self.modules[item] then
                table.insert(keys, item)
            end
        end
        local column = bar.edge == "LEFT" or bar.edge == "RIGHT"
        for i, key in ipairs(keys) do
            local cfg = p.blocks[key]
            cfg.enabled = true
            cfg.height = BASE_HEIGHT
            if not self.IsSpacerKey(key) then cfg.width = EDGE_WIDTH end
            cfg.anchor, cfg.point, cfg.dock, cfg.edges, cfg.stretch = nil, nil, nil, nil, nil
            -- one bar: every block always shown (a hidden one would leave a hole in it)
            if not self.IsSpacerKey(key) then cfg.hideEmpty = false end
            used[key] = true
            if i > 1 then
                cfg.dock = { to = keys[i - 1], side = column and "BOTTOM" or "RIGHT" }
            elseif column then
                cfg.point = { bar.edge, bar.edge, 0, 60 }
                cfg.edges = { [bar.edge] = true }
            else
                local corner = bar.edge .. "LEFT"
                cfg.point = { corner, corner, 0, 0 }
                cfg.edges = { [bar.edge] = true, LEFT = true, RIGHT = true }
                cfg.stretch = bar.edge
            end
        end
    end
    for key, cfg in pairs(p.blocks) do
        if self.modules[key] and not used[key] then cfg.enabled = false end
    end
end

function ns:ApplyBaseLayout(p, preset)
    preset = preset or "essentials"
    -- layouts showing off the WoW Forever blocks: lines between merged blocks, in
    -- the color of the style's border
    local function WithSeparators()
        for _, cfg in pairs(p.blocks) do
            if not cfg.launcher then
                local c = cfg.borderColor or { r = 1, g = 1, b = 1 }
                cfg.separators = true
                cfg.separatorColor = { r = c.r, g = c.g, b = c.b, a = 0.5 }
            end
        end
    end
    if EDGE_LAYOUTS[preset] then
        self:ApplyEdgeLayout(p, preset)
        FinishBaseLayout(self, p)
        WithSeparators()
        return
    end
    if preset == "gryphons" then
        self:ApplyGryphonsLayout(p)
        FinishBaseLayout(self, p)
        WithSeparators()
        return
    end
    local vertical = preset == "left"
    local compact = preset == "compact"
    local height = compact and 20 or BASE_HEIGHT
    local mainRow = preset == "essentials" and ESSENTIAL_ROW or BASE_ROW
    local total = 0
    for _, item in ipairs(mainRow) do total = total + item.width end

    -- First block placed, the following ones merged to it (right, or below in a column)
    local x, previous = -total / 2, nil
    for _, item in ipairs(mainRow) do
        local cfg = p.blocks[item.key]
        if cfg then
            cfg.enabled = true
            cfg.width = compact and 16 or item.width
            cfg.height = height
            if compact then cfg.fontSize = 11 end
            cfg.showIcon = true
            cfg.showLabel = false
            cfg.anchor, cfg.point, cfg.dock = nil, nil, nil
            cfg.hideEmpty = false -- the bar only holds blocks that are always shown
            if previous then
                cfg.dock = { to = previous, side = vertical and "BOTTOM" or "RIGHT" }
            elseif preset == "left" then
                cfg.point = { "TOPLEFT", "LEFT", 12, 160 }
            elseif preset == "bottom" then
                cfg.point = { "BOTTOMLEFT", "BOTTOM", math.floor(x + 0.5), 140 }
                cfg.anchor = { bottom = 140 } -- kept centered at the bottom of the screen
            else
                cfg.point = { "TOPLEFT", "TOP", math.floor(x + 0.5), BASE_TOP }
                -- under FlareUI's XP bar whenever it exists, also when FlareUI or its XP bar
                -- is turned on later (without it, at the top of the screen)
                -- placed once (FreezeAnchoredGroups): centered at the top, under FlareUI's XP
                -- bar if it is shown; then it stays where it is, like any group
                cfg.anchor = { top = BASE_TOP, frame = FLAREUI_XPBAR, gap = BASE_GAP }
            end
            previous = item.key
        end
        x = x + item.width
    end

    -- "Essentials": the bar alone, no row of blocks that hide when empty; the other info blocks wait
    -- in the options (launchers, DataBroker blocks and spacers keep their own state)
    if preset == "essentials" then
        local inRow = {}
        for _, item in ipairs(ESSENTIAL_ROW) do inRow[item.key] = true end
        for key, cfg in pairs(p.blocks) do
            if not inRow[key] and not (ns.IsLauncherKey(key) or ns.IsBrokerKey(key) or ns.IsSpacerKey(key)) then
                cfg.enabled = false
            end
        end
        FinishBaseLayout(self, p)
        return
    end

    -- Second row (blocks that hide when empty): below the bar, above it for a
    -- bottom bar, or simply further down the column
    local last = previous
    -- "Double bar": a second bar always shown (WoW Forever's blocks), then the usual row
    -- of blocks that hide when empty, under that second bar
    local rows = preset == "forever" and { { FOREVER_ROW, BASE_ROW[1].key }, { SECOND_ROW, FOREVER_ROW[1] } }
        or { { SECOND_ROW, BASE_ROW[1].key } }
    for _, row in ipairs(rows) do
        local keys, hangFrom = row[1], row[2]
        previous = nil
        for _, key in ipairs(keys) do
            local cfg = p.blocks[key]
            if cfg then
                cfg.enabled = true
                if preset == "forever" then cfg.hideEmpty = IN_SECOND_ROW[key] or false end
                cfg.width = compact and 16 or SECOND_ROW_WIDTH
                cfg.height = height
                if compact then cfg.fontSize = 11 end
                cfg.point, cfg.anchor, cfg.dock = nil, nil, nil
                if vertical then
                    cfg.dock = { to = previous or last, side = "BOTTOM" }
                    last = key
                elseif previous then
                    cfg.dock = { to = previous, side = "RIGHT" }
                elseif preset == "bottom" then
                    -- placed once (fixed), lined up with the bar's left edge: it never recenters
                    cfg.anchor = { above = hangFrom, fill = true, gap = 0, fixed = true, offset = 0 }
                else
                    cfg.anchor = { below = hangFrom, fill = true, gap = 0, fixed = true, offset = 0 }
                end
                previous = key
            end
        end
    end

    FinishBaseLayout(self, p)
end

-- Settings taken from a visible block when a never-placed block appears
local ADOPT_KEYS = {
    "showIcon", "showLabel", "tooltip", "colorize", "autoWidth",
    "hideInCombat", "hideInInstance",
}

-- Visible data block used as a model (default row first)
function ns:GetReferenceBlock(exclude)
    local blocks = self.db.blocks
    for _, item in ipairs(BASE_ROW) do
        local cfg = blocks[item.key]
        if item.key ~= exclude and cfg and cfg.enabled and not cfg.launcher then return item.key end
    end
    local keys = {}
    for key, cfg in pairs(blocks) do
        if key ~= exclude and cfg.enabled and not cfg.launcher and not ns.IsSpacerKey(key) then keys[#keys + 1] = key end
    end
    table.sort(keys)
    return keys[1]
end

-- Gives a data block the look and behavior settings of the reference block
function ns:AdoptReferenceStyle(key, refKey)
    local cfg, ref = self.db.blocks[key], refKey and self.db.blocks[refKey]
    if not cfg or not ref or cfg.launcher then return end
    for _, k in ipairs(STYLE_KEYS) do cfg[k] = self.DeepCopy(ref[k]) end
    for _, k in ipairs(ADOPT_KEYS) do cfg[k] = self.DeepCopy(ref[k]) end
end

-- A block added by an update to an existing profile: second-row blocks join the
-- end of the second row (created if needed, under the base bar); the others stay
-- hidden until the player enables them
function ns:AttachNewBlock(p, key)
    local cfg = p.blocks[key]
    if not cfg or not cfg.enabled then return end
    if not IN_SECOND_ROW[key] then
        cfg.enabled = false
        return
    end
    -- find the second row's head, then the end of its chain to the right
    local head
    for k, c in pairs(p.blocks) do
        if ns.HangTarget(c.anchor) and k ~= key then head = k end
    end
    -- end of a chain of blocks docked one after the other on `side`
    local function ChainEnd(start, side)
        local last, found = start, true
        while found do
            found = false
            for k, c in pairs(p.blocks) do
                if k ~= key and c.dock and c.dock.to == last and c.dock.side == side then
                    last, found = k, true
                    break
                end
            end
        end
        return last
    end
    -- same size and font as the blocks it joins (a compact bar stays compact)
    local function Match(model)
        cfg.width = model.width
        cfg.height, cfg.fontSize = model.height, model.fontSize
    end
    local baseKey = BASE_ROW[1].key
    local base = p.blocks[baseKey]
    if head then
        Match(p.blocks[head])
        cfg.dock = { to = ChainEnd(head, "RIGHT"), side = "RIGHT" }
    elseif base and not base.dock and base.anchor then
        Match(base)
        cfg.width = SECOND_ROW_WIDTH
        -- bottom bar: the second row goes above it
        cfg.anchor = base.anchor.bottom and { above = baseKey, fill = true, gap = 0 }
            or { below = baseKey, fill = true, gap = 0 }
    elseif base and not base.dock and ChainEnd(baseKey, "BOTTOM") ~= baseKey then
        -- column layout: added at the bottom of the column
        Match(base)
        cfg.dock = { to = ChainEnd(baseKey, "BOTTOM"), side = "BOTTOM" }
    else
        cfg.enabled = false -- the player moved the base bar away: no automatic place
    end
end

-- Resets the active profile to the default layout (launchers included)
-- (preset: one of ns.PRESETS, "essentials" by default)
-- Resets EVERYTHING: the saved variables are emptied (every profile, block, launcher,
-- setting, gold history, offers already shown...) and the interface reloads, so
-- Tessera starts again exactly as on a first install. Used by every "reset" button
-- and by /tessera reset (the ready-made layouts use ResetProfile instead).
function ns:ResetEverything()
    if InCombatLockdown() then
        Print(L.RESET_IN_COMBAT)
        return
    end
    ns:ClearAllData()
    ReloadUI()
end

-- The first half of the reset, run on its own by the secure Reload button of the reset
-- window (Core/SecureClicks.lua), which then reloads with the game's own /reload.
-- Nothing may write into the old table on the way out: the global is cleared, and
-- the game saves "no data" for Tessera.
function ns:ClearAllData()
    if InCombatLockdown() then return end
    TesseraDB = nil
    Print(L.CMD_RESET)
end

-- Shows a ready-made layout, without the message nor the Edit Mode offer: the quick
-- tour tries them one after the other, then the player keeps one or gets theirs back
function ns:TryPreset(preset)
    -- the player's style stays: a layout changes the placement, not the look
    local old = self.sv.profiles[self.profileName] or {}
    self.sv.profiles[self.profileName] = { pendingPreset = preset, theme = old.theme, autoTheme = old.autoTheme }
    self:LoadProfile()
end

-- Replaces the current profile with a ready-made layout (preset: one of ns.PRESETS)
function ns:ResetProfile(preset)
    self:TryPreset(preset)
    local name = L["PRESET_" .. (preset or "essentials"):upper()] or preset
    Print(L.PRESET_APPLIED:format(name))
    -- blocks over Blizzard frames: in front or behind them? (Layers.lua)
    C_Timer.After(1.5, function() if ns.AskLayer then ns:AskLayer() end end)
end

---------------------------------------------------------------------------
-- Characters' gold (for the Gold block tooltip)
---------------------------------------------------------------------------
function ns:RecordMoney()
    if not self.sv then return end
    local _, class = UnitClass("player")
    local money = GetMoney() or 0
    -- faction and realm: the Gold block's account total counts the characters that can trade
    -- with this one (same faction, same realm); an older entry has neither until its next login
    self.sv.chars[self.charKey] = { money = money, class = class,
        faction = UnitFactionGroup and UnitFactionGroup("player") or nil, realm = GetRealmName and GetRealmName() or "" }

    -- daily history (net gain / loss per day, 7 days by default) for the gold tooltip
    if self.lastMoney then
        local diff = money - self.lastMoney
        if diff ~= 0 then
            self.sv.goldHistory = self.sv.goldHistory or {}
            local days = self.sv.goldHistory[self.charKey] or {}
            self.sv.goldHistory[self.charKey] = days
            local today = date("%Y-%m-%d")
            days[today] = (days[today] or 0) + diff
            -- days kept: the Gold block's "History" setting (7, 14 or 30; 7 when the block never set it)
            local gold = self.db and self.db.blocks and self.db.blocks.gold
            local keep = tonumber(gold and gold.goldHistoryDays) or 7
            local oldest = date("%Y-%m-%d", time() - keep * 86400)
            for day in pairs(days) do
                if day < oldest then days[day] = nil end
            end
        end
    end
    self.lastMoney = money
end

-- A character's name without this realm's suffix ("Name-Realm" -> "Name")
function ns.ShortCharName(name)
    if ns.FullCharName() then return (name:match("^[^%-]+")) or name end -- WoW Forever: no realms
    local realm = "-" .. (GetRealmName() or "")
    return name:sub(-#realm) == realm and name:sub(1, -#realm - 1) or name
end

-- The other characters whose gold is remembered, sorted by name
function ns:GetOtherCharacters()
    local list = {}
    for name in pairs(self.sv and self.sv.chars or {}) do
        if name ~= self.charKey then table.insert(list, name) end
    end
    table.sort(list)
    return list
end

-- Forgets a character's gold and gold history (Gold block tooltip). The profile it
-- uses is kept: if it logs in again, it gets its layout back and reappears in the list.
function ns:ForgetCharacter(name)
    if not (self.sv and name and name ~= self.charKey and self.sv.chars[name]) then return false end
    self.sv.chars[name] = nil
    if self.sv.goldHistory then self.sv.goldHistory[name] = nil end
    self.Print(L.GOLD_FORGOTTEN:format(ns.ShortCharName(name)))
    if self.frames.gold then self:UpdateBlock("gold") end
    return true
end

ns.Dialogs["TESSERA_FORGET_CHARACTER"] = {
    text = "%s",
    button1 = YES,
    button2 = NO,
    defaultButton = 2, -- erases something: Cancel is selected first (Braincell1980, 27/11)
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnAccept = function(_, name) ns:ForgetCharacter(name) end,
}

function ns:AskForgetCharacter(name)
    ns:ShowDialog("TESSERA_FORGET_CHARACTER", L.GOLD_FORGET_CONFIRM:format(ns.ShortCharName(name)), nil, name)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local eventFrame = CreateFrame("Frame")
-- event name -> list of block keys to update when it fires
local eventMap = {}
-- event name -> { block key = true } for blocks that only care about the player's own unit
local playerOnlyMap = {}

-- Runs once at login (after saved variables are loaded): registers module
-- events and data requests, starts the update timer, then creates the blocks
local function Build()
    ns:UpdateMinimapButton()
    ns:SortModules() -- the blocks sit in several files: put them back in their order
    for _, key in ipairs(ns.order) do
        local mod = ns.modules[key]
        for _, event in ipairs(mod.events or {}) do
            eventMap[event] = eventMap[event] or {}
            table.insert(eventMap[event], key)
            if mod.playerOnly and mod.playerOnly[event] then
                playerOnlyMap[event] = playerOnlyMap[event] or {}
                playerOnlyMap[event][key] = true
            end
        end
        -- Modules whose data must be requested from the server (e.g. guild/friends rosters)
        if mod.request then
            local function Request()
                local cfg = ns.db.blocks[key]
                -- also when the block is only shared with a DataBroker addon
                if cfg and (cfg.enabled or (ns.IsPublished and ns:IsPublished(key))) then pcall(mod.request) end
            end
            C_Timer.After(5, Request)
            C_Timer.NewTicker(mod.requestInterval or 60, Request)
        end
    end

    -- Register each event once. When every block listening to it only wants the player's own
    -- unit, the game is asked for that unit alone (pcall: an event missing from this client errors)
    for event, keys in pairs(eventMap) do
        local only = playerOnlyMap[event]
        local playerAll = only ~= nil
        for _, key in ipairs(keys) do
            if not (only and only[key]) then playerAll = false break end
        end
        if playerAll then
            pcall(eventFrame.RegisterUnitEvent, eventFrame, event, "player")
        else
            pcall(eventFrame.RegisterEvent, eventFrame, event)
        end
    end

    -- A single timer for all periodically updated blocks: it only wakes the
    -- blocks being shown (or those that hide when empty, so they can
    -- reappear), each at its own pace
    local LAUNCHER_INTERVAL = 2
    local TICK = 0.25   -- the fastest module interval (coordinates)
    local MARGIN = 0.05 -- a tick landing a hair early must not skip an update
    local nextRun = {}
    C_Timer.NewTicker(TICK, function()
        local now = GetTime()
        for key, cfg in pairs(ns.db.blocks) do
            local f = ns.frames[key]
            local mod = ns:GetModule(key)
            local interval = ns.IsForwardingKey(key) and LAUNCHER_INTERVAL or (mod and mod.interval)
            if interval and f and cfg.enabled and (f:IsShown() or (mod and mod.isEmpty))
                and now + MARGIN >= (nextRun[key] or 0) then
                nextRun[key] = now + interval
                ns:UpdateBlock(key)
            end
        end
    end)

    ns.built = true
    -- blocks left unlocked by Edit Mode (reload or logout while it was open): lock again
    if ns.db.unlockedByEditMode then
        ns.db.unlockedByEditMode = nil
        ns.db.locked = true
    end
    if ns.HookEditMode then ns:HookEditMode() end
    -- DataBroker: detect display addons (DataBroker mode), listen to data objects
    if ns.InitBroker then ns:InitBroker() end
    ns:RefreshAllBlocks()
    -- hover fade, 10 times per second
    C_Timer.NewTicker(0.1, function() ns:UpdateFades() end)
    -- alerts (flashes) only once the login values have settled
    C_Timer.After(10, function() ns.alertsReady = true end)
    -- positions saved by older versions -> relative to the nearest screen anchor
    C_Timer.After(2, function() ns:MigratePositions() end)
    -- a screenshot helper of an older test version left open: the layout comes back
    if ns.RestoreForeverPreview then ns:RestoreForeverPreview() end
    -- Edit Mode copies left by an older test version (Layers.lua)
    C_Timer.After(4, function() if ns.CheckEditModeCopies then ns:CheckEditModeCopies() end end)
    if ns.UpdatePlacementBanner then ns:UpdatePlacementBanner() end
    C_Timer.After(5, function()
        -- another interface's setup guide or tour goes first: the welcome waits for it
        ns:WhenOtherUIFree(function()
            if ns.ShowWelcomeIfNeeded then ns:ShowWelcomeIfNeeded() end
        end)
    end)
    -- the style of an interface installed since last time is offered (after the popups above)
    C_Timer.After(8, function()
        ns:WhenOtherUIFree(function()
            -- one second after the welcome, which is then on screen and holds the offer back
            C_Timer.After(1, function() if ns.OfferStylesIfNeeded then ns:OfferStylesIfNeeded() end end)
        end)
    end)

    -- An addon loaded later registers a media: re-apply the styles
    local LSM = ns:GetLSM()
    if LSM and LSM.RegisterCallback then
        LSM.RegisterCallback(ns, "LibSharedMedia_Registered", function()
            for _, key in ipairs(ns:GetBlockKeys()) do ns:ApplyStyle(key) end
        end)
    end
end

-- Core events. PLAYER_REGEN_DISABLED / ENABLED = entering / leaving combat.
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("PLAYER_MONEY")
eventFrame:RegisterEvent("PLAYER_UPDATE_RESTING")
pcall(eventFrame.RegisterUnitEvent, eventFrame, "UNIT_ENTERED_VEHICLE", "player")
pcall(eventFrame.RegisterUnitEvent, eventFrame, "UNIT_EXITED_VEHICLE", "player")
eventFrame:RegisterEvent("PLAYER_CONTROL_LOST")   -- start of a flight path
eventFrame:RegisterEvent("PLAYER_CONTROL_GAINED") -- end of a flight path
eventFrame:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_LOGIN" then
        InitDB()
        ns:ShareFonts()
        ns.sessionMoney = GetMoney() or 0
        ns:RecordMoney()
        Build()
        return
    end
    if not ns.built then return end

    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        ns.state.inCombat = (event == "PLAYER_REGEN_DISABLED")
        -- Combat started mid-drag with "lock in combat": drop the block where it is
        if ns.state.inCombat and ns.dragging and ns.db.lockInCombat then
            local mover = ns.dragging
            ns.dragging = nil
            mover:StopMovingOrSizing()
            ns:SnapAndSave(mover)
        end
        ns:RefreshLockState()
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        ns.state.inInstance = IsInInstance() and true or false
        ns:CheckSituationProfile()
        ns:UpdateVehicleState()
        ns:UpdateAllVisibility()
        if event == "PLAYER_ENTERING_WORLD" then
            -- Once, shortly after the first loading screen: re-apply all blocks so
            -- anchors to other addons' frames (created late) resolve correctly
            if not ns.reanchored then
                ns.reanchored = true
                C_Timer.After(1, function() ns:RefreshAllBlocks() end)
                -- groups placed relative to the screen or another frame get a fixed place
                C_Timer.After(3, function() ns:FreezeAnchoredGroups() end)
            end
            ns:UpdateAll()
            -- after every loading screen (boat, portal, instance...), some game data is
            -- not ready yet (durability, item level, bags...): blocks that only update on
            -- their event would keep showing "N/A". A second and a third look settle them.
            C_Timer.After(1, function() ns:UpdateAll() end)
            C_Timer.After(4, function() ns:UpdateAll() end)
        end
    elseif event == "PLAYER_MONEY" then
        ns:RecordMoney()
    elseif event == "PLAYER_UPDATE_RESTING" or event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        ns:UpdateVehicleState()
        ns:UpdateAllVisibility()
    elseif event == "PLAYER_CONTROL_LOST" or event == "PLAYER_CONTROL_GAINED" then
        -- the taxi state is only reliable a moment after these events
        C_Timer.After(0.5, function()
            ns:UpdateVehicleState()
            ns:UpdateAllVisibility()
        end)
    end

    -- a block that only follows the player skips the same event sent for other units
    local only = playerOnlyMap[event]
    for _, key in ipairs(eventMap[event] or {}) do
        if not (only and only[key] and unit ~= "player") then ns:UpdateBlock(key) end
    end
end)

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
SLASH_TESSERA1 = "/tessera"
SLASH_TESSERA2 = "/tes"
local RunCommand
-- ns.inCommand lets Print talk even in quiet mode while a typed command runs;
-- pcall guarantees the flag is reset, then the error is re-raised
SlashCmdList.TESSERA = function(msg)
    ns.inCommand = true
    local ok, err = pcall(RunCommand, msg)
    ns.inCommand = false
    if not ok then error(err, 0) end
end
RunCommand = function(msg)
    if not ns.built then return end
    msg = strtrim(msg or ""):lower()
    -- test builds only: their extra file (not in released versions) handles its own commands
    if ns.DevCommand and ns.DevCommand(msg) then return end
    if msg == "lock" then
        ns:SetLocked(true)
    elseif msg == "unlock" then
        ns:SetLocked(false)
    elseif msg == "reset" then
        ns:ResetEverything()
    elseif msg == "minimap" or msg == "minicarte" then
        ns:SetMinimapButtonShown(ns.sv.hideMinimapButton and true or false)
        if ns.RefreshOptions then ns:RefreshOptions() end
    elseif msg == "bug" then
        -- the same report, to paste in a bug report (see README / GitHub)
        if ns.BugReport then ns:BugReport() end
    elseif msg == "demo" or msg == "démo" then
        -- every block by category, with sample values and a style switcher (Demo.lua)
        if ns:IsDemoActive() then ns:StopDemo() else ns:StartDemo() end
    elseif msg == "preview" or msg == "apercu" or msg == "aperçu" then
        ns:SetPreview(not ns.previewMode)
    elseif msg == "recover" or msg == "recuperer" or msg == "récupérer" then
        -- groups that stick out of the screen come back inside
        ns:RecoverBlocksCommand()
    elseif msg == "broker" then
        -- DataBroker mode on / off (also in the options, DataBroker tab)
        if ns.ToggleBrokerMode then ns:ToggleBrokerMode() end
    elseif msg == "help" then
        Print(L.CMD_HELP)
    else
        ns:ToggleOptions()
    end
end

-- Global called by the addon compartment entry (see UpdateMinimapButton)
function Tessera_OnAddonCompartmentClick()
    if ns.built then ns:ToggleOptions() end
end

---------------------------------------------------------------------------
-- Minimap button: an entry in the addon compartment (also picked up by
-- FlareUI's button bag) plus a round button on the edge of the minimap, which
-- can be dragged around it. With FlareUI, its bag already shows the entry, so
-- the round button is not created (no duplicate). Both can be hidden;
-- /tessera minimap toggles them.
---------------------------------------------------------------------------
local compartmentInfo
local minimapButton


-- Places the button on the minimap's edge at the saved angle (degrees)
local function PlaceMinimapButton()
    local angle = math.rad(ns.sv.minimapAngle or 215)
    local radius = (Minimap:GetWidth() / 2) + 5
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

-- Click on the round button or on the compartment entry: options, or lock / unlock
local function ButtonClick(button)
    if button == "RightButton" then
        ns:SetLocked(not ns.db.locked)
    else
        Tessera_OnAddonCompartmentClick()
    end
end

-- Tooltip of the round button and of the compartment entry (Blizzard's menu, FlareUI's bag)
local function ShowButtonTooltip(owner, draggable)
    GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
    GameTooltip:AddLine("Tessera", 1, 0.82, 0)
    GameTooltip:AddLine(L.MINIMAP_TT_LEFT, 1, 1, 1)
    GameTooltip:AddLine(ns:IsLocked() and L.MINIMAP_TT_RIGHT_UNLOCK or L.MINIMAP_TT_RIGHT_LOCK, 1, 1, 1)
    if draggable then GameTooltip:AddLine(L.MINIMAP_TT_DRAG, 0.7, 0.7, 0.7) end
    -- DataBroker mode hides the "Placement and more" tab: name the tab the player can open
    GameTooltip:AddLine(ns.brokerModeActive and L.MINIMAP_TT_HIDE_BROKER or L.MINIMAP_TT_HIDE, 0.7, 0.7, 0.7)
    GameTooltip:Show()
end

-- Tessera's own button as a launcher block (2.1): a data object the launcher blocks read like any other
ns.TesseraLauncherObject = {
    icon = "Interface\\AddOns\\Tessera\\Media\\Icon.png",
    label = "Tessera",
    OnClick = function(_, button) ButtonClick(button) end,
    OnTooltipShow = function(tip)
        tip:AddLine("Tessera", 1, 0.82, 0)
        tip:AddLine(L.MINIMAP_TT_LEFT, 1, 1, 1)
        tip:AddLine(ns:IsLocked() and L.MINIMAP_TT_RIGHT_UNLOCK or L.MINIMAP_TT_RIGHT_LOCK, 1, 1, 1)
    end,
}

local function CreateMinimapButton()
    local b = CreateFrame("Button", "TesseraMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("AnyUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(24, 24) -- same sizes as LibDBIcon's buttons, so the icon sits in the middle of the ring
    bg:SetPoint("CENTER")
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\AddOns\\Tessera\\Media\\Icon.png")
    icon:SetSize(18, 18)
    icon:SetPoint("CENTER")
    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(50, 50)
    border:SetPoint("TOPLEFT")
    b:SetScript("OnClick", function(_, button) ButtonClick(button) end)
    -- dragging moves the button around the minimap
    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local scale = Minimap:GetEffectiveScale()
            local cx, cy = GetCursorPosition()
            ns.sv.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
            PlaceMinimapButton()
        end)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnEnter", function(self) ShowButtonTooltip(self, true) end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

-- An interface that gathers the minimap buttons in its own place already shows
-- Tessera's (compartment): the round button would be there twice
local IsAddOnLoadedFn = C_AddOns and C_AddOns.IsAddOnLoaded
local function ButtonsGathered()
    return IsAddOnLoadedFn and IsAddOnLoadedFn("FlareUI") and true or false
end

-- Shows or hides the round button as the setting wants
local function UpdateRoundButton(wanted)
    if not Minimap then return end
    wanted = wanted and not ButtonsGathered()
    if wanted and not minimapButton then minimapButton = CreateMinimapButton() end
    if minimapButton then
        if wanted then PlaceMinimapButton() end
        minimapButton:SetShown(wanted)
    end
end

-- Registers or removes Tessera's entry in the addon compartment, as the
-- hideMinimapButton setting requires. Calls into Blizzard's frame are wrapped
-- in pcall since its internals vary between client versions.
function ns:UpdateMinimapButton()
    if not self.sv then return end
    UpdateRoundButton(not self.sv.hideMinimapButton)
    local frame = AddonCompartmentFrame
    if not frame or not frame.RegisterAddon then return end
    local list = frame.registeredAddons or {}
    local index
    for i, entry in ipairs(list) do
        if entry == compartmentInfo then index = i end
    end
    local wanted = not self.sv.hideMinimapButton
    if wanted and not index then
        compartmentInfo = compartmentInfo or {
            text = "Tessera",
            icon = "Interface\\AddOns\\Tessera\\Media\\Icon.png",
            notCheckable = true,
            registerForAnyClick = true,
            -- menu callback: (data, inputData, menu); inputData.buttonName is the mouse button
            func = function(_, input) ButtonClick(type(input) == "table" and input.buttonName or nil) end,
            funcOnEnter = function(owner) ShowButtonTooltip(owner, false) end,
            funcOnLeave = function() GameTooltip:Hide() end,
        }
        pcall(frame.RegisterAddon, frame, compartmentInfo)
    elseif not wanted and index then
        -- There is no unregister API: remove the entry from Blizzard's list directly
        table.remove(list, index)
        if frame.UpdateDisplay then pcall(frame.UpdateDisplay, frame) end
    end
end

function ns:SetMinimapButtonShown(shown)
    self.sv.hideMinimapButton = (not shown) or nil
    self:UpdateMinimapButton()
    Print(shown and L.MINIMAP_SHOWN or L.MINIMAP_HIDDEN)
end
