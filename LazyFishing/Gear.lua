local _, ns = ...

local BAG_FIRST = 0
local BAG_LAST = 5

local function ItemInstant(item)
    if not item then
        return nil
    end
    if C_Item and C_Item.GetItemInfoInstant then
        return C_Item.GetItemInfoInstant(item)
    end
    return nil
end

function ns.IsFishingPole(item)
    if not item then
        return false
    end
    local itemID, _, _, _, _, classID, subclassID = ItemInstant(item)
    if itemID and ns.POLE_BY_ID[itemID] then
        return true
    end
    return classID == ns.FISHING_POLE_CLASS_ID and subclassID == ns.FISHING_POLE_SUBCLASS_ID
end

local function GetEquipped(slot)
    local itemID = GetInventoryItemID("player", slot)
    local link = GetInventoryItemLink("player", slot)
    if not itemID and not link then
        return nil
    end
    return {
        id = itemID,
        link = link,
    }
end

local function ParseTooltipBonusAndSkill(bag, slot)
    local bonus, reqSkill = 0, 0
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem) then
        return bonus, reqSkill
    end
    local data = C_TooltipInfo.GetBagItem(bag, slot)
    if not data or not data.lines then
        return bonus, reqSkill
    end
    for i = 1, #data.lines do
        local text = data.lines[i] and data.lines[i].leftText
        if text then
            local foundBonus = string.match(text, "Fishing %+(%d+)") or string.match(text, "%+(%d+) Fishing")
            if foundBonus then
                bonus = tonumber(foundBonus) or bonus
            end
            local foundReq = string.match(text, "Requires Fishing %((%d+)%)")
            if foundReq then
                reqSkill = tonumber(foundReq) or reqSkill
            end
        end
    end
    return bonus, reqSkill
end

local function ForEachBagItem(callback)
    for bag = BAG_FIRST, BAG_LAST do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                callback(bag, slot, info)
            end
        end
    end
end

function ns.FindBagItem(itemID, itemLink)
    local foundBag, foundSlot, foundLink
    ForEachBagItem(function(bag, slot, info)
        if foundBag then
            return
        end
        if itemLink and info.hyperlink == itemLink then
            foundBag, foundSlot, foundLink = bag, slot, info.hyperlink
        elseif itemID and info.itemID == itemID then
            foundBag, foundSlot, foundLink = bag, slot, info.hyperlink
        end
    end)
    return foundBag, foundSlot, foundLink
end

function ns.FindBagItemLocation(itemID)
    local bag, slot = ns.FindBagItem(itemID)
    return bag, slot
end

local function PlayerCanUsePole(pole, skillLevel)
    local playerLevel = UnitLevel("player") or 1
    if pole.reqLevel and playerLevel < pole.reqLevel then
        return false
    end
    if pole.reqSkill and skillLevel < pole.reqSkill then
        return false
    end
    return true
end

function ns.FindBestFishingPole()
    local skillLevel = ns.GetFishingSkill()
    local best = nil

    ForEachBagItem(function(bag, slot, info)
        if not ns.IsFishingPole(info.itemID) then
            return
        end
        local known = ns.POLE_BY_ID[info.itemID]
        local bonus, reqSkill, reqLevel, name
        if known then
            bonus, reqSkill, reqLevel, name = known.bonus, known.reqSkill, known.reqLevel, known.name
        else
            bonus, reqSkill = ParseTooltipBonusAndSkill(bag, slot)
            reqLevel = 0
            name = info.itemName or ("item:" .. tostring(info.itemID))
            local _, _, _, _, minLevel = C_Item.GetItemInfo(info.hyperlink or info.itemID)
            if minLevel then
                reqLevel = minLevel
            end
        end
        local candidate = {
            id = info.itemID,
            link = info.hyperlink,
            bag = bag,
            slot = slot,
            bonus = bonus or 0,
            reqSkill = reqSkill or 0,
            reqLevel = reqLevel or 0,
            name = name,
        }
        if PlayerCanUsePole(candidate, skillLevel) then
            if not best or candidate.bonus > best.bonus or (candidate.bonus == best.bonus and candidate.id < best.id) then
                best = candidate
            end
        end
    end)

    local equippedID = GetInventoryItemID("player", ns.SLOT_MAINHAND)
    if equippedID and ns.IsFishingPole(equippedID) then
        local known = ns.POLE_BY_ID[equippedID]
        local bonus = known and known.bonus or 0
        if not best or bonus > best.bonus then
            best = {
                id = equippedID,
                link = GetInventoryItemLink("player", ns.SLOT_MAINHAND),
                equipped = true,
                bonus = bonus,
                name = known and known.name or "Fishing Pole",
            }
        end
    end

    return best
end

function ns.SaveCombatGear()
    local db = LazyFishingDB
    local main = GetEquipped(ns.SLOT_MAINHAND)
    if main and ns.IsFishingPole(main.id or main.link) then
        -- Never overwrite saved combat weapons with a fishing pole.
        return
    end
    db.savedGear = {
        mainHand = main,
        offHand = GetEquipped(ns.SLOT_OFFHAND),
        head = GetEquipped(ns.SLOT_HEAD),
        hands = GetEquipped(ns.SLOT_HANDS),
        feet = GetEquipped(ns.SLOT_FEET),
    }
end

local function EquipSavedSlot(saved, slot)
    if not saved or not (saved.link or saved.id) then
        return
    end
    local currentID = GetInventoryItemID("player", slot)
    if currentID and saved.id and currentID == saved.id then
        return
    end
    local item = saved.link or saved.id
    C_Item.EquipItemByName(item, slot)
end

function ns.EquipFishingGear()
    if InCombatLockdown() then
        ns.pending.refresh = true
        return
    end
    local pole = ns.FindBestFishingPole()
    if not pole then
        ns.Print("No usable fishing pole found in your bags.")
        return
    end
    local equippedID = GetInventoryItemID("player", ns.SLOT_MAINHAND)
    if equippedID ~= pole.id then
        C_Item.EquipItemByName(pole.link or pole.id, ns.SLOT_MAINHAND)
        ns.Print("Equipped " .. (pole.name or "fishing pole") .. ".")
    end

    if not LazyFishingDB.autoEquipHatBoots then
        return
    end

    ForEachBagItem(function(_, _, info)
        local hat = ns.FISHING_HAT_IDS[info.itemID]
        if hat then
            local current = GetInventoryItemID("player", ns.SLOT_HEAD)
            if current ~= info.itemID then
                C_Item.EquipItemByName(info.hyperlink or info.itemID, ns.SLOT_HEAD)
            end
        end
        local boots = ns.FISHING_BOOT_IDS[info.itemID]
        if boots then
            local current = GetInventoryItemID("player", ns.SLOT_FEET)
            if current ~= info.itemID then
                C_Item.EquipItemByName(info.hyperlink or info.itemID, ns.SLOT_FEET)
            end
        end
    end)
end

function ns.RestoreCombatGear()
    if InCombatLockdown() then
        ns.pending.disable = true
        return
    end
    local saved = LazyFishingDB.savedGear
    if not saved then
        return
    end

    -- Main-hand first so a 2H weapon can replace the pole, then off-hand/shield.
    EquipSavedSlot(saved.mainHand, ns.SLOT_MAINHAND)
    EquipSavedSlot(saved.offHand, ns.SLOT_OFFHAND)
    EquipSavedSlot(saved.head, ns.SLOT_HEAD)
    EquipSavedSlot(saved.hands, ns.SLOT_HANDS)
    EquipSavedSlot(saved.feet, ns.SLOT_FEET)

    C_Timer.After(0.4, function()
        if InCombatLockdown() then
            ns.pending.disable = true
            return
        end
        local currentMain = GetInventoryItemID("player", ns.SLOT_MAINHAND)
        if currentMain and ns.IsFishingPole(currentMain) and saved.mainHand then
            EquipSavedSlot(saved.mainHand, ns.SLOT_MAINHAND)
            EquipSavedSlot(saved.offHand, ns.SLOT_OFFHAND)
        end
        currentMain = GetInventoryItemID("player", ns.SLOT_MAINHAND)
        if not (currentMain and ns.IsFishingPole(currentMain) and saved.mainHand) then
            LazyFishingDB.savedGear = nil
        end
    end)
end

function ns.GetEquippedPoleName()
    local itemID = GetInventoryItemID("player", ns.SLOT_MAINHAND)
    if not itemID or not ns.IsFishingPole(itemID) then
        return "None"
    end
    local known = ns.POLE_BY_ID[itemID]
    if known then
        return known.name
    end
    local link = GetInventoryItemLink("player", ns.SLOT_MAINHAND)
    if link then
        local name = C_Item.GetItemInfo(link)
        if name then
            return name
        end
    end
    return "Fishing Pole"
end

function ns.GetPoleBonus()
    local itemID = GetInventoryItemID("player", ns.SLOT_MAINHAND)
    if not itemID then
        return 0
    end
    local known = ns.POLE_BY_ID[itemID]
    if known then
        return known.bonus
    end
    return 0
end
