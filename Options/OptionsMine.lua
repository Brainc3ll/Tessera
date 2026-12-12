local _, ns = ...
local L = ns.L

-- "My styles" (Look tab) and "My layouts" (Layouts tab), 2.3: the player's own styles and
-- layouts kept under a name, shared by every character (Core/MyLooks.lua). One box each,
-- built by Tools.AddMineBox: a list, then Apply / Undo, Save the current one, Add a received
-- text, and for the entry chosen in the list: Update, Rename, Copy as text, Delete.
local Tools = ns.OptionsTools

local TEXTS = {
    style = { title = "SECTION_MY_STYLES", hint = "MY_STYLES_HINT", saved = "MY_STYLE_SAVED",
        applied = "MY_STYLE_APPLIED", none = "MY_STYLES_NONE", prompt = "MY_STYLE_NAME_PROMPT",
        paste = "MY_STYLE_PASTE_TITLE", copy = "MY_STYLE_COPY_TITLE" },
    layout = { title = "SECTION_MY_LAYOUTS", hint = "MY_LAYOUTS_HINT", saved = "MY_LAYOUT_SAVED",
        applied = "MY_LAYOUT_APPLIED", none = "MY_LAYOUTS_NONE", prompt = "MY_LAYOUT_NAME_PROMPT",
        paste = "MY_LAYOUT_PASTE_TITLE", copy = "MY_LAYOUT_COPY_TITLE" },
}
local function T(kind, what) return L[TEXTS[kind][what]] end

-- The entry chosen in each list (by name); the first one when the chosen one is gone
local chosen = {}
local function Chosen(kind)
    if chosen[kind] and ns:FindMyLook(kind, chosen[kind]) then return chosen[kind] end
    local first = ns:GetMyLooks(kind)[1]
    chosen[kind] = first and first.name or nil
    return chosen[kind]
end

local function EditBoxOf(dialog)
    return dialog.editBox or dialog.EditBox or (dialog.GetEditBox and dialog:GetEditBox())
end

-- A popup asking for a name. data = { kind, name (rename: the old name), text (a received text) }
local function NamePopup(onName)
    local dialog = {
        text = "%s",
        button1 = ACCEPT,
        button2 = CANCEL,
        hasEditBox = true,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        OnShow = function(self, data)
            local box = EditBoxOf(self)
            if box and data and data.name then
                box:SetText(data.name)
                box:HighlightText()
            end
        end,
    }
    dialog.OnAccept = function(self, data)
        local box = EditBoxOf(self)
        onName(box and box:GetText() or "", data or {})
    end
    dialog.EditBoxOnEnterPressed = function(self, data)
        local parent = self:GetParent()
        dialog.OnAccept(parent, data or parent.data)
        parent:Hide()
    end
    return dialog
end

local function Done(ok, err)
    if not ok and err then ns.Print(err) end
    ns:RefreshOptions()
    return ok
end

ns.OnLanguage(function()
    -- save the current style or layout, or keep a received text, under a new name
    ns.Dialogs["TESSERA_MINE_SAVE"] = NamePopup(function(name, data)
        local ok, result = ns:SaveMyLook(data.kind, name, data.text)
        if ok then
            chosen[data.kind] = result
            ns.Print(T(data.kind, "saved"):format(result))
        elseif data.text and result then
            -- the received text is not lost: the name is asked again, once this popup has closed
            -- (with Enter it closes after OnAccept, and would take the new question with it)
            ns.Print(result)
            C_Timer.After(0, function()
                ns:ShowDialog("TESSERA_MINE_SAVE", T(data.kind, "prompt"), nil, { kind = data.kind, text = data.text })
            end)
            return
        end
        Done(ok, not ok and result or nil)
    end)
    ns.Dialogs["TESSERA_MINE_RENAME"] = NamePopup(function(name, data)
        local ok, result = ns:RenameMyLook(data.kind, data.name, name)
        if ok then chosen[data.kind] = result end
        Done(ok, not ok and result or nil)
    end)
    -- replace the saved entry with what is on screen now
    ns.Dialogs["TESSERA_MINE_UPDATE"] = {
        text = L.MINE_UPDATE_CONFIRM,
        button1 = YES,
        button2 = NO,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        defaultButton = 2, -- overwrites the entry: No is selected first
        OnAccept = function(_, data) Done(ns:UpdateMyLook(data.kind, data.name)) end,
    }
    ns.Dialogs["TESSERA_MINE_DELETE"] = {
        text = L.MINE_DELETE_CONFIRM,
        button1 = YES,
        button2 = NO,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        defaultButton = 2,
        OnAccept = function(_, data) Done(ns:DeleteMyLook(data.kind, data.name)) end,
    }
end)

-- Builds the box of a kind ("style" or "layout") in a page's flow F
function Tools.AddMineBox(F, page, kind)
    local CreateButton, CreateDropdown, CreateNote = Tools.CreateButton, Tools.CreateDropdown, Tools.CreateNote
    local box = F.Box(T(kind, "title"))
    box.Add(CreateNote(page, T(kind, "hint")))
    local function Has() return Chosen(kind) ~= nil end
    box.Add(CreateDropdown(page, L.MINE_LIST, function()
        local list = {}
        for _, e in ipairs(ns:GetMyLooks(kind)) do list[#list + 1] = { key = e.name, name = e.name } end
        if #list == 0 then list[1] = { key = "", name = T(kind, "none") } end
        return list
    end, function() return Chosen(kind) or "" end,
       function(v)
           if v ~= "" then chosen[kind] = v end
           ns:RefreshOptions()
       end, nil, nil, L.TIP_MINE_LIST))
    box.Add(CreateButton(page, L.MINE_APPLY, function()
        local name = Chosen(kind)
        if name and ns:ApplyMyLook(kind, name) then
            ns.Print(T(kind, "applied"):format(name))
        elseif name then
            ns.Print(L.MINE_DAMAGED)
        end
        ns:RefreshOptions()
    end, Has, nil, L.TIP_MINE_APPLY), { half = true })
    box.Add(CreateButton(page, L.MINE_UNDO, function()
        ns:UndoMyLook(kind)
        ns:RefreshOptions()
    end, function() return ns:CanUndoMyLook(kind) end, nil, L.TIP_MINE_UNDO), { half = true })
    box.Add(CreateButton(page, L.MINE_SAVE, function()
        ns:ShowDialog("TESSERA_MINE_SAVE", T(kind, "prompt"), nil, { kind = kind })
    end, nil, nil, kind == "style" and L.TIP_MINE_SAVE_STYLE or L.TIP_MINE_SAVE_LAYOUT), { half = true })
    box.Add(CreateButton(page, L.MINE_ADD_TEXT, function()
        ns:ShowTextWindow(T(kind, "paste"), "", function(text)
            text = strtrim(text or "")
            if ns:GetExportKind(text) ~= kind then
                ns.Print(kind == "style" and L.MINE_NOT_A_STYLE or L.MINE_NOT_A_LAYOUT)
                return
            end
            ns:HideTextWindow() -- the popup would be hidden behind this window
            ns:ShowDialog("TESSERA_MINE_SAVE", T(kind, "prompt"), nil, { kind = kind, text = text })
        end, L.MINE_KEEP)
    end, nil, nil, L.TIP_MINE_ADD_TEXT), { half = true })
    box.Add(CreateButton(page, L.MINE_UPDATE, function()
        local name = Chosen(kind)
        if name then ns:ShowDialog("TESSERA_MINE_UPDATE", name, nil, { kind = kind, name = name }) end
    end, Has, nil, L.TIP_MINE_UPDATE), { half = true })
    box.Add(CreateButton(page, L.MINE_RENAME, function()
        local name = Chosen(kind)
        if name then ns:ShowDialog("TESSERA_MINE_RENAME", L.MINE_RENAME_PROMPT, nil, { kind = kind, name = name }) end
    end, Has, nil, L.TIP_MINE_RENAME), { half = true })
    box.Add(CreateButton(page, L.MINE_COPY, function()
        local e = ns:FindMyLook(kind, Chosen(kind))
        if e then ns:ShowTextWindow(T(kind, "copy"), e.text) end
    end, Has, nil, L.TIP_MINE_COPY), { half = true })
    box.Add(CreateButton(page, L.MINE_DELETE, function()
        local name = Chosen(kind)
        if name then ns:ShowDialog("TESSERA_MINE_DELETE", name, nil, { kind = kind, name = name }) end
    end, Has, nil, L.TIP_MINE_DELETE), { half = true })
    return box
end
