local _, ns = ...

local popovers = {}
local NAVY = { 0.043, 0.102, 0.169, 0.96 }
local GOLD = { 0.78, 0.62, 0.28, 1 }
local GOLD_SOFT = { 0.93, 0.82, 0.55, 1 }

local function ApplyBackdrop(frame)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(NAVY[1], NAVY[2], NAVY[3], NAVY[4])
    frame:SetBackdropBorderColor(GOLD[1], GOLD[2], GOLD[3], 1)
end

local function MakePopover(parent, name, width, height)
    local frame = CreateFrame("Frame", name, parent, "BackdropTemplate")
    frame:SetSize(width, height)
    frame:SetPoint("TOP", parent.dock or parent, "BOTTOM", 0, -6)
    frame:SetFrameStrata("DIALOG")
    ApplyBackdrop(frame)
    frame:Hide()
    frame:EnableMouse(true)

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 10, -8)
    title:SetTextColor(GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])
    frame.title = title

    local close = CreateFrame("Button", nil, frame)
    close:SetSize(14, 14)
    close:SetPoint("TOPRIGHT", -4, -4)
    local closeText = close:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    closeText:SetPoint("CENTER")
    closeText:SetText("×")
    closeText:SetTextColor(0.92, 0.22, 0.18)
    close:SetScript("OnClick", function()
        frame:Hide()
    end)
    return frame
end

local function ItemLabel(saved)
    if not saved then
        return "None"
    end
    if saved.link then
        local name = C_Item.GetItemInfo(saved.link)
        if name then
            return name
        end
        return saved.link
    end
    if saved.id then
        local name = C_Item.GetItemInfo(saved.id)
        return name or ("item:" .. saved.id)
    end
    return "None"
end

local function MakeActionButton(parent, text, width)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width or 120, 20)
    button:SetText(text)
    return button
end

local function MakeCheck(parent, label, y, getter, setter)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", 10, y)
    check:SetSize(22, 22)
    local text = check.Text or check.text
    if not text then
        text = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetPoint("LEFT", check, "RIGHT", 2, 0)
        check.Text = text
    end
    text:SetText(label)
    check:SetScript("OnClick", function(self)
        setter(self:GetChecked() and true or false)
        ns.UpdateBar()
    end)
    check.getter = getter
    return check
end

function ns.HideAllPopovers()
    for _, frame in pairs(popovers) do
        frame:Hide()
    end
end

function ns.IsSessionPopoverShown()
    return popovers.session and popovers.session:IsShown()
end

function ns.TogglePopover(key)
    local frame = popovers[key]
    if not frame then
        return
    end
    local show = not frame:IsShown()
    ns.HideAllPopovers()
    if show then
        frame:Show()
        ns.UpdatePopovers()
    end
end

function ns.CreatePopovers(bar)
    if popovers.gear then
        return
    end

    local gear = MakePopover(bar, "LazyFishingGearPopover", 280, 148)
    gear.title:SetText("Pole / Gear")
    gear.pole = gear:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gear.pole:SetPoint("TOPLEFT", 10, -28)
    gear.pole:SetWidth(260)
    gear.pole:SetJustifyH("LEFT")
    gear.saved = gear:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gear.saved:SetPoint("TOPLEFT", 10, -58)
    gear.saved:SetWidth(260)
    gear.saved:SetJustifyH("LEFT")
    local swap = MakeActionButton(gear, "Equip Best Pole", 124)
    swap:SetPoint("BOTTOMLEFT", 10, 10)
    swap:SetScript("OnClick", function()
        ns.EquipFishingGear()
        ns.UpdateBar()
    end)
    local restore = MakeActionButton(gear, "Restore Weapons", 124)
    restore:SetPoint("BOTTOMRIGHT", -10, 10)
    restore:SetScript("OnClick", function()
        ns.RestoreCombatGear()
        ns.UpdateBar()
    end)
    popovers.gear = gear

    local lure = MakePopover(bar, "LazyFishingLurePopover", 280, 210)
    lure.title:SetText("Lures")
    lure.auto = MakeCheck(lure, "Auto-Lure", -28, function()
        return LazyFishingDB.autoLure
    end, function(value)
        LazyFishingDB.autoLure = value
        ns.RefreshSecureAction()
    end)
    lure.choice = lure:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lure.choice:SetPoint("TOPLEFT", 10, -54)
    lure.choice:SetWidth(260)
    lure.choice:SetJustifyH("LEFT")
    lure.list = lure:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lure.list:SetPoint("TOPLEFT", 10, -74)
    lure.list:SetWidth(260)
    lure.list:SetJustifyH("LEFT")
    local best = MakeActionButton(lure, "Best Available", 124)
    best:SetPoint("BOTTOMLEFT", 10, 34)
    best:SetScript("OnClick", function()
        LazyFishingDB.preferredLureID = nil
        ns.RefreshSecureAction()
        ns.Print("Lure choice: Best Available.")
    end)
    local apply = MakeActionButton(lure, "Apply Now", 124)
    apply:SetPoint("BOTTOMRIGHT", -10, 34)
    apply:SetScript("OnClick", function()
        ns.ApplyBestLureNow()
    end)
    local cycle = MakeActionButton(lure, "Next Lure in Bags", 160)
    cycle:SetPoint("BOTTOM", 0, 10)
    cycle:SetScript("OnClick", function()
        local usable = {}
        local all = ns.GetUsableLures()
        for i = 1, #all do
            if all[i].usable then
                usable[#usable + 1] = all[i]
            end
        end
        if #usable == 0 then
            ns.Print("No usable lure found in your bags.")
            return
        end
        local current = LazyFishingDB.preferredLureID
        local nextIndex = 1
        if current then
            for i = 1, #usable do
                if usable[i].id == current then
                    nextIndex = (i % #usable) + 1
                    break
                end
            end
        end
        LazyFishingDB.preferredLureID = usable[nextIndex].id
        ns.RefreshSecureAction()
        ns.Print("Preferred lure: " .. usable[nextIndex].name .. ".")
    end)
    popovers.lure = lure

    local cook = MakePopover(bar, "LazyFishingCookPopover", 260, 108)
    cook.title:SetText("Campfire / Cooking")
    cook.hint = cook:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cook.hint:SetPoint("TOPLEFT", 10, -30)
    cook.hint:SetWidth(240)
    cook.hint:SetJustifyH("LEFT")
    cook.hint:SetText("Cook your catch beside the water.")
    local fire = MakeActionButton(cook, "Campfire", 110)
    fire:SetPoint("BOTTOMLEFT", 10, 10)
    fire:SetScript("OnClick", function()
        if ns.KnowsCampfire() and ns.cookButton and not InCombatLockdown() then
            ns.cookButton:Click("LeftButton")
        else
            ns.Print("Basic Campfire is not known.")
        end
    end)
    local cooking = MakeActionButton(cook, "Open Cooking", 110)
    cooking:SetPoint("BOTTOMRIGHT", -10, 10)
    cooking:SetScript("OnClick", function()
        ns.OpenCookingWindow()
    end)
    popovers.cook = cook

    local session = MakePopover(bar, "LazyFishingSessionPopover", 392, 340)
    session.title:SetText("Session Tracker")
    session.summary = session:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    session.summary:SetPoint("TOPLEFT", 10, -28)
    session.summary:SetWidth(372)
    session.summary:SetJustifyH("LEFT")
    session.breakdown = session:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    session.breakdown:SetPoint("TOPLEFT", 10, -58)
    session.breakdown:SetWidth(372)
    session.breakdown:SetJustifyH("LEFT")

    local bagTitle = session:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    bagTitle:SetPoint("TOPLEFT", 10, -118)
    bagTitle:SetTextColor(GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])
    bagTitle:SetText("Bag Fish & Value")
    session.bagTitle = bagTitle

    local scroll = CreateFrame("ScrollFrame", "LazyFishingSessionScroll", session, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 8, -136)
    scroll:SetPoint("BOTTOMRIGHT", -28, 58)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(350, 20)
    scroll:SetScrollChild(content)
    session.scroll = scroll
    session.content = content
    session.rows = {}

    session.totals = session:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    session.totals:SetPoint("BOTTOMLEFT", 10, 22)
    session.totals:SetWidth(372)
    session.totals:SetJustifyH("LEFT")
    session.hint = session:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    session.hint:SetPoint("BOTTOMLEFT", 10, 8)
    session.hint:SetWidth(372)
    session.hint:SetJustifyH("LEFT")
    popovers.session = session

    local settings = MakePopover(bar, "LazyFishingSettingsPopover", 250, 196)
    settings.title:SetText("Settings")
    settings.autoLure = MakeCheck(settings, "Auto-Lure", -28, function()
        return LazyFishingDB.autoLure
    end, function(value)
        LazyFishingDB.autoLure = value
        ns.RefreshSecureAction()
    end)
    settings.doubleClick = MakeCheck(settings, "Double Right-Click", -50, function()
        return LazyFishingDB.doubleRightClick
    end, function(value)
        LazyFishingDB.doubleRightClick = value
    end)
    settings.sound = MakeCheck(settings, "Focus Splash Sound", -72, function()
        return LazyFishingDB.focusSplashSound
    end, function(value)
        ns.SetFocusSplashSound(value)
    end)
    settings.autoLoot = MakeCheck(settings, "Auto-Loot", -94, function()
        return LazyFishingDB.autoLoot
    end, function(value)
        ns.SetAutoLoot(value)
    end)
    local rebind = MakeActionButton(settings, "Rebind Key", 110)
    rebind:SetPoint("BOTTOMLEFT", 10, 10)
    rebind:SetScript("OnClick", function()
        ns.StartKeybindCapture()
    end)
    local reset = MakeActionButton(settings, "Reset Position", 110)
    reset:SetPoint("BOTTOMRIGHT", -10, 10)
    reset:SetScript("OnClick", function()
        LazyFishingDB.barPoint = { "CENTER", nil, "CENTER", 0, -180 }
        ns.ShowBar()
        ns.Print("Fishing Bar position reset.")
    end)
    popovers.settings = settings
end

function ns.UpdatePopovers()
    if not LazyFishingDB then
        return
    end

    local gear = popovers.gear
    if gear and gear:IsShown() then
        gear.pole:SetText("Equipped pole: |cffffffff" .. ns.GetEquippedPoleName() .. "|r")
        local saved = LazyFishingDB.savedGear
        if saved then
            gear.saved:SetText("Saved combat gear:\n|cffffffff" .. ItemLabel(saved.mainHand) .. "|r / |cffffffff" .. ItemLabel(saved.offHand) .. "|r / |cffffffff" .. ItemLabel(saved.ranged) .. "|r")
        else
            gear.saved:SetText("Saved combat gear: |cffffffffNone|r")
        end
    end

    local lure = popovers.lure
    if lure and lure:IsShown() then
        lure.auto:SetChecked(LazyFishingDB.autoLure)
        local chosen = ns.GetChosenLure()
        if LazyFishingDB.preferredLureID and chosen then
            lure.choice:SetText("Choice: |cffffffff" .. chosen.name .. "|r")
        else
            lure.choice:SetText("Choice: |cffffffffBest Available|r" .. (chosen and (" (" .. chosen.name .. ")") or ""))
        end
        local lines = {}
        local all = ns.GetUsableLures()
        for i = 1, #all do
            local entry = all[i]
            local mark = entry.usable and "" or " |cffaa6666(need " .. entry.reqSkill .. ")|r"
            lines[#lines + 1] = string.format("%s x%d  +%d%s", entry.name, entry.count, entry.bonus, mark)
        end
        if #lines == 0 then
            lure.list:SetText("No lures in bags.")
        else
            lure.list:SetText(table.concat(lines, "\n"))
        end
        local extra = math.max(0, #lines - 4)
        lure:SetHeight(210 + extra * 12)
    end

    local session = popovers.session
    if session and session:IsShown() then
        session.summary:SetText(string.format(
            "Catches: |cffffffff%d|r    Duration: |cffffffff%s|r",
            LazyFishingDB.sessionCatches or 0,
            ns.FormatDuration(ns.GetSessionDuration())
        ))
        local log = LazyFishingDB.sessionCatchLog or {}
        local catchRows = {}
        for name, qty in pairs(log) do
            catchRows[#catchRows + 1] = { name = name, qty = qty }
        end
        table.sort(catchRows, function(a, b)
            if a.qty == b.qty then
                return a.name < b.name
            end
            return a.qty > b.qty
        end)
        if #catchRows == 0 then
            session.breakdown:SetText("Catch breakdown: none yet.")
        else
            local lines = { "Catch breakdown:" }
            local limit = math.min(#catchRows, 3)
            for i = 1, limit do
                lines[#lines + 1] = string.format("|cffffffff%dx|r %s", catchRows[i].qty, catchRows[i].name)
            end
            session.breakdown:SetText(table.concat(lines, "\n"))
        end

        local fishRows, totalCount, totalVendor, totalAH, missingAH = ns.ScanBagsForFish()
        local content = session.content
        for i = 1, math.max(#session.rows, #fishRows) do
            local row = session.rows[i]
            if not row then
                row = CreateFrame("Frame", nil, content)
                row:SetSize(346, 28)
                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(20, 20)
                row.icon:SetPoint("LEFT", 2, 0)
                row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 6)
                row.name:SetWidth(170)
                row.name:SetJustifyH("LEFT")
                row.qty = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                row.qty:SetPoint("LEFT", row.icon, "RIGHT", 6, -7)
                row.value = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                row.value:SetPoint("RIGHT", -4, 0)
                row.value:SetWidth(160)
                row.value:SetJustifyH("RIGHT")
                session.rows[i] = row
            end
            local entry = fishRows[i]
            if entry then
                row:Show()
                row:SetPoint("TOPLEFT", 0, -((i - 1) * 30))
                row.icon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_Fish_02")
                row.name:SetText(entry.name or "Fish")
                row.qty:SetText("x" .. tostring(entry.quantity))
                local ahText = "—"
                if entry.ahUnit then
                    ahText = ns.FormatMoney(entry.ahUnit) .. " / " .. ns.FormatMoney(entry.ahTotal)
                end
                row.value:SetText("V " .. ns.FormatMoney(entry.vendorTotal) .. "\nAH " .. ahText)
            else
                row:Hide()
            end
        end
        content:SetHeight(math.max(20, #fishRows * 30))
        if #fishRows == 0 then
            session.bagTitle:SetText("Bag Fish & Value  |cffaaaaaa(no fish in bags)|r")
        else
            session.bagTitle:SetText("Bag Fish & Value")
        end

        local ahTotalText = (totalAH > 0 or not missingAH) and ns.FormatMoney(totalAH) or "—"
        if missingAH and totalAH == 0 then
            ahTotalText = "—"
        elseif missingAH then
            ahTotalText = ns.FormatMoney(totalAH) .. "+"
        end
        session.totals:SetText(string.format(
            "Totals: |cffffffff%d|r fish    Vendor %s    AH %s",
            totalCount,
            ns.FormatMoney(totalVendor),
            ahTotalText
        ))
        if missingAH then
            session.hint:SetText("Visit AH or install Auctionator for live AH prices")
        else
            session.hint:SetText("")
        end
    end

    local settings = popovers.settings
    if settings and settings:IsShown() then
        settings.autoLure:SetChecked(LazyFishingDB.autoLure)
        settings.doubleClick:SetChecked(LazyFishingDB.doubleRightClick)
        settings.sound:SetChecked(LazyFishingDB.focusSplashSound)
        settings.autoLoot:SetChecked(LazyFishingDB.autoLoot)
    end
end
