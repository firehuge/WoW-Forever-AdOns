local _, ns = ...

local bindingOwner
local mouseOwner
local castButton
local lureButton
local cookButton
local listeningForKey = false
local lastRightClick = 0
local lastDoubleCast = 0
local DOUBLE_CLICK_WINDOW = 0.40
ns.applyingLureName = nil
ns.applyingLureUntil = 0

local function GetKeybind()
    local key = LazyFishingDB and LazyFishingDB.keybind
    if not key or key == "" then
        return "SPACE"
    end
    return key
end

function ns.GetActiveLureInfo()
    if C_PaperDollInfo and C_PaperDollInfo.GetTemporaryEnchantmentInfo then
        local info = C_PaperDollInfo.GetTemporaryEnchantmentInfo(ns.SLOT_MAINHAND)
        if info and ns.Safe(info.enchantID) then
            info.remainingTimeMs = ns.Safe(info.remainingTimeMs) or 0
            return info
        end
    end
    if C_Item and C_Item.GetWeaponEnchantInfo and Enum and Enum.WeaponSlot then
        local enchants = C_Item.GetWeaponEnchantInfo(Enum.WeaponSlot.MainHand)
        if enchants then
            for i = 1, #enchants do
                local enchant = enchants[i]
                if enchant and enchant.hasEnchant then
                    return {
                        enchantID = enchant.enchantID,
                        remainingTimeMs = enchant.timeLeft,
                        chargesRemaining = enchant.charges,
                    }
                end
            end
        end
    end
    return nil
end

function ns.HasActiveLure()
    return ns.GetActiveLureInfo() ~= nil
end

function ns.FindBestLure()
    local skillLevel = ns.GetFishingSkill()
    local best = nil
    for i = 1, #ns.KNOWN_LURES do
        local lure = ns.KNOWN_LURES[i]
        if skillLevel >= lure.reqSkill then
            local count = 0
            if C_Item and C_Item.GetItemCount then
                count = C_Item.GetItemCount(lure.id) or 0
            end
            if count > 0 then
                if not best or lure.bonus > best.bonus or (lure.bonus == best.bonus and lure.duration > best.duration) then
                    local bag, slot = ns.FindBagItemLocation(lure.id)
                    best = {
                        id = lure.id,
                        name = lure.name,
                        bonus = lure.bonus,
                        reqSkill = lure.reqSkill,
                        duration = lure.duration,
                        bag = bag,
                        slot = slot,
                    }
                end
            end
        end
    end
    return best
end

function ns.GetUsableLures()
    local skillLevel = ns.GetFishingSkill()
    local list = {}
    for i = 1, #ns.KNOWN_LURES do
        local lure = ns.KNOWN_LURES[i]
        local count = 0
        if C_Item and C_Item.GetItemCount then
            count = C_Item.GetItemCount(lure.id) or 0
        end
        if count > 0 then
            local bag, slot = ns.FindBagItemLocation(lure.id)
            list[#list + 1] = {
                id = lure.id,
                name = lure.name,
                bonus = lure.bonus,
                reqSkill = lure.reqSkill,
                duration = lure.duration,
                count = count,
                bag = bag,
                slot = slot,
                usable = skillLevel >= lure.reqSkill,
            }
        end
    end
    return list
end

function ns.GetChosenLure()
    local preferred = LazyFishingDB and LazyFishingDB.preferredLureID
    if preferred then
        local skillLevel = ns.GetFishingSkill()
        local known = ns.LURE_BY_ID[preferred]
        if known and skillLevel >= known.reqSkill then
            local count = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(preferred) or 0
            if count > 0 then
                local bag, slot = ns.FindBagItemLocation(preferred)
                return {
                    id = known.id,
                    name = known.name,
                    bonus = known.bonus,
                    reqSkill = known.reqSkill,
                    duration = known.duration,
                    bag = bag,
                    slot = slot,
                }
            end
        end
    end
    return ns.FindBestLure()
end

local function BuildLureMacro(lure)
    if not lure then
        return nil
    end
    if lure.bag and lure.slot then
        return string.format("/use %d %d\n/use %d\n/click StaticPopup1Button1", lure.bag, lure.slot, ns.SLOT_MAINHAND)
    end
    return string.format("/use item:%d\n/use %d\n/click StaticPopup1Button1", lure.id, ns.SLOT_MAINHAND)
end

local function BuildCastMacro()
    local fishingName = ns.GetFishingSpellName()
    if LazyFishingDB.autoLure and ns.IsFishingPole(GetInventoryItemID("player", ns.SLOT_MAINHAND)) and not ns.HasActiveLure() then
        local lure = ns.GetChosenLure()
        local macro = BuildLureMacro(lure)
        if macro then
            return macro
        end
    end
    return "/cast " .. fishingName
end

function ns.MarkApplyingLure(lure)
    if lure and lure.name then
        ns.applyingLureName = lure.name
        ns.applyingLureUntil = GetTime() + 2.0
    end
end

function ns.IsApplyingLure()
    return ns.applyingLureName and GetTime() < (ns.applyingLureUntil or 0) and not ns.HasActiveLure()
end

function ns.RefreshSecureAction()
    if not castButton then
        return
    end
    if InCombatLockdown() then
        ns.pending.refresh = true
        return
    end
    local macro = BuildCastMacro()
    castButton:SetAttribute("type", "macro")
    castButton:SetAttribute("macrotext", macro)

    if lureButton then
        local lure = ns.GetChosenLure()
        local lureMacro = BuildLureMacro(lure)
        if lureMacro and ns.IsFishingPole(GetInventoryItemID("player", ns.SLOT_MAINHAND)) then
            lureButton:SetAttribute("type", "macro")
            lureButton:SetAttribute("macrotext", lureMacro)
        else
            lureButton:SetAttribute("type", "macro")
            lureButton:SetAttribute("macrotext", "/stopmacro")
        end
    end

    if cookButton then
        if ns.KnowsCampfire() then
            cookButton:SetAttribute("type", "spell")
            cookButton:SetAttribute("spell", ns.CAMPFIRE_SPELL_ID)
        else
            cookButton:SetAttribute("type", "macro")
            cookButton:SetAttribute("macrotext", "/stopmacro")
        end
    end
    ns.UpdateBar()
end

local function BindingKeys()
    local keys, seen = {}, {}
    local function add(key)
        if key and key ~= "" and not seen[key] then
            seen[key] = true
            keys[#keys + 1] = key
        end
    end
    add(GetKeybind())
    if GetBindingKey then
        local first, second = GetBindingKey("LAZYFISHING_ACTION")
        add(first)
        add(second)
    end
    return keys
end

function ns.ClearFishingBindings()
    if InCombatLockdown() then
        ns.pending.refresh = true
    end
    if bindingOwner then
        pcall(ClearOverrideBindings, bindingOwner)
    end
    if mouseOwner then
        pcall(ClearOverrideBindings, mouseOwner)
    end
end

function ns.ApplyFishingBindings()
    if not bindingOwner or not castButton then
        return
    end
    if not LazyFishingDB.fishingMode then
        ns.ClearFishingBindings()
        return
    end
    if InCombatLockdown() then
        ns.pending.refresh = true
        return
    end

    ClearOverrideBindings(bindingOwner)
    local channeling = ns.channeling or ns.IsFishingChannel()
    local keys = BindingKeys()
    if not channeling then
        ns.RefreshSecureAction()
    end
    for i = 1, #keys do
        local key = keys[i]
        if channeling then
            SetOverrideBinding(bindingOwner, true, key, "INTERACTTARGET")
        else
            SetOverrideBindingClick(bindingOwner, true, key, castButton:GetName(), "LeftButton")
        end
        if key == "SPACE" then
            SetOverrideBinding(bindingOwner, true, "SHIFT-SPACE", "JUMP")
        end
    end
end

function ns.SetFishingKeybind(key)
    if not key or key == "" then
        return
    end
    if key == "ESCAPE" then
        ns.Print("Keybind cancelled.")
        return
    end
    LazyFishingDB.keybind = key
    ns.Print("Fishing Key set to " .. key .. ".")
    if LazyFishingDB.fishingMode then
        ns.ApplyFishingBindings()
    end
    ns.UpdateBar()
end

function ns.StartKeybindCapture()
    listeningForKey = true
    ns.Print("Press a key to bind as the Fishing Key (Esc to cancel).")
    if ns.SetKeybindButtonLabel then
        ns.SetKeybindButtonLabel("Press a key...")
    end
    if ns.bar and ns.bar.keybindButton then
        ns.bar.keybindButton:EnableKeyboard(true)
    end
end

function ns.IsListeningForKey()
    return listeningForKey
end

local function FinishKeyCapture(key)
    listeningForKey = false
    if ns.bar and ns.bar.keybindButton then
        ns.bar.keybindButton:EnableKeyboard(false)
    end
    if key and key ~= "ESCAPE" then
        local prefix = ""
        if IsShiftKeyDown() then
            prefix = prefix .. "SHIFT-"
        end
        if IsControlKeyDown() then
            prefix = prefix .. "CTRL-"
        end
        if IsAltKeyDown() then
            prefix = prefix .. "ALT-"
        end
        if key ~= "LSHIFT" and key ~= "RSHIFT" and key ~= "LCTRL" and key ~= "RCTRL" and key ~= "LALT" and key ~= "RALT" then
            ns.SetFishingKeybind(prefix .. key)
        else
            ns.UpdateBar()
            listeningForKey = true
            return
        end
    else
        ns.Print("Keybind cancelled.")
        ns.UpdateBar()
    end
end

function ns.OnGlobalMouseDown(button)
    if button ~= "RightButton" then
        return
    end
    if not LazyFishingDB or not LazyFishingDB.fishingMode or not LazyFishingDB.doubleRightClick then
        return
    end
    if InCombatLockdown() or not mouseOwner or not castButton then
        return
    end
    if IsMouseButtonDown and IsMouseButtonDown("LeftButton") then
        return
    end
    local now = GetTime()
    local gap = now - lastRightClick
    lastRightClick = now
    if gap < 0.04 or gap > DOUBLE_CLICK_WINDOW then
        return
    end
    if now - lastDoubleCast < 0.45 then
        return
    end
    lastRightClick = 0
    lastDoubleCast = now
    if ns.channeling or ns.IsFishingChannel() then
        SetOverrideBinding(mouseOwner, true, "BUTTON2", "INTERACTTARGET")
    else
        ns.RefreshSecureAction()
        SetOverrideBindingClick(mouseOwner, true, "BUTTON2", castButton:GetName(), "RightButton")
    end
end

function ns.OnGlobalMouseUp(button)
    if button ~= "RightButton" or not mouseOwner then
        return
    end
    C_Timer.After(0.10, function()
        if mouseOwner and not InCombatLockdown() then
            ClearOverrideBindings(mouseOwner)
        end
    end)
end

function ns.CreateSecureButtons()
    bindingOwner = CreateFrame("Frame", "LazyFishingBindingOwner", UIParent)
    mouseOwner = CreateFrame("Frame", "LazyFishingMouseOwner", UIParent)
    ns.bindingOwner = bindingOwner
    ns.mouseOwner = mouseOwner

    castButton = CreateFrame("Button", "LazyFishingCastButton", UIParent, "SecureActionButtonTemplate")
    castButton:SetSize(1, 1)
    castButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
    castButton:RegisterForClicks("AnyUp", "AnyDown")
    castButton:SetAttribute("type", "macro")
    castButton:SetAttribute("macrotext", "/cast Fishing")
    castButton:SetScript("PostClick", function()
        if LazyFishingDB and LazyFishingDB.autoLure and not ns.HasActiveLure() then
            ns.MarkApplyingLure(ns.GetChosenLure())
        end
        C_Timer.After(0.15, function()
            if LazyFishingDB and LazyFishingDB.fishingMode then
                ns.RefreshSecureAction()
                ns.ApplyFishingBindings()
            end
        end)
    end)
    ns.castButton = castButton

    lureButton = CreateFrame("Button", "LazyFishingLureButton", UIParent, "SecureActionButtonTemplate")
    lureButton:SetSize(1, 1)
    lureButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, -20)
    lureButton:RegisterForClicks("AnyUp", "AnyDown")
    lureButton:SetAttribute("type", "macro")
    lureButton:SetAttribute("macrotext", "/stopmacro")
    lureButton:SetScript("PostClick", function()
        ns.MarkApplyingLure(ns.GetChosenLure())
        C_Timer.After(0.2, function()
            if LazyFishingDB and LazyFishingDB.fishingMode then
                ns.RefreshSecureAction()
            end
        end)
    end)
    ns.lureButton = lureButton

    cookButton = CreateFrame("Button", "LazyFishingCookButton", UIParent, "SecureActionButtonTemplate")
    cookButton:SetSize(1, 1)
    cookButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, -40)
    cookButton:RegisterForClicks("AnyUp", "AnyDown")
    cookButton:SetAttribute("type", "spell")
    cookButton:SetAttribute("spell", ns.CAMPFIRE_SPELL_ID)
    ns.cookButton = cookButton
end

function ns.HandleBarKey(key)
    if listeningForKey then
        FinishKeyCapture(key)
        return true
    end
    return false
end

function ns.ApplyBestLureNow()
    if InCombatLockdown() then
        ns.Print("Cannot apply a lure during combat.")
        return
    end
    if not ns.IsFishingPole(GetInventoryItemID("player", ns.SLOT_MAINHAND)) then
        ns.Print("Equip a fishing pole before applying a lure.")
        return
    end
    local lure = ns.GetChosenLure()
    if not lure then
        ns.Print("No usable lure found in your bags.")
        return
    end
    ns.RefreshSecureAction()
    if lureButton then
        lureButton:Click("LeftButton")
    end
end

function ns.OpenCookingOrCampfire()
    if InCombatLockdown() then
        ns.Print("Cannot cook or drop a campfire during combat.")
        return
    end
    if ns.KnowsCampfire() and cookButton then
        cookButton:Click("LeftButton")
        return
    end
    ns.OpenCookingWindow()
end

function ns.OpenCookingWindow()
    local skillLine = ns.GetCookingSkillLineID()
    if C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill then
        local opened = C_TradeSkillUI.OpenTradeSkill(skillLine)
        if opened then
            return
        end
        if skillLine ~= 2550 then
            C_TradeSkillUI.OpenTradeSkill(2550)
            return
        end
    end
    ns.Print("Cooking is not available yet. Learn Cooking to open the window.")
end
