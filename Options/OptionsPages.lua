local _, ns = ...
local L = ns.L

-- Pages part of the options window: the Look, General, Accessibility, Launchers, Broker and Profiles tabs, with their popups.
-- Shared with the other Options*.lua files through ns.OptionsTools (see Options.lua).
local Tools = ns.OptionsTools
local S = Tools.S
local AttachTip, BOX_INNER_W, BuildModuleOptions, COL_W = Tools.AttachTip, Tools.BOX_INNER_W, Tools.BuildModuleOptions, Tools.COL_W
local COL_X, CreateActionDropdown, CreateButton, CreateCheck = Tools.COL_X, Tools.CreateActionDropdown, Tools.CreateButton, Tools.CreateCheck
local CreateDropdown, CreateEditBox, CreateNote, CreateSlider = Tools.CreateDropdown, Tools.CreateEditBox, Tools.CreateNote, Tools.CreateSlider
local CreateTabs, Field, LAUNCHERS, LauncherKeys = Tools.CreateTabs, Tools.Field, Tools.LAUNCHERS, Tools.LauncherKeys
local NewFlow, Register, ScrollArea, SelectedModuleKey = Tools.NewFlow, Tools.Register, Tools.ScrollArea, Tools.SelectedModuleKey
local SortKey = Tools.SortKey


---------------------------------------------------------------------------
-- "General", "Placement", "Tooltips" and "Layouts" tabs
---------------------------------------------------------------------------
local function NewPage(page)
    page = ScrollArea(page, 16)
    return page, NewFlow(page), ns.PROFILE_DEFAULTS
end

-- Builds the "General" tab: global settings shared by all blocks
-- (defaults: what Reset puts back, the values of a new profile, Core.lua PROFILE_DEFAULTS)
local function BuildGeneralPage(page)
    local F
    page, F = NewPage(page)

    -- account-wide (saved for the whole account, not per profile); applied after a reload of the interface
    local language = F.Box(L.SECTION_LANGUAGE, { reset = true })
    local languages = { { key = "auto", name = L.LANGUAGE_AUTO } }
    for _, entry in ipairs(ns.LANGUAGES) do languages[#languages + 1] = entry end
    language.Add(CreateDropdown(page, L.LANGUAGE, languages,
        function() return ns.GetLanguageChoice() or "auto" end,
        function(v) ns:SetLanguageChoice(v ~= "auto" and v or nil) end, nil, nil, L.TIP_LANGUAGE),
        { default = "auto" })

    -- 2.1: the look of Tessera's windows (OptionsSkin.lua); heavy bronze unless the player keeps stone and metal
    local windows = F.Box(L.SECTION_WINDOWS, { reset = true })
    windows.Add(CreateDropdown(page, L.WINDOW_LOOK, {
            { key = "bronze", name = L.WINDOW_LOOK_BRONZE },
            { key = "stone", name = L.WINDOW_LOOK_STONE },
        },
        function() return ns.sv.windowLook or "bronze" end,
        function(v)
            ns.sv.windowLook = v ~= "bronze" and v or nil
            ns:RepaintAccents()
        end, nil, nil, L.TIP_WINDOW_LOOK), { default = "bronze" })

    local minimap = F.Box(L.SECTION_MINIMAP, { reset = true })
    minimap.Add(CreateCheck(page, L.SHOW_MINIMAP_BUTTON,
        function() return not ns.sv.hideMinimapButton end,
        function(v) ns:SetMinimapButtonShown(v) end, nil, L.TIP_MINIMAP_BUTTON), { default = true })


    local chat = F.Box(L.SECTION_CHAT, { reset = true })
    chat.Add(CreateCheck(page, L.QUIET,
        function() return ns.sv.quiet end,
        function(v) ns.sv.quiet = v or nil end, nil, L.TIP_QUIET), { default = false })


    local streamer = F.Box(L.SECTION_STREAMER)
    streamer.Add(CreateCheck(page, L.STREAMER_MODE,
        function() return ns:IsStreamer() end,
        function(v) ns:SetStreamerMode(v) end, nil, L.TIP_STREAMER_MODE))
    streamer.Add(CreateNote(page, L.STREAMER_NOTE))

end

-- "Placement" page (2.1): moving the blocks, combat, the screen edges, in front of or behind Blizzard's frames
local function BuildPlacePage(page)
    local F, D
    page, F, D = NewPage(page)
    F.fold = true -- (2.1) its boxes fold

    local move = F.Box(L.SECTION_MOVE, { reset = true })
    move.Add(CreateCheck(page, L.LOCKED,
        function() return ns.db.locked end,
        function(v) ns:SetLocked(v) end, nil, L.TIP_LOCKED), { half = true, default = D.locked })
    move.Add(CreateCheck(page, L.SNAP,
        function() return ns.db.snap end,
        function(v) ns.db.snap = v ns:RefreshPlaceChecks() end, nil, L.TIP_SNAP), { half = true, default = D.snap })
    move.Add(CreateCheck(page, L.MERGE_DROP,
        function() return ns.db.dropMerge ~= false end,
        function(v) ns.db.dropMerge = v ns:RefreshPlaceChecks() end, nil, L.TIP_MERGE_DROP), { half = true, default = D.dropMerge })
    move.Add(CreateCheck(page, L.SNAP_BLIZZARD,
        function() return ns.db.snapBlizzard end,
        function(v) ns.db.snapBlizzard = v end, nil, L.TIP_SNAP_BLIZZARD), { half = true, default = D.snapBlizzard })
    move.Add(CreateCheck(page, L.EDIT_MODE_SYNC,
        function() return ns.db.editModeSync ~= false end,
        function(v) ns.db.editModeSync = v end, nil, L.TIP_EDIT_MODE_SYNC), { half = true, default = D.editModeSync })
    move.Add(CreateDropdown(page, L.GRID, {
        { key = 0, name = L.GRID_OFF },
        { key = 8, name = "8 px" },
        { key = 16, name = "16 px" },
        { key = 32, name = "32 px" },
    }, function() return ns.db.grid or 0 end,
       function(v) ns.db.grid = v; ns:UpdateGrid() end, nil, nil, L.TIP_GRID), { half = true, default = D.grid })
    move.Add(CreateCheck(page, L.GRID_SNAP,
        function() return ns.db.gridSnap ~= false end,
        function(v) ns.db.gridSnap = v ns:RefreshPlaceChecks() end, nil, L.TIP_GRID_SNAP), { half = true, default = D.gridSnap })
    move.Add(CreateButton(page, L.RECOVER_BUTTON, function() ns:RecoverBlocksCommand() end,
        nil, nil, L.TIP_RECOVER), { half = true })


    local combat = F.Box(L.SECTION_COMBAT, { reset = true })
    combat.Add(CreateCheck(page, L.LOCK_IN_COMBAT,
        function() return ns.db.lockInCombat end,
        function(v) ns.db.lockInCombat = v; ns:RefreshLockState() end, nil, L.LOCK_IN_COMBAT_TIP),
        { default = D.lockInCombat })
    combat.Add(CreateNote(page, L.COMBAT_HINT))


    -- screen edges
    local edges = F.Box(L.SECTION_EDGES, { reset = true })
    edges.Add(CreateDropdown(page, L.EDGE_SNAP, {
            { key = "ask", name = L.EDGE_SNAP_ASK },
            { key = "always", name = L.EDGE_SNAP_ALWAYS },
            { key = "never", name = L.EDGE_SNAP_NEVER },
        },
        function() return ns.db.edgeSnap or "ask" end,
        function(v) ns.db.edgeSnap = v end, nil, nil, L.TIP_EDGE_SNAP), { default = ns.PROFILE_DEFAULTS.edgeSnap })

    -- Blizzard's frames: all blocks in front of them or behind them (Layers.lua)
    local layer = F.Box(L.SECTION_LAYER)
    layer.Add(CreateButton(page, L.LAYER_ALL_FRONT, function() ns:SetLayer("front") end,
        nil, nil, L.TIP_LAYER_ALL_FRONT), { half = true })
    layer.Add(CreateButton(page, L.LAYER_ALL_BEHIND, function() ns:SetLayer("behind") end,
        nil, nil, L.TIP_LAYER_ALL_BEHIND), { half = true })
end

-- "Tooltips" page (2.1): what the tooltips of the blocks show and when
local function BuildTipsPage(page)
    local F, D
    page, F, D = NewPage(page)

    local tooltips = F.Box(L.SECTION_TOOLTIPS, { reset = true })
    tooltips.Add(CreateCheck(page, L.TOOLTIP_HINTS,
        function() return ns.db.tooltipHints ~= false end,
        function(v) ns.db.tooltipHints = v end, nil, L.TIP_TOOLTIP_HINTS), { half = true, default = D.tooltipHints })
    tooltips.Add(CreateCheck(page, L.TOOLTIP_SPACING,
        function() return ns.db.tooltipSpacing ~= false end,
        function(v) ns.db.tooltipSpacing = v end, nil, L.TIP_TOOLTIP_SPACING), { half = true, default = D.tooltipSpacing })
    tooltips.Add(CreateCheck(page, L.TOOLTIP_IN_COMBAT,
        function() return ns.db.tooltipInCombat end,
        function(v) ns.db.tooltipInCombat = v end, nil, L.TOOLTIP_IN_COMBAT_TIP),
        { half = true, default = D.tooltipInCombat })
    tooltips.Add(CreateCheck(page, L.TOOLTIP_ALT_ONLY,
        function() return ns.db.tooltipAltOnly end,
        function(v) ns.db.tooltipAltOnly = v or false end, nil, L.TIP_TOOLTIP_ALT_ONLY),
        { half = true, default = D.tooltipAltOnly })
    tooltips.Add(CreateSlider(page, L.TOOLTIP_SCALE, 50, 150, 5,
        function() return math.floor((ns.db.tooltipScale or 1) * 100 + 0.5) end,
        function(v) ns.db.tooltipScale = v / 100 end, nil, L.TIP_TOOLTIP_SCALE), { default = D.tooltipScale * 100 })

end

-- Offered when the language changes: the new language applies after a reload
-- (the texts are read again once the language is known, see Locales/Language.lua)
ns.OnLanguage(function()
    ns.Dialogs["TESSERA_LANGUAGE_RELOAD"] = {
        text = L.LANGUAGE_RELOAD,
        button1 = L.RELOAD_SHORT,
        button2 = L.LANGUAGE_LATER,
        OnAccept = function() ReloadUI() end,
        secureReload = true, -- the mouse goes through the game's own /reload
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
    }
end)

---------------------------------------------------------------------------
-- "Accessibility" tab (1.3): what Tessera adds to the game's own accessibility settings
-- (account-wide: they concern the player, not a layout). The game's settings are not
-- redone here: a note points to them.
---------------------------------------------------------------------------
local function BuildAccessPage(page)
    page = ScrollArea(page, 16)
    local F = NewFlow(page)

    F.Box(nil).Add(CreateNote(page, L.ACCESS_GAME_NOTE))
    -- colors and motion
    local see = F.Box(L.SECTION_ACCESS_SEE, { reset = true })
    -- threshold colors: automatic (soft with a FlareUI style), bright, soft, colorblind
    see.Add(CreateDropdown(page, L.LEVEL_PALETTE, {
            { key = "auto", name = L.LEVEL_PALETTE_AUTO },
            { key = "bright", name = L.LEVEL_PALETTE_BRIGHT },
            { key = "soft", name = L.LEVEL_PALETTE_SOFT },
            { key = "colorblind", name = L.COLORBLIND },
        },
        function() return ns:GetLevelPalette() end,
        function(v)
            ns.sv.levelPalette = v ~= "auto" and v or nil
            ns:ApplyLevelPalette()
            ns:RefreshAllBlocks() -- the class colors of frames and lines too
            ns:UpdateAll()
        end, nil, nil, L.TIP_LEVEL_PALETTE), { default = "auto" })
    see.Add(CreateCheck(page, L.HIGH_CONTRAST,
        function() return ns.sv.highContrast end,
        function(v)
            ns.sv.highContrast = v or nil
            ns:RefreshAllBlocks()
            ns:RepaintAccents() -- the boxes of this window are darker too
        end, nil, L.TIP_HIGH_CONTRAST), { half = true, default = false })
    -- no fade, no flash, no pulse: blocks and windows change at once
    see.Add(CreateCheck(page, L.REDUCE_MOTION,
        function() return ns.sv.reduceMotion end,
        function(v)
            ns.sv.reduceMotion = v or nil
            if ns.UpdateFades then ns:UpdateFades() end
        end, nil, L.TIP_REDUCE_MOTION), { half = true, default = false })
    -- 2.0: the soft shadow under Tessera's windows (OptionsSkin.lua); saved only when taken off
    see.Add(CreateCheck(page, L.WINDOW_SHADOW,
        function() return not ns.sv.noWindowShadow end,
        function(v)
            ns.sv.noWindowShadow = (not v) or nil
            ns:RepaintAccents() -- every stone and metal window
        end, nil, L.TIP_WINDOW_SHADOW), { half = true, default = true })
    -- text sizes
    local text = F.Box(L.SECTION_ACCESS_TEXT, { reset = true })
    text.Add(CreateSlider(page, L.MIN_FONT_SIZE, 0, 24, 1,
        function() return ns.sv.minFontSize or 0 end,
        function(v)
            ns.sv.minFontSize = v > 0 and v or nil
            ns:RefreshAllBlocks()
        end, nil, L.TIP_MIN_FONT_SIZE), { default = 0 })
    -- the font of all blocks: the same setting as "Font" under "All blocks" in the Blocks tab
    text.Add(CreateDropdown(page, L.FONT, function()
            local list = {}
            if not ns:AllBlocksFont() then table.insert(list, { key = "mixed", name = L.FONT_MIXED }) end
            for _, item in ipairs(ns:GetMediaList("font")) do table.insert(list, item) end
            list.mayGrow = true
            return list
        end,
        function() return ns:AllBlocksFont() or "mixed" end,
        function(v)
            if v ~= "mixed" then ns:SetAllBlocksFont(v) end
        end, nil, nil, L.TIP_FONT_ACCESS))
end

---------------------------------------------------------------------------
-- "Launchers" tab
---------------------------------------------------------------------------
-- Builds the "Launchers" tab; showBlockPage switches to the Blocks tab after a choice
local function BuildLaunchersPage(page, showBlockPage)
    page = ScrollArea(page, 16)
    local box = NewFlow(page).Box(L.LAUNCHERS)
    box.Add(CreateNote(page, L.LAUNCHERS_HINT))

    box.Add(CreateActionDropdown(page, L.ADD_LAUNCHER, function()
        local entries = {}
        for _, source in ipairs(ns:GetLauncherSources()) do
            if not ns.db.blocks[source.key] then
                table.insert(entries, {
                    name = source.label,
                    func = function()
                        S.selected = ns:AddLauncher(source)
                        ns:PlaceNearOptions(S.selected)
                        if ns.db.locked then ns:SetLocked(false) end
                        showBlockPage()
                    end,
                })
            end
        end
        return entries
    end, L.NO_LAUNCHER_SOURCE, L.TIP_ADD_LAUNCHER))

    box.Add(CreateActionDropdown(page, L.EDIT_LAUNCHER, function()
        local entries = {}
        if #LauncherKeys() > 0 then
            table.insert(entries, { name = L.ALL_LAUNCHERS, func = function()
                S.selected = LAUNCHERS
                showBlockPage()
            end })
        end
        for _, key in ipairs(LauncherKeys()) do
            table.insert(entries, { name = ns:GetBlockName(key), func = function()
                S.selected = key
                showBlockPage()
            end })
        end
        return entries
    end, L.NO_LAUNCHER, L.TIP_EDIT_LAUNCHER))
end

---------------------------------------------------------------------------
-- "DataBroker" tab: sharing Tessera's blocks, DataBroker mode
---------------------------------------------------------------------------
-- Data blocks (game modules) sorted by name
local function DataModuleKeys()
    local keys = {}
    for _, key in ipairs(ns.order) do table.insert(keys, key) end
    table.sort(keys, function(a, b) return SortKey(ns:GetBlockName(a)) < SortKey(ns:GetBlockName(b)) end)
    return keys
end

-- Other addons' DataBroker objects as Tessera blocks (Broker.lua): search, add, edit.
-- First part of the DataBroker tab.
local function BuildBrokerPlugins(page, showBlockPage)
    page = ScrollArea(page, 16)
    local box = NewFlow(page).Box(L.BROKERS)
    box.Add(CreateNote(page, L.BROKERS_HINT))
    local noLib = box.Add(CreateNote(page, L.BROKER_NOTE_NONE))
    noLib.isShown = function() return not ns.GetLDB() end
    local hasLib = function() return ns.GetLDB() ~= nil end

    -- search: filters the "Add" menu by name or addon while typing
    local filter = ""
    local search = box.Add(CreateEditBox(page, L.BROKER_SEARCH, function() return filter end,
        function(v) filter = strtrim(v or "") end, hasLib, L.TIP_BROKER_SEARCH))
    local add
    search.box:HookScript("OnTextChanged", function(self, userInput)
        if not userInput then return end
        filter = strtrim(self:GetText() or "")
        if add then add:Refresh() end
    end)
    -- small button that empties the search
    local clear = ns.Skin.Button(CreateFrame("Button", nil, search, "UIPanelButtonTemplate"))
    clear:SetSize(22, 20)
    clear:SetPoint("LEFT", search.box, "RIGHT", 4, 0)
    clear:SetText("x")
    clear:SetScript("OnClick", function()
        filter = ""
        search.box:SetText("")
        search.box:ClearFocus()
        if add then add:Refresh() end
    end)
    AttachTip(clear, L.BROKER_SEARCH, L.BROKER_SEARCH_CLEAR)
    search.box:SetWidth(COL_W - 48)
    add = box.Add(CreateActionDropdown(page, L.ADD_BROKER, function()
        local entries, needle = {}, filter:lower()
        for _, source in ipairs(ns:GetBrokerSources()) do
            local haystack = (source.label .. " " .. (source.addon or "") .. " " .. source.name):lower()
            if needle == "" or haystack:find(needle, 1, true) then
                local name = source.label
                if source.addon and source.addon ~= source.label then
                    name = name .. "  |cff999999(" .. source.addon .. ")|r"
                end
                table.insert(entries, {
                    name = name,
                    func = function()
                        S.selected = ns:AddBroker(source)
                        ns:PlaceNearOptions(S.selected)
                        if ns.db.locked then ns:SetLocked(false) end
                        showBlockPage()
                    end,
                })
            end
        end
        return entries
    end, L.NO_BROKER_SOURCE, L.TIP_ADD_BROKER))
    add.isShown = hasLib

    local edit = box.Add(CreateActionDropdown(page, L.EDIT_BROKER, function()
        local entries = {}
        for _, key in ipairs(ns:GetBlockKeys()) do
            if ns.IsBrokerKey(key) then
                table.insert(entries, { name = ns:GetBlockName(key), func = function()
                    S.selected = key
                    showBlockPage()
                end })
            end
        end
        return entries
    end, L.NO_BROKER, L.TIP_EDIT_BROKER))
    edit.isShown = hasLib
end

local function BuildBrokerPage(tabPage, showBlockPage)
    -- two parts: other addons' plugins as blocks, and sharing Tessera's blocks
    -- (with DataBroker mode). In DataBroker mode Tessera shows no block, so only
    -- the second part is offered.
    local SUB_TOP = -40
    local subs, current = {}, 1
    -- (2.1) one page for what other addons and the game's buttons bring: launchers, DataBroker blocks, DataBroker sharing
    local subNames = { L.EXT_SUB_LAUNCHERS, L.EXT_SUB_PLUGINS, L.EXT_SUB_SHARE }
    local bar
    local function ShowSub(i)
        if ns.brokerModeActive then i = 3 end -- only the sharing part in DataBroker mode
        current = i
        for n, sub in ipairs(subs) do sub:SetShown(n == i) end
        bar.Select(i)
    end
    -- tabs at the top, as in the Blocks tab
    bar = CreateTabs(tabPage, subNames, nil, function(i)
        ShowSub(i)
        ns:RefreshOptions()
    end)
    bar:SetPoint("TOPLEFT", tabPage, "TOPLEFT", COL_X[1], -6)
    bar.Refresh = function() end
    Register(bar, function() return not ns.brokerModeActive end)
    for i in ipairs(subNames) do
        local sub = CreateFrame("Frame", nil, tabPage)
        sub:SetPoint("TOPLEFT", tabPage, "TOPLEFT", 0, SUB_TOP)
        sub:SetPoint("BOTTOMRIGHT", tabPage, "BOTTOMRIGHT", 0, 0)
        sub.layoutBase = SUB_TOP
        sub.pageIndex, sub.subIndex = tabPage.pageIndex, i
        subs[i] = sub
    end
    -- keeps the right part shown when DataBroker mode changes
    local keeper = CreateFrame("Frame", nil, tabPage)
    keeper.Refresh = function() ShowSub(current) end
    Register(keeper)

    ns.ShowBrokerSub = ShowSub -- (search: opens the part a setting is in)
    BuildLaunchersPage(subs[1], showBlockPage)
    BuildBrokerPlugins(subs[2], showBlockPage)
    local page = ScrollArea(subs[3], 16)
    page.tabName = subNames[3]
    subs[1].content.tabName = subNames[1]
    subs[2].content.tabName = subNames[2]
    local F = NewFlow(page)
    local sharing = function() return ns:IsSharing() and true or false end
    local hasLib = function() return ns.GetLDB() ~= nil end

    -- state, mode, sharing
    local share = F.Box(L.BROKER_TITLE)
    -- one explanation per state (one shows at a time)
    local notes = {
        { L.BROKER_NOTE_NONE, function() return not hasLib() end },
        { L.BROKER_NOTE_MODE:format(ns.brokerDisplay or "DataBroker"), function() return ns.brokerModeActive end },
        { L.BROKER_NOTE_NORMAL, function() return hasLib() and not ns.brokerModeActive end },
    }
    for i, n in ipairs(notes) do
        local w = share.Add(CreateNote(page, n[1]))
        w.isShown = n[2]
        if i == 2 then -- names the display addon detected now
            w.Refresh = function() w.fs:SetText(L.BROKER_NOTE_MODE:format(ns.brokerDisplay or "DataBroker")) end
        end
    end

    -- current state in one sentence (e.g. "off: your choice for Bazooka")
    local status = share.Add(CreateNote(page, "\n"))
    status.isShown = hasLib
    status.Refresh = function() status.fs:SetText("|cffffd100" .. (ns:GetBrokerStatus() or "") .. "|r") end
    -- DaylightUI has panels of its own that take DataBroker objects: how to use them with Tessera
    local daylight = share.Add(CreateNote(page, L.BROKER_NOTE_DAYLIGHT))
    daylight.isShown = function() return hasLib() and ns:GetDaylightAPI() ~= nil end

    -- mode button: leave or enter DataBroker mode (one shows at a time)
    share.Add(CreateButton(page, L.BROKER_MODE_OFF_BUTTON, function() ns:SetBrokerMode(false) end,
        function() return ns.brokerModeActive end, nil, L.TIP_BROKER_MODE_OFF), { half = true })
    share.Add(CreateButton(page, L.BROKER_MODE_ON_BUTTON, function() ns:SetBrokerMode(true) end,
        function() return hasLib() and not ns.brokerModeActive end, nil, L.TIP_BROKER_MODE_ON), { half = true })
    -- forget the choices made for each display addon
    share.Add(CreateButton(page, L.BROKER_RESET_CHOICES, function() ns:ResetBrokerChoices() end,
        function() return hasLib() and ns:HasBrokerChoices() end, nil, L.TIP_BROKER_RESET_CHOICES), { half = true })

    share.Add(CreateCheck(page, L.BROKER_SHARE_ALL,
        function() return ns.sv.brokerShare end,
        function(v)
            ns.sv.brokerShare = v or nil
            ns:UpdatePublishing()
            ns:RefreshOptions()
        end, function() return hasLib() and not ns.brokerModeActive end, L.TIP_BROKER_SHARE_ALL))
    local reload = share.Add(CreateNote(page, L.BROKER_RELOAD_NOTE))
    -- also shown with the Reload button below, which it explains
    reload.isShown = function() return sharing() or ns:BrokerNeedsReload() end
    -- only useful once a published block was unshared
    local reloadBtn = CreateButton(page, L.RELOAD_SHORT, function() ReloadUI() end,
        function() return ns:BrokerNeedsReload() end, nil, L.TIP_BROKER_RELOAD)
    ns:SecureReloadButton(reloadBtn)
    share.Add(reloadBtn)

    -- the shared block being edited (shares the selection with the Blocks tab), then its own
    -- settings (formats, thresholds...) and what its tooltip shows
    local block = F.Box(L.SECTION_THIS_BLOCK, { reset = true, isShown = sharing })
    block.Add(CreateDropdown(page, L.BROKER_BLOCK, function()
        local list = {}
        for _, key in ipairs(DataModuleKeys()) do
            local cfg = ns.db.blocks[key]
            local name = ns:GetBlockName(key)
            if cfg and cfg.brokerShare then name = name .. "  |cff4dff4d(" .. L.BROKER_SHARED_MARK .. ")|r" end
            table.insert(list, { key = key, name = name })
        end
        return list
    end, function() return S.selected end, function(v)
        S.selected = v
        ns:RefreshOptions()
    end, sharing, nil, L.TIP_BROKER_BLOCK))
    local getS, setS = Field("brokerShare")
    block.Add(CreateCheck(page, L.BROKER_SHARE_BLOCK, getS, function(v)
        setS(v)
        ns:UpdatePublishing()
        ns:RefreshOptions()
    end, function() return sharing() and SelectedModuleKey() ~= nil end, L.TIP_BROKER_SHARE_BLOCK), { half = true, field = "brokerShare" })
    local getC, setC = Field("colorize")
    block.Add(CreateCheck(page, L.COLORIZE, getC, function(v)
        setC(v)
        ns:UpdatePublishing()
    end, function() return sharing() and SelectedModuleKey() ~= nil end, L.TIP_COLORIZE), { half = true, field = "colorize" })
    local none = block.Add(CreateNote(page, L.NO_BLOCK_OPTIONS))
    local tips = F.Box(L.SECTION_TOOLTIP, { reset = true, isShown = sharing })
    local hasOptions = BuildModuleOptions(ns.order, function(opt)
        return opt.section == "tooltip" and tips or block
    end, sharing)
    none.isShown = function()
        local key = SelectedModuleKey()
        return sharing() and not (key and hasOptions[key])
    end
end

---------------------------------------------------------------------------
-- "Profiles" tab
---------------------------------------------------------------------------
-- Popup asking for a new profile name
ns.OnLanguage(function()
    ns.Dialogs["TESSERA_NEW_PROFILE"] = {
        text = L.NEW_PROFILE_PROMPT,
        button1 = ACCEPT,
        button2 = CANCEL,
        hasEditBox = true,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        OnAccept = function(self)
            local box = self.editBox or self.EditBox or (self.GetEditBox and self:GetEditBox())
            local name = box and box:GetText() or ""
            if not ns:CreateProfile(name) then ns.Print(L.PROFILE_EXISTS) end
        end,
        EditBoxOnEnterPressed = function(self)
            local parent = self:GetParent()
            ns.Dialogs["TESSERA_NEW_PROFILE"].OnAccept(parent)
            parent:Hide()
        end,
    }
end)

-- Same popup shape for "duplicate" and "name of the imported profile"
local function NamePopup(text, onName)
    local dialog = {
        text = text,
        button1 = ACCEPT,
        button2 = CANCEL,
        hasEditBox = true,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
    }
    dialog.OnAccept = function(self, data)
        local box = self.editBox or self.EditBox or (self.GetEditBox and self:GetEditBox())
        onName(box and box:GetText() or "", data)
    end
    dialog.EditBoxOnEnterPressed = function(self, data)
        local parent = self:GetParent()
        dialog.OnAccept(parent, data or parent.data)
        parent:Hide()
    end
    return dialog
end

ns.OnLanguage(function()
    ns.Dialogs["TESSERA_DUPLICATE_PROFILE"] = NamePopup(L.DUPLICATE_PROFILE_PROMPT, function(name)
        if not ns:DuplicateProfile(name) then ns.Print(L.PROFILE_EXISTS) end
    end)
end)

ns.OnLanguage(function()
    ns.Dialogs["TESSERA_IMPORT_PROFILE"] = NamePopup(L.IMPORT_PROFILE_PROMPT, function(name, text)
        local ok, err = ns:ImportProfile(text, name)
        if ok then
            ns.Print(L.IMPORT_DONE:format(strtrim(name)))
        else
            ns.Print(err)
            ns:OpenImportWindow(text) -- give the text back to try another name
        end
    end)
end)

-- Confirmation before an import: what the text needs and this computer lacks,
-- then what will happen. data = { text, kind }
ns.Dialogs["TESSERA_IMPORT_CONFIRM"] = {
    text = "%s",
    button1 = YES,
    button2 = NO,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnAccept = function(_, data) ns:FinishImport(data.text, data.kind) end,
}

-- Applies a checked import text: a style or a layout at once, a profile after
-- asking for its name
function ns:FinishImport(text, kind)
    if kind == "style" then
        if self:ImportStyle(text) then self.Print(L.STYLE_IMPORTED) end
    elseif kind == "layout" then
        if self:ImportLayout(text) then self.Print(L.LAYOUT_IMPORTED) end
    else
        ns:ShowDialog("TESSERA_IMPORT_PROFILE", nil, nil, text)
    end
    self:RefreshOptions()
end

-- Window where the player pastes an exported text (profile, style or layout:
-- the kind is read from the text); then confirms, or names the new profile
function ns:OpenImportWindow(prefill)
    self:ShowTextWindow(L.IMPORT_TITLE, prefill or "", function(text)
        local kind = ns:GetExportKind(text)
        if not kind or (kind == "profile" and not ns:DecodeProfile(text)) then
            ns.Print(L.IMPORT_INVALID)
            return
        end
        ns:HideTextWindow() -- the popups would be hidden behind this window
        local missing = ns:FindMissing(text)
        local msg = {}
        if #missing > 0 then table.insert(msg, L.IMPORT_MISSING:format(table.concat(missing, "\n"))) end
        if kind == "style" then
            table.insert(msg, L.IMPORT_CONFIRM_STYLE)
        elseif kind == "layout" then
            table.insert(msg, L.IMPORT_CONFIRM_LAYOUT)
        elseif #missing > 0 then
            table.insert(msg, L.IMPORT_CONFIRM_PROFILE)
        end
        if #msg == 0 then
            ns:FinishImport(text, kind)
        else
            ns:ShowDialog("TESSERA_IMPORT_CONFIRM", table.concat(msg, "\n\n"), nil, { text = text, kind = kind })
        end
    end, L.IMPORT_BUTTON)
end

-- Confirmation before applying a ready-made layout (replaces the current profile)
ns.OnLanguage(function()
    ns.Dialogs["TESSERA_APPLY_PRESET"] = {
        text = L.PRESET_CONFIRM,
        button1 = YES,
        button2 = NO,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        OnAccept = function(_, preset) ns:ResetProfile(preset) end,
    }
end)

-- Confirmation popup before resetting everything (all saved data, then reload)
ns.OnLanguage(function()
    ns.Dialogs["TESSERA_RESET_PROFILE"] = {
        text = L.RESET_PROFILE_CONFIRM,
        button1 = YES,
        button2 = NO,
        defaultButton = 2, -- erases something: Cancel is selected first (Braincell1980, 27/11)
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        OnAccept = function() ns:ResetEverything() end,
        -- the mouse empties the data, then goes through the game's own /reload
        secureReload = function() ns:ClearAllData() end,
    }
end)

-- The style gallery for every block, as the style list of the Look tab opens it. chosen: the key
-- marked when it opens (the demo of the new styles in the update window marks the one tried;
-- none: the current choice). The workshop on its right starts from the settings of every block
-- (blocks whose style is locked are left out, as in the Style box); Apply gives the style if it
-- changed, then only the settings changed in the workshop (choice of Braincell1980, 27/11)
-- Gives the marked style (if it changed) and the workshop's settings to every block
local function ApplyLook(key, look)
    if key ~= ns:GetStyleChoice() then
        ns:PickStyleChoice(key)
        local note = ns:GetThemeNote()
        if note then ns.Print(note) end
    end
    for _, item in ipairs(look or {}) do ns:SetAllBlocksField(item.field, item.value, item.look) end
end

-- "Try in game" (28/11): the style on the real blocks, then Keep or Go back (Themes.lua StartStyleTrial)
ns.OnLanguage(function()
    ns.Dialogs["TESSERA_STYLE_TRY"] = {
        text = L.STYLE_TRY_ASK,
        button1 = L.STYLE_TRY_KEEP,
        button2 = L.STYLE_TRY_BACK,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true, -- Escape goes back to the old look
        OnAccept = function()
            ns:EndStyleTrial(true)
            ns:RefreshOptions()
        end,
        -- Go back (or Escape): the old look, and the gallery opens again on the style tried
        OnCancel = function(_, data)
            ns:EndStyleTrial(false)
            ns:RefreshOptions()
            if data and data.key then ns:OpenLookStyleGallery(data.key) end
        end,
    }
end)

function ns:OpenLookStyleGallery(chosen)
    local function Changed(key, changed) return key ~= nil and (changed or key ~= ns:GetStyleChoice()) end
    ns:ShowStyleGallery({
        auto = true,
        chosen = chosen or ns:GetStyleChoice(),
        current = function() return ns:GetStyleChoice() end,
        currentLabel = L.STYLE_GALLERY_CURRENT,
        lookNow = function(field, first) return ns:AllBlocksField(field, ns.LookRowOf(field).look, first) end,
        actions = { {
            text = L.STYLE_GALLERY_APPLY, tip = L.TIP_STYLE_GALLERY_APPLY,
            enabled = Changed,
            run = function(key, _, look, done)
                ApplyLook(key, look)
                ns:RefreshOptions()
                done()
            end,
        }, {
            text = L.STYLE_GALLERY_TRY, tip = L.TIP_STYLE_GALLERY_TRY,
            enabled = Changed,
            run = function(key, _, look, done)
                ns:StartStyleTrial()
                ApplyLook(key, look)
                ns:RefreshOptions()
                done()
                local gallery = ns.StyleGallery()
                if gallery then gallery:Hide() end
                local info = key ~= "auto" and ns:GetThemeInfo(key)
                ns:ShowDialog("TESSERA_STYLE_TRY", info and info.name or L.STYLE_TRY_THIS, nil, { key = key })
            end,
        } },
    })
end

---------------------------------------------------------------------------
-- "Look" tab: style of the blocks, how groups look, ready-made layouts, screen edges
---------------------------------------------------------------------------
local function BuildLookPage(page)
    page = ScrollArea(page, 16)
    local F = NewFlow(page)
    F.fold = true -- (2.1) its boxes fold

    -- style
    local theme = F.Box(L.SECTION_THEME, { reset = true })
    theme.Add(CreateNote(page, L.THEME_HINT))
    local styleList = theme.Add(CreateDropdown(page, L.THEME, function() return ns:GetStyleChoices() end,
       function() return ns:GetStyleChoice() end,
       function(v)
           ns:PickStyleChoice(v)
           -- the style of a UI that is not installed: say what differs from the real one
           local note = ns:GetThemeNote()
           if note then ns.Print(note) end
           ns:RefreshOptions()
       end, nil, nil, L.TIP_THEME .. " " .. L.TIP_STYLE_GALLERY_OPEN))
    -- a click on the list opens the style gallery (OptionsStyleGallery.lua): every style as a real block
    ns.lookStyleList = ns.StyleListOpensGallery(styleList, function() ns:OpenLookStyleGallery() end)
    -- under the style, the rest of the look of every block, in the same order as the Style box
    -- of a block's Appearance tab (OptionsLookBox.lua): font, text size, corners, icons, effects.
    -- Blocks whose style is locked keep theirs.
    Tools.AddLookRows(theme, page, true)
    theme.Add(CreateSlider(page, L.GLOBAL_SCALE, 50, 300, 5,
        function() return math.floor((ns.db.scale or 1) * 100 + 0.5) end,
        function(v) ns:SetGlobalScale(v / 100) end, nil, L.TIP_GLOBAL_SCALE), { default = ns.PROFILE_DEFAULTS.scale * 100 })
    -- the frame and text of every block are set in the Blocks tab ("All blocks"): two
    -- shortcuts here, where players look first (not in DataBroker mode: no blocks)
    local function HasBlocks() return not ns.brokerModeActive end
    theme.Add(CreateButton(page, L.LOOK_ALL_FRAME, function() ns:OpenAllBlocks(3) end,
        HasBlocks, nil, L.TIP_LOOK_ALL_FRAME), { half = true })
    theme.Add(CreateButton(page, L.LOOK_ALL_TEXT, function() ns:OpenAllBlocks(2) end,
        HasBlocks, nil, L.TIP_LOOK_ALL_TEXT), { half = true })

    -- (2.3) the player's own styles, saved under a name (OptionsMine.lua)
    Tools.AddMineBox(F, page, "style")

    -- how groups look
    local groups = F.Box(L.SECTION_GROUP_LOOK, { reset = true })
    groups.Add(CreateDropdown(page, L.GROUP_LOOK, {
            { key = "fused", name = L.GROUP_LOOK_FUSED },
            { key = "tiles", name = L.GROUP_LOOK_TILES },
            { key = "separate", name = L.GROUP_LOOK_SEPARATE },
        },
        function() return ns:GetGroupLook() end,
        function(v) ns:SetGroupLook(v); ns:RefreshOptions() end, nil, nil, L.TIP_GROUP_LOOK))
    groups.Add(CreateSlider(page, L.JOINT_GAP, 2, 12, 1,
        function() return ns.db.jointGap or 3 end,
        function(v) ns.db.jointGap = v; ns:ReanchorAll(); ns:RequestLayout() end,
        nil, L.TIP_JOINT_GAP), { default = 3 }) -- always shown: a single group can use tiles too
    -- the separators of every block, in a box of their own (2.1): on or off and the shape (the rows
    -- of OptionsLookBox.lua, also in the Frame tab of a block); color and class color are per block,
    -- one click away. Locked blocks and spacers keep theirs.
    local seps = F.Box(L.SECTION_SEPARATORS, { reset = true })
    Tools.AddLookRows(seps, page, true, nil, "separators")
    seps.Add(CreateButton(page, L.LOOK_ALL_SEPARATORS, function() ns:OpenAllBlocks(7) end,
        function() return not ns.brokerModeActive end, nil, L.TIP_LOOK_ALL_SEPARATORS))
end

-- "Layouts" page (2.1): the ready-made layouts
local function BuildLayoutsPage(page)
    local F
    page, F = NewPage(page)

    -- ready-made layouts: pick one in the list, then apply it (replaces the current
    -- profile after a confirmation). The note below the list describes the choice.
    local presets = F.Box(L.SECTION_PRESETS)
    presets.Add(CreateNote(page, L.PRESETS_HINT))
    local chosenPreset = ns.PRESETS[1]
    local presetOptions = {}
    for _, preset in ipairs(ns.PRESETS) do
        table.insert(presetOptions, { key = preset, name = L["PRESET_" .. preset:upper()] })
    end
    -- the note keeps the height of the longest description, so nothing moves
    local longest = ""
    for _, preset in ipairs(ns.PRESETS) do
        local tip = L["TIP_PRESET_" .. preset:upper()] or ""
        if #tip > #longest then longest = tip end
    end
    local presetNote = CreateNote(page, longest)
    presetNote.fs:SetWidth(BOX_INNER_W)
    presetNote.minNoteH = presetNote.fs:GetStringHeight()
    presetNote.Refresh = function()
        presetNote.fs:SetText(L["TIP_PRESET_" .. chosenPreset:upper()] or "")
    end
    presets.Add(CreateDropdown(page, L.PRESET_CHOOSE, presetOptions,
        function() return chosenPreset end,
        function(v)
            chosenPreset = v
            presetNote:Refresh()
        end, nil, nil, L.PRESETS_HINT))
    presets.Add(presetNote)
    presetNote:Refresh()
    presets.Add(CreateButton(page, L.PRESET_APPLY, function()
        ns:ShowDialog("TESSERA_APPLY_PRESET", nil, nil, chosenPreset)
    end, nil, nil, L.TIP_PRESET_APPLY))

    -- (2.3) the player's own layouts, saved under a name (OptionsMine.lua)
    Tools.AddMineBox(F, page, "layout")

end

-- Builds the "Profiles" tab
local function BuildProfilesPage(page)
    page = ScrollArea(page, 16)
    local F = NewFlow(page)

    local profiles = F.Box(L.PROFILES)
    profiles.Add(CreateCheck(page, L.USE_GLOBAL,
        function() return ns.sv.useGlobal end,
        function(v) ns:SetUseGlobal(v) end, nil, L.TIP_USE_GLOBAL))
    profiles.Add(CreateDropdown(page, L.PROFILE, function()
        local list = {}
        for _, name in ipairs(ns:GetProfileNames()) do
            table.insert(list, { key = name, name = ns:ProfileDisplayName(name) })
        end
        return list
    end, function() return ns.profileName end,
       function(v) ns:SetProfile(v) end, nil, nil, L.TIP_PROFILE))
    profiles.Add(CreateButton(page, L.NEW_PROFILE, function()
        ns:ShowDialog("TESSERA_NEW_PROFILE")
    end, nil, nil, L.TIP_NEW_PROFILE), { half = true })
    profiles.Add(CreateButton(page, L.DUPLICATE_PROFILE, function()
        ns:ShowDialog("TESSERA_DUPLICATE_PROFILE")
    end, nil, nil, L.TIP_DUPLICATE_PROFILE), { half = true })
    profiles.Add(CreateButton(page, L.DELETE_PROFILE, function()
        if not ns:DeleteProfile(ns.profileName) then ns.Print(L.CANNOT_DELETE_DEFAULT) end
    end, function() return ns.profileName ~= ns.DEFAULT_PROFILE end, nil, L.TIP_DELETE_PROFILE), { half = true })
    -- automatic profile in dungeons and raids
    profiles.Add(CreateDropdown(page, L.INSTANCE_PROFILE, function()
        local list = { { key = "", name = L.NONE } }
        for _, name in ipairs(ns:GetProfileNames()) do
            table.insert(list, { key = name, name = ns:ProfileDisplayName(name) })
        end
        return list
    end, function() return ns.sv.instanceProfile or "" end,
       function(v)
           ns.sv.instanceProfile = v ~= "" and v or nil
           ns:CheckSituationProfile()
       end, nil, nil, L.TIP_INSTANCE_PROFILE))

    -- sharing as a line of text: the whole profile, or only its style or its layout; one Import
    -- button for all (the import window reads the three, see OpenImportWindow)
    local shareBox = F.Box(L.SECTION_SHARE)
    shareBox.Add(CreateButton(page, L.EXPORT_PROFILE, function()
        ns:ShowTextWindow(L.EXPORT_TITLE, ns:ExportProfile())
    end, nil, nil, L.TIP_EXPORT_PROFILE), { half = true })
    shareBox.Add(CreateButton(page, L.EXPORT_STYLE, function()
        ns:ShowTextWindow(L.EXPORT_STYLE_TITLE, ns:ExportStyle())
    end, nil, nil, L.TIP_EXPORT_STYLE), { half = true })
    shareBox.Add(CreateButton(page, L.EXPORT_LAYOUT, function()
        ns:ShowTextWindow(L.EXPORT_LAYOUT_TITLE, ns:ExportLayout())
    end, nil, nil, L.TIP_EXPORT_LAYOUT), { half = true })
    shareBox.Add(CreateButton(page, L.IMPORT_PROFILE, function() ns:OpenImportWindow() end,
        nil, nil, L.TIP_IMPORT_PROFILE), { half = true })

    local resetBox = F.Box(L.SECTION_RESET)
    resetBox.Add(CreateNote(page, L.RESET_HINT))
    resetBox.Add(CreateButton(page, L.RESET_PROFILE, function()
        ns:ShowDialog("TESSERA_RESET_PROFILE")
    end, nil, nil, L.TIP_RESET_PROFILE))
end

-- Shared with the files loaded after this one
Tools.BuildAccessPage = BuildAccessPage
Tools.BuildBrokerPage = BuildBrokerPage
Tools.BuildGeneralPage = BuildGeneralPage
Tools.BuildLaunchersPage = BuildLaunchersPage
Tools.BuildLayoutsPage = BuildLayoutsPage
Tools.BuildPlacePage = BuildPlacePage
Tools.BuildTipsPage = BuildTipsPage
Tools.BuildLookPage = BuildLookPage
Tools.BuildProfilesPage = BuildProfilesPage
Tools.DataModuleKeys = DataModuleKeys

