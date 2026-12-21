local AddonName, NS = ...
_G.BarSnap = NS

NS.defaults = {
    presets = {},
}

NS.charDefaults = {
    presets = {},
    scope = NS.SCOPE_CHARACTER,
}

function NS.DeepCopy(orig)
    if type(orig) ~= "table" then return orig end
    local copy = {}
    for k, v in pairs(orig) do
        copy[k] = NS.DeepCopy(v)
    end
    return copy
end

local function MergeDefaults(saved, defaults)
    for k, v in pairs(defaults) do
        if saved[k] == nil then
            if type(v) == "table" then
                saved[k] = NS.DeepCopy(v)
            else
                saved[k] = v
            end
        elseif type(v) == "table" and type(saved[k]) == "table" then
            MergeDefaults(saved[k], v)
        end
    end
    return saved
end

function NS.HashMacroBody(body)
    if not body or body == "" then return nil end
    body = body:gsub("^%s+", ""):gsub("%s+\n", "\n"):gsub("\n%s+", "\n"):gsub("%s+$", "")
    if body == "" then return nil end
    local h = 5381
    for i = 1, #body do
        h = (h * 33 + body:byte(i)) % 2147483648
    end
    return h
end

function NS.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(NS.CHAT_PREFIX .. tostring(msg))
end

function NS.Warn(msg)
    DEFAULT_CHAT_FRAME:AddMessage(NS.CHAT_PREFIX .. "|cffff5555" .. tostring(msg) .. "|r")
end

function NS.SetupTooltip(frame, title, bodyText, r, g, b)
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title)
        if bodyText then
            GameTooltip:AddLine(bodyText, r or 1, g or 1, b or 1, true)
        end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", GameTooltip_Hide)
end

local function ReadVersion()
    return C_AddOns.GetAddOnMetadata(AddonName, "Version")
end

local function ValidatePresets(presets)
    if type(presets) ~= "table" then
        NS.Warn("Preset store was corrupt (not a table) — resetting")
        return {}
    end
    local indexes = {}
    for key in pairs(presets) do
        if type(key) == "number" and key >= 1 and key < math.huge and key == math.floor(key) then
            indexes[#indexes + 1] = key
        end
    end
    table.sort(indexes)
    local valid = {}
    for _, i in ipairs(indexes) do
        local preset = presets[i]
        if type(preset) == "table" and type(preset.name) == "string" and preset.name ~= ""
            and type(preset.actions) == "table" then
            if type(preset.filters) ~= "table" then
                preset.filters = NS.DeepCopy(NS.DEFAULT_FILTERS)
            else
                for key, default in pairs(NS.DEFAULT_FILTERS) do
                    if preset.filters[key] == nil then
                        preset.filters[key] = default
                    end
                end
            end
            if type(preset.barFilters) ~= "table" then
                preset.barFilters = {}
            end
            for bar = 1, 6 do
                if preset.barFilters[bar] == nil then
                    preset.barFilters[bar] = true
                end
            end
            for bar = 7, NS.BAR_COUNT do
                if preset.barFilters[bar] == nil then
                    preset.barFilters[bar] = false
                end
            end
            local unreadable = 0
            for _, action in pairs(preset.actions) do
                if type(action) ~= "table" then unreadable = unreadable + 1 end
            end
            if unreadable > 0 then
                NS.Warn("Preset '" .. preset.name .. "' has " .. unreadable .. " unreadable slot(s); applying it leaves them alone")
            end
            if preset.preserveLayout == nil then
                preset.preserveLayout = false
            end
            valid[#valid + 1] = preset
        else
            NS.Warn("Skipped corrupt preset at index " .. i)
        end
    end
    return valid
end

local function LoadSaved(saved, defaults)
    if type(saved) == "table" then
        return MergeDefaults(saved, defaults)
    end
    if saved ~= nil then
        NS.Warn("Saved data was corrupt (not a table) — resetting")
    end
    return NS.DeepCopy(defaults)
end

local function InitializeDatabase()
    BarSnapDB = LoadSaved(BarSnapDB, NS.defaults)
    NS.db = BarSnapDB
    NS.db.presets = ValidatePresets(NS.db.presets)

    BarSnapCharDB = LoadSaved(BarSnapCharDB, NS.charDefaults)
    NS.charDb = BarSnapCharDB
    NS.charDb.presets = ValidatePresets(NS.charDb.presets)

    if NS.charDb.scope ~= NS.SCOPE_GLOBAL and NS.charDb.scope ~= NS.SCOPE_CHARACTER then
        NS.charDb.scope = NS.SCOPE_GLOBAL
    end
end

function NS.GetActiveScope()
    if NS.charDb then
        return NS.charDb.scope or NS.SCOPE_GLOBAL
    end
    return NS.SCOPE_GLOBAL
end

function NS.SetActiveScope(scope)
    if not NS.charDb then return end
    NS.charDb.scope = scope
    NS.CloseEditor()
    StaticPopup_Hide(NS.POPUP_CONFIRM_FORM_BARS)
    NS.RefreshMainFrame()
end

function NS.GetActivePresets()
    if NS.GetActiveScope() == NS.SCOPE_CHARACTER then
        return NS.charDb.presets
    end
    return NS.db.presets
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        NS.version = ReadVersion()
        InitializeDatabase()
        NS.InitializeSettings()
        NS.Print("Loaded — /bs to open")
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)

function NS.ToggleMainFrame()
    if not NS.db then return end
    if not NS.mainFrame then
        NS.CreateMainFrame()
    end
    NS.mainFrame:SetShown(not NS.mainFrame:IsShown())
end

SLASH_BARSNAP1 = "/bs"
SLASH_BARSNAP2 = "/barsnap"
SlashCmdList["BARSNAP"] = function(msg)
    msg = msg and msg:trim():lower() or ""
    if msg == "debug" then
        NS.DebugScan()
        return
    end
    NS.ToggleMainFrame()
end
