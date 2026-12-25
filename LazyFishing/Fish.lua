local _, ns = ...

-- Known Classic/Forever catchable fish and common cooked fish foods.
ns.KNOWN_FISH = {
    [6291] = true, -- Raw Brilliant Smallfish
    [6290] = true, -- Brilliant Smallfish
    [6289] = true, -- Raw Longjaw Mud Snapper
    [4592] = true, -- Longjaw Mud Snapper
    [6303] = true, -- Raw Slitherskin Mackerel
    [787] = true, -- Slitherskin Mackerel
    [6317] = true, -- Raw Loch Frenzy
    [6316] = true, -- Loch Frenzy Delight
    [6308] = true, -- Raw Bristle Whisker Catfish
    [4593] = true, -- Bristle Whisker Catfish
    [6361] = true, -- Raw Rainbow Fin Albacore
    [5095] = true, -- Rainbow Fin Albacore
    [6362] = true, -- Raw Rockscale Cod
    [4594] = true, -- Rockscale Cod
    [4603] = true, -- Raw Spotted Yellowtail
    [6887] = true, -- Spotted Yellowtail
    [8365] = true, -- Raw Mithril Head Trout
    [8364] = true, -- Mithril Head Trout
    [8959] = true, -- Raw Spinefin Halibut
    [8957] = true, -- Spinefin Halibut
    [13754] = true, -- Raw Glossy Mightfish
    [13756] = true, -- Raw Summer Bass
    [13758] = true, -- Raw Redgill
    [13759] = true, -- Raw Nightfin Snapper
    [13760] = true, -- Raw Sunscale Salmon
    [13888] = true, -- Darkclaw Lobster
    [13889] = true, -- Raw Whitescale Salmon
    [13890] = true, -- Raw Plated Armorfish
    [13893] = true, -- Large Raw Mightfish
    [21153] = true, -- Raw Greater Sagefish
    [21071] = true, -- Raw Sagefish
    [6358] = true, -- Oily Blackmouth
    [6359] = true, -- Firefin Snapper
    [13422] = true, -- Stonescale Eel
    [13755] = true, -- Winter Squid
    [13757] = true, -- Lightning Eel
    [6522] = true, -- Deviate Fish
    [6299] = true, -- Sickly Looking Fish
    [13546] = true, -- Bloodbelly Fish
    [1467] = true, -- Spotted Sunfish
    [251524] = true, -- Whimsyfin
    [13927] = true, -- Cooked Glossy Mightfish
    [13928] = true, -- Grilled Squid
    [13929] = true, -- Hot Smoked Bass
    [13930] = true, -- Filet of Redgill
    [13932] = true, -- Poached Sunscale Salmon
    [13933] = true, -- Lobster Stew
    [13934] = true, -- Mightfish Steak
    [13935] = true, -- Baked Salmon
    [21217] = true, -- Sagefish Delight
    [6657] = true, -- Savory Deviate Delight
    [5476] = true, -- Fillet of Frenzy
    [1322] = true, -- Fishliver Oil? skip if not fish - actually not a fish
}

-- Remove non-fish entries that slipped in.
ns.KNOWN_FISH[1322] = nil

local FISH_NAME_PATTERNS = {
    "Fish", "Snapper", "Salmon", "Trout", "Cod", "Bass", "Mackerel", "Halibut",
    "Albacore", "Catfish", "Eel", "Squid", "Lobster", "Sagefish", "Yellowtail",
    "Mightfish", "Redgill", "Smallfish", "Frenzy", "Blackmouth", "Deviate",
    "Sunfish", "Armorfish", "Whitescale", "Sunscale", "Nightfin", "Firefin",
    "Whimsyfin", "Sagefish",
}

local NOT_FISH_PATTERNS = {
    "Pole", "Attractor", "Lure", "Hat", "Boots", "Knife", "Oil", "Bowl",
    "Rack", "Hut", "Recipe", "Blueprint",
}

local BAG_FIRST = 0
local BAG_LAST = 5

function ns.FormatMoney(copper)
    if copper == nil then
        return "—"
    end
    copper = math.floor(tonumber(copper) or 0)
    if copper < 0 then
        copper = 0
    end
    if GetCoinTextureString then
        return GetCoinTextureString(copper)
    end
    local gold = math.floor(copper / 10000)
    local silver = math.floor((copper % 10000) / 100)
    local remain = copper % 100
    if gold > 0 then
        return string.format("%dg %ds %dc", gold, silver, remain)
    elseif silver > 0 then
        return string.format("%ds %dc", silver, remain)
    end
    return string.format("%dc", remain)
end

local function NameLooksLikeFish(name)
    if not name then
        return false
    end
    for i = 1, #NOT_FISH_PATTERNS do
        if string.find(name, NOT_FISH_PATTERNS[i], 1, true) then
            return false
        end
    end
    for i = 1, #FISH_NAME_PATTERNS do
        if string.find(name, FISH_NAME_PATTERNS[i], 1, true) then
            return true
        end
    end
    return false
end

function ns.IsFishItem(itemID, itemName)
    if not itemID then
        return false
    end
    if ns.KNOWN_FISH[itemID] then
        return true
    end
    if LazyFishingDB and LazyFishingDB.caughtFishIDs and LazyFishingDB.caughtFishIDs[itemID] then
        return true
    end

    local name = itemName
    local classID, subclassID
    if C_Item and C_Item.GetItemInfoInstant then
        local _, _, _, _, _, instantClass, instantSub = C_Item.GetItemInfoInstant(itemID)
        classID, subclassID = instantClass, instantSub
    end
    if (not name or name == "") and C_Item and C_Item.GetItemInfo then
        name = C_Item.GetItemInfo(itemID)
    end
    if not NameLooksLikeFish(name) then
        return false
    end
    -- Consumable, Trade Goods, or Quest items whose names look like fish.
    if classID == nil then
        return true
    end
    return classID == 0 or classID == 7 or classID == 12
end

function ns.RememberCaughtFish(itemID)
    if not itemID or not LazyFishingDB then
        return
    end
    LazyFishingDB.caughtFishIDs = LazyFishingDB.caughtFishIDs or {}
    LazyFishingDB.caughtFishIDs[itemID] = true
end

local function ItemNameSafe(itemID)
    if C_Item and C_Item.GetItemNameByID then
        return C_Item.GetItemNameByID(itemID)
    end
    return "Item " .. tostring(itemID)
end

function ns.GetItemSellPrice(itemID, itemLink)
    if not C_Item or not C_Item.GetItemInfo then
        return 0, nil, nil
    end
    local name, _, _, _, _, _, _, _, _, texture, sellPrice = C_Item.GetItemInfo(itemLink or itemID)
    if not name then
        if C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
        return 0, ItemNameSafe(itemID), texture
    end
    return sellPrice or 0, name, texture
end

function ns.GetAHUnitPrice(itemID)
    if not itemID then
        return nil, nil
    end

    if Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID then
        local ok, price = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, "LazyFishing", itemID)
        if ok and type(price) == "number" and price > 0 then
            return price, "Auctionator"
        end
    end

    if TSM_API and TSM_API.GetCustomPriceValue then
        local ok, price = pcall(TSM_API.GetCustomPriceValue, "DBMarket", "i:" .. itemID)
        if ok and type(price) == "number" and price > 0 then
            return price, "TSM"
        end
    end

    local cached = LazyFishingDB and LazyFishingDB.ahPrices and LazyFishingDB.ahPrices[itemID]
    if type(cached) == "number" and cached > 0 then
        return cached, "AH cache"
    end
    return nil, nil
end

function ns.CacheAHPrice(itemID, unitPrice)
    if not itemID or not unitPrice then
        return
    end
    unitPrice = tonumber(unitPrice)
    if not unitPrice or unitPrice <= 0 then
        return
    end
    LazyFishingDB = LazyFishingDB or {}
    LazyFishingDB.ahPrices = LazyFishingDB.ahPrices or {}
    local current = LazyFishingDB.ahPrices[itemID]
    if not current or unitPrice < current then
        LazyFishingDB.ahPrices[itemID] = unitPrice
    end
end

function ns.ScanBagsForFish()
    local byID = {}
    for bag = BAG_FIRST, BAG_LAST do
        local slots = 0
        if C_Container and C_Container.GetContainerNumSlots then
            slots = C_Container.GetContainerNumSlots(bag) or 0
        end
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and ns.IsFishItem(info.itemID, info.itemName) then
                local entry = byID[info.itemID]
                if not entry then
                    local sellPrice, name, texture = ns.GetItemSellPrice(info.itemID, info.hyperlink)
                    entry = {
                        id = info.itemID,
                        name = name or info.itemName or ItemNameSafe(info.itemID),
                        icon = info.iconFileID or texture,
                        quantity = 0,
                        sellPrice = sellPrice or 0,
                        link = info.hyperlink,
                    }
                    byID[info.itemID] = entry
                end
                entry.quantity = entry.quantity + (info.stackCount or 1)
            end
        end
    end

    local rows = {}
    local totalCount, totalVendor, totalAH = 0, 0, 0
    local missingAH = false
    for _, entry in pairs(byID) do
        local ahUnit = ns.GetAHUnitPrice(entry.id)
        entry.vendorTotal = (entry.sellPrice or 0) * entry.quantity
        entry.ahUnit = ahUnit
        entry.ahTotal = ahUnit and (ahUnit * entry.quantity) or nil
        if not ahUnit then
            missingAH = true
        else
            totalAH = totalAH + entry.ahTotal
        end
        totalCount = totalCount + entry.quantity
        totalVendor = totalVendor + entry.vendorTotal
        rows[#rows + 1] = entry
    end
    table.sort(rows, function(a, b)
        if a.quantity == b.quantity then
            return (a.name or "") < (b.name or "")
        end
        return a.quantity > b.quantity
    end)
    return rows, totalCount, totalVendor, totalAH, missingAH
end

local function CacheBrowseResults()
    if not (C_AuctionHouse and C_AuctionHouse.GetBrowseResults) then
        return
    end
    local results = C_AuctionHouse.GetBrowseResults()
    if not results then
        return
    end
    for i = 1, #results do
        local row = results[i]
        local itemID = row and row.itemKey and row.itemKey.itemID
        if itemID and row.minPrice then
            ns.CacheAHPrice(itemID, row.minPrice)
        end
    end
end

local function CacheCommodityResults(itemID)
    if not itemID or not (C_AuctionHouse and C_AuctionHouse.GetNumCommoditySearchResults) then
        return
    end
    local count = C_AuctionHouse.GetNumCommoditySearchResults(itemID) or 0
    local minPrice
    for i = 1, count do
        local info = C_AuctionHouse.GetCommoditySearchResultInfo(itemID, i)
        if info and info.unitPrice and (not minPrice or info.unitPrice < minPrice) then
            minPrice = info.unitPrice
        end
    end
    if minPrice then
        ns.CacheAHPrice(itemID, minPrice)
    end
end

local function CacheItemResults(itemKey)
    if not itemKey or not (C_AuctionHouse and C_AuctionHouse.GetNumItemSearchResults) then
        return
    end
    local itemID = itemKey.itemID
    local count = C_AuctionHouse.GetNumItemSearchResults(itemKey) or 0
    local minUnit
    for i = 1, count do
        local info = C_AuctionHouse.GetItemSearchResultInfo(itemKey, i)
        if info and info.buyoutAmount and info.buyoutAmount > 0 then
            local qty = info.quantity or 1
            if qty < 1 then
                qty = 1
            end
            local unit = math.floor(info.buyoutAmount / qty)
            if not minUnit or unit < minUnit then
                minUnit = unit
            end
        end
    end
    if itemID and minUnit then
        ns.CacheAHPrice(itemID, minUnit)
    end
end

function ns.InitAuctionCache()
    if ns.ahFrame then
        return
    end
    local frame = CreateFrame("Frame")
    ns.ahFrame = frame
    frame:SetScript("OnEvent", function(_, event, arg1)
        if event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then
            CacheBrowseResults()
        elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
            CacheCommodityResults(arg1)
        elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then
            CacheItemResults(arg1)
        end
        if ns.IsSessionPopoverShown and ns.IsSessionPopoverShown() then
            ns.UpdatePopovers()
        end
    end)
    if C_AuctionHouse then
        frame:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
        frame:RegisterEvent("COMMODITY_SEARCH_RESULTS_UPDATED")
        frame:RegisterEvent("ITEM_SEARCH_RESULTS_UPDATED")
    end
end
