local _, ns = ...

local bindingOwner
local castButton
local listeningForKey = false
local lastRightClick = 0
local DOUBLE_CLICK_WINDOW = 0.40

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
        if info and info.enchantID then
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

local function BuildCastMacro()
    local fishingName = ns.GetFishingSpellName()
    if LazyFishingDB.autoLure and ns.IsFishingPole(GetInventoryItemID("player", ns.SLOT_MAINHAND)) and not ns.HasActiveLure() then
        local lure = ns.FindBestLure()
        if lure then
            if lure.bag and lure.slot then
                return string.format("/use %d %d\n/use %d\n/click StaticPopup1Button1", lure.bag, lure.slot, ns.SLOT_MAINHAND)
            end
            return string.format("/use item:%d\n/use %d\n/click StaticPopup1Button1", lure.id, ns.SLOT_MAINHAND)
        end
    end
    return "/cast " .. fishingName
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
    ns.UpdateBar()
end

function ns.ClearFishingBindings()
    if not bindingOwner then
        return
    end
    if InCombatLockdown() then
        return
    end
    ClearOverrideBindings(bindingOwner)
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
    local key = GetKeybind()
    if ns.IsFishingChannel() then
        SetOverrideBinding(bindingOwner, true, key, "INTERACTTARGET")
    else
        ns.RefreshSecureAction()
        SetOverrideBindingClick(bindingOwner, true, key, castButton:GetName(), "LeftButton")
    end

    -- Keep jump available while Spacebar is the fishing key.
    if key == "SPACE" then
        SetOverrideBinding(bindingOwner, true, "SHIFT-SPACE", "JUMP")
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
    if ns.bar and ns.bar.keybindButton then
        ns.bar.keybindButton:SetText("Press a key...")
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

local function OnWorldMouseDown(_, button)
    if button ~= "RightButton" then
        return
    end
    if not LazyFishingDB or not LazyFishingDB.fishingMode or not LazyFishingDB.doubleRightClick then
        return
    end
    if InCombatLockdown() then
        return
    end
    local now = GetTime()
    if now - lastRightClick <= DOUBLE_CLICK_WINDOW then
        lastRightClick = 0
        if ns.IsFishingChannel() then
            if RunBinding then
                RunBinding("INTERACTTARGET")
            end
        elseif castButton then
            castButton:Click("LeftButton")
        end
    else
        lastRightClick = now
    end
end

function ns.CreateSecureButtons()
    bindingOwner = CreateFrame("Frame", "LazyFishingBindingOwner", UIParent)
    ns.bindingOwner = bindingOwner

    castButton = CreateFrame("Button", "LazyFishingCastButton", UIParent, "SecureActionButtonTemplate")
    castButton:SetSize(1, 1)
    castButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
    castButton:RegisterForClicks("AnyUp", "AnyDown")
    castButton:SetAttribute("type", "macro")
    castButton:SetAttribute("macrotext", "/cast Fishing")
    castButton:SetScript("PostClick", function()
        C_Timer.After(0.15, function()
            if LazyFishingDB and LazyFishingDB.fishingMode then
                ns.RefreshSecureAction()
                ns.ApplyFishingBindings()
            end
        end)
    end)
    ns.castButton = castButton

    if WorldFrame then
        WorldFrame:HookScript("OnMouseDown", OnWorldMouseDown)
    end
end

function ns.HandleBarKey(key)
    if listeningForKey then
        FinishKeyCapture(key)
        return true
    end
    return false
end
