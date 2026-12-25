local _, ns = ...

local function GetCVar(name)
    if C_CVar and C_CVar.GetCVar then
        return C_CVar.GetCVar(name)
    end
    return nil
end

local function SetCVar(name, value)
    if value == nil then
        return
    end
    if C_CVar and C_CVar.SetCVar then
        C_CVar.SetCVar(name, tostring(value))
    end
end

function ns.SaveCVars()
    local db = LazyFishingDB
    if db.savedCVars then
        return
    end
    local saved = {}
    for i = 1, #ns.SAVED_CVARS do
        local name = ns.SAVED_CVARS[i]
        saved[name] = GetCVar(name)
    end
    db.savedCVars = saved
end

function ns.ApplyFishingCVars()
    if InCombatLockdown() then
        ns.pending.refresh = true
        return
    end
    if LazyFishingDB.autoLoot then
        SetCVar("autoLootDefault", "1")
    elseif LazyFishingDB.savedCVars then
        SetCVar("autoLootDefault", LazyFishingDB.savedCVars.autoLootDefault)
    end
    SetCVar("SoftTargetInteract", "3")
    SetCVar("SoftTargetIconGameObject", "1")
    local range = GetCVar("SoftTargetInteractRange")
    if not range or tonumber(range) == nil or tonumber(range) < 20 then
        SetCVar("SoftTargetInteractRange", "45")
    end
    if LazyFishingDB.focusSplashSound then
        ns.ApplyFocusSplashSound()
    else
        ns.RestoreSoundCVars()
    end
end

function ns.ApplyFocusSplashSound()
    SetCVar("Sound_SFXVolume", "1")
    SetCVar("Sound_MusicVolume", "0.12")
    SetCVar("Sound_AmbienceVolume", "0.12")
end

function ns.RestoreSoundCVars()
    local saved = LazyFishingDB.savedCVars
    if not saved then
        return
    end
    SetCVar("Sound_SFXVolume", saved.Sound_SFXVolume)
    SetCVar("Sound_MusicVolume", saved.Sound_MusicVolume)
    SetCVar("Sound_AmbienceVolume", saved.Sound_AmbienceVolume)
    SetCVar("Sound_MasterVolume", saved.Sound_MasterVolume)
end

function ns.RestoreCVars(keepSaved)
    local saved = LazyFishingDB.savedCVars
    if not saved then
        return
    end
    if InCombatLockdown() then
        ns.pending.disable = true
        return
    end
    for i = 1, #ns.SAVED_CVARS do
        local name = ns.SAVED_CVARS[i]
        SetCVar(name, saved[name])
    end
    if not keepSaved then
        LazyFishingDB.savedCVars = nil
    end
end

function ns.SetAutoLoot(enabled)
    LazyFishingDB.autoLoot = enabled and true or false
    if not LazyFishingDB.fishingMode then
        return
    end
    if InCombatLockdown() then
        ns.pending.refresh = true
        return
    end
    if LazyFishingDB.autoLoot then
        SetCVar("autoLootDefault", "1")
    elseif LazyFishingDB.savedCVars then
        SetCVar("autoLootDefault", LazyFishingDB.savedCVars.autoLootDefault)
    end
end

function ns.SetFocusSplashSound(enabled)
    LazyFishingDB.focusSplashSound = enabled and true or false
    if not LazyFishingDB.fishingMode then
        return
    end
    if InCombatLockdown() then
        ns.pending.refresh = true
        return
    end
    if LazyFishingDB.focusSplashSound then
        ns.ApplyFocusSplashSound()
    else
        ns.RestoreSoundCVars()
    end
end
