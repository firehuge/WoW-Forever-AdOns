local ADDON_NAME, ns = ...

LazyFishing = ns
ns.ADDON_NAME = ADDON_NAME

BINDING_HEADER_LAZYFISHING = "LazyFishing"
BINDING_NAME_LAZYFISHING_TOGGLE = "Toggle Fishing Mode"
BINDING_NAME_LAZYFISHING_ACTION = "Fishing Action (cast / lure / reel)"

local eventFrame = CreateFrame("Frame")
ns.eventFrame = eventFrame

local pending = {
    enable = false,
    disable = false,
    refresh = false,
}
ns.pending = pending

local sessionStart = nil
ns.recentFishingChannel = false

function ns.Safe(value)
    if issecretvalue and issecretvalue(value) then
        return nil
    end
    return value
end

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4fc3f7LazyFishing|r: " .. tostring(msg))
end

function ns.CopyDefaults(dst, src)
    for key, value in pairs(src) do
        if dst[key] == nil then
            if type(value) == "table" then
                dst[key] = {}
                ns.CopyDefaults(dst[key], value)
            else
                dst[key] = value
            end
        elseif type(value) == "table" and type(dst[key]) == "table" then
            ns.CopyDefaults(dst[key], value)
        end
    end
end

function ns.GetFishingSpellName()
    if C_Spell and C_Spell.GetSpellName then
        local name = ns.Safe(C_Spell.GetSpellName(ns.FISHING_SPELL_ID))
        if name and name ~= "" then
            return name
        end
    end
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(ns.FISHING_SPELL_ID)
        if info and ns.Safe(info.name) then
            return info.name
        end
    end
    return "Fishing"
end

function ns.GetFishingSkill()
    local _, _, _, fishingIndex = GetProfessions()
    fishingIndex = ns.Safe(fishingIndex)
    if fishingIndex then
        local _, _, skillLevel, maxSkillLevel, _, _, _, skillModifier = GetProfessionInfo(fishingIndex)
        return ns.Safe(skillLevel) or 0, ns.Safe(maxSkillLevel) or 0, ns.Safe(skillModifier) or 0
    end
    return 0, 0, 0
end

function ns.GetFishingRankName()
    local _, maxSkillLevel = ns.GetFishingSkill()
    if maxSkillLevel <= 0 then
        return "Fishing"
    elseif maxSkillLevel <= 75 then
        return "Apprentice"
    elseif maxSkillLevel <= 150 then
        return "Journeyman"
    elseif maxSkillLevel <= 225 then
        return "Expert"
    elseif maxSkillLevel <= 300 then
        return "Artisan"
    end
    return "Master"
end

function ns.FormatKeybind(key)
    key = key or "SPACE"
    if key == "SPACE" then
        return "Space"
    end
    key = string.gsub(key, "BUTTON1", "Mouse1")
    key = string.gsub(key, "BUTTON2", "Mouse2")
    key = string.gsub(key, "BUTTON3", "Mouse3")
    return key
end

function ns.GetCookingSkillLineID()
    local _, _, _, _, cookingIndex = GetProfessions()
    if cookingIndex then
        local _, _, _, _, _, _, skillLine = GetProfessionInfo(cookingIndex)
        if skillLine then
            return skillLine
        end
    end
    return ns.COOKING_SKILL_LINE_FALLBACK
end

function ns.KnowsCampfire()
    if C_SpellBook and C_SpellBook.IsSpellKnown then
        return C_SpellBook.IsSpellKnown(ns.CAMPFIRE_SPELL_ID)
    end
    return false
end

function ns.IsFishingChannel()
    if not UnitChannelInfo then
        return false
    end
    local name, _, _, _, _, _, _, spellID = UnitChannelInfo("player")
    if spellID ~= nil then
        local ok, matched = pcall(function()
            return spellID == ns.FISHING_SPELL_ID
        end)
        if ok and matched then
            return true
        end
    end
    if name ~= nil then
        local fishingName = ns.GetFishingSpellName()
        local ok, matched = pcall(function()
            return name == fishingName
        end)
        if ok and matched then
            return true
        end
    end
    return false
end

function ns.GetSessionDuration()
    if not sessionStart then
        return 0
    end
    return math.max(0, GetTime() - sessionStart)
end

function ns.FormatDuration(seconds)
    seconds = math.floor(seconds or 0)
    local mins = math.floor(seconds / 60)
    local secs = seconds % 60
    return string.format("%d:%02d", mins, secs)
end

function ns.RecordSessionLoot()
    local db = LazyFishingDB
    db.sessionCatchLog = db.sessionCatchLog or {}
    if not GetNumLootItems or not GetLootSlotInfo then
        return
    end
    local count = GetNumLootItems() or 0
    for slot = 1, count do
        local _, name, quantity = GetLootSlotInfo(slot)
        if type(name) == "table" then
            quantity = name.quantity
            name = name.name
        end
        name = ns.Safe(name)
        quantity = ns.Safe(quantity)
        if name and name ~= "" then
            db.sessionCatchLog[name] = (db.sessionCatchLog[name] or 0) + (quantity or 1)
        end
        local link = GetLootSlotLink and GetLootSlotLink(slot)
        local itemID
        if link and C_Item and C_Item.GetItemInfoInstant then
            itemID = C_Item.GetItemInfoInstant(link)
        elseif link then
            itemID = tonumber(string.match(link, "item:(%d+)"))
        end
        if itemID then
            ns.RememberCaughtFish(itemID)
        end
    end
end

local function ApplyEnable()
    local db = LazyFishingDB
    ns.SaveCombatGear()
    ns.SaveCVars()
    ns.ApplyFishingCVars()
    ns.EquipFishingGear()
    db.fishingMode = true
    ns.channeling = false
    if not sessionStart then
        sessionStart = GetTime()
        db.sessionCatches = db.sessionCatches or 0
        db.sessionCatchLog = db.sessionCatchLog or {}
    end
    ns.ApplyFishingBindings()
    ns.RefreshSecureAction()
    ns.ShowBar()
    ns.Print("Fishing Mode ON. Press " .. (db.keybind or "SPACE") .. " to cast, then again to reel.")
end

local function ApplyDisable()
    local db = LazyFishingDB
    ns.ClearFishingBindings()
    ns.RestoreCombatGear()
    ns.RestoreCVars()
    db.fishingMode = false
    ns.channeling = false
    pending.refresh = false
    sessionStart = nil
    ns.HideBar()
    ns.Print("Fishing Mode OFF. Combat weapons and previous settings restored.")
end

function ns.EnableFishingMode()
    if InCombatLockdown() then
        pending.enable = true
        pending.disable = false
        ns.Print("Entering combat lockdown. Fishing Mode will turn on when combat ends.")
        return
    end
    pending.enable = false
    ApplyEnable()
end

function ns.DisableFishingMode()
    if InCombatLockdown() then
        pending.disable = true
        pending.enable = false
        LazyFishingDB.fishingMode = false
        ns.channeling = false
        ns.ClearFishingBindings()
        ns.HideBar()
        ns.Print("Fishing Mode OFF. Weapons, Jump, and settings restore when combat ends.")
        return
    end
    pending.disable = false
    ApplyDisable()
end

function ns.ToggleFishingMode()
    if LazyFishingDB.fishingMode or pending.enable then
        ns.DisableFishingMode()
    else
        ns.EnableFishingMode()
    end
end

function ns.RefreshFishingMode()
    if not LazyFishingDB.fishingMode then
        return
    end
    if InCombatLockdown() then
        pending.refresh = true
        ns.ClearFishingBindings()
        return
    end
    pending.refresh = false
    ns.ApplyFishingCVars()
    ns.EquipFishingGear()
    ns.ApplyFishingBindings()
    ns.RefreshSecureAction()
    ns.ShowBar()
    ns.UpdateBar()
end

function LazyFishing_Toggle()
    ns.ToggleFishingMode()
end

function LazyFishing_Action()
    if not LazyFishingDB or not LazyFishingDB.fishingMode then
        return
    end
    if ns.IsFishingChannel() then
        return
    end
    if LazyFishingCastButton then
        LazyFishingCastButton:Click("LeftButton")
    end
end

local function OnAddonLoaded(name)
    if name ~= ADDON_NAME then
        return
    end
    LazyFishingDB = LazyFishingDB or {}
    ns.CopyDefaults(LazyFishingDB, ns.DEFAULTS)
    if not LazyFishingDB.keybind or LazyFishingDB.keybind == "" then
        LazyFishingDB.keybind = "SPACE"
    end
    ns.CreateSecureButtons()
    ns.CreateBar()
    ns.RegisterSettings()
    ns.InitAuctionCache()
end

local function OnPlayerLogin()
    if LazyFishingDB.fishingMode then
        sessionStart = GetTime()
        ns.RefreshFishingMode()
        ns.Print("Fishing Mode restored. Combat weapons are still saved.")
    elseif LazyFishingDB.savedCVars or LazyFishingDB.savedGear then
        if not InCombatLockdown() then
            ns.RestoreCombatGear()
            ns.RestoreCVars()
        else
            pending.disable = true
        end
    end
end

local function OnCombatStart()
    if LazyFishingDB and (LazyFishingDB.fishingMode or pending.disable or LazyFishingDB.savedGear) then
        ns.ClearFishingBindings()
        ns.channeling = false
    end
end

local function OnCombatEnd()
    if pending.disable then
        pending.disable = false
        ApplyDisable()
        return
    end
    if pending.enable then
        pending.enable = false
        ApplyEnable()
        return
    end
    if LazyFishingDB and LazyFishingDB.fishingMode then
        ns.RefreshFishingMode()
    end
end

local function OnChannelStart(_, unit, _, spellID)
    if unit ~= "player" then
        return
    end
    local isFish = false
    if spellID ~= nil then
        local ok, matched = pcall(function()
            return spellID == ns.FISHING_SPELL_ID
        end)
        isFish = ok and matched
    end
    if not isFish then
        isFish = ns.IsFishingChannel()
    end
    if isFish then
        ns.recentFishingChannel = true
        ns.channeling = true
        if LazyFishingDB.fishingMode then
            ns.ApplyFishingBindings()
        end
        ns.UpdateBar()
    end
end

local function OnChannelStop(_, unit)
    if unit ~= "player" then
        return
    end
    ns.channeling = false
    if LazyFishingDB.fishingMode then
        ns.ApplyFishingBindings()
        ns.RefreshSecureAction()
    end
    ns.UpdateBar()
    C_Timer.After(1.5, function()
        ns.recentFishingChannel = false
    end)
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        OnAddonLoaded(...)
    elseif event == "PLAYER_LOGIN" then
        OnPlayerLogin()
    elseif event == "PLAYER_LOGOUT" then
        if LazyFishingDB and (LazyFishingDB.fishingMode or LazyFishingDB.savedCVars) then
            ns.RestoreCVars(true)
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        OnCombatStart()
    elseif event == "PLAYER_REGEN_ENABLED" then
        OnCombatEnd()
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        OnChannelStart(...)
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        OnChannelStop(...)
    elseif event == "PLAYER_EQUIPMENT_CHANGED" or event == "BAG_UPDATE_DELAYED" or event == "UNIT_INVENTORY_CHANGED" then
        if LazyFishingDB and LazyFishingDB.fishingMode then
            ns.RefreshSecureAction()
            ns.UpdateBar()
        elseif ns.IsSessionPopoverShown and ns.IsSessionPopoverShown() then
            ns.UpdatePopovers()
        end
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        if ns.IsSessionPopoverShown and ns.IsSessionPopoverShown() then
            ns.UpdatePopovers()
        end
    elseif event == "LOOT_OPENED" then
        if LazyFishingDB and LazyFishingDB.fishingMode and ns.recentFishingChannel then
            LazyFishingDB.sessionCatches = (LazyFishingDB.sessionCatches or 0) + 1
            ns.RecordSessionLoot()
            ns.UpdateBar()
        end
    elseif event == "SKILL_LINES_CHANGED" then
        ns.UpdateBar()
    elseif event == "GLOBAL_MOUSE_DOWN" then
        ns.OnGlobalMouseDown(...)
    elseif event == "GLOBAL_MOUSE_UP" then
        ns.OnGlobalMouseUp(...)
    elseif event == "UPDATE_BINDINGS" then
        if LazyFishingDB and LazyFishingDB.fishingMode then
            ns.ApplyFishingBindings()
        end
    end
end)

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_LOGOUT")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
eventFrame:RegisterEvent("LOOT_OPENED")
eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
eventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
eventFrame:RegisterEvent("UPDATE_BINDINGS")
eventFrame:RegisterEvent("GLOBAL_MOUSE_DOWN")
eventFrame:RegisterEvent("GLOBAL_MOUSE_UP")
