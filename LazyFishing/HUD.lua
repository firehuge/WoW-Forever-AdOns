local _, ns = ...

local bar
local ticker

local NAVY = { 0.043, 0.102, 0.169, 0.94 }
local GOLD = { 0.78, 0.62, 0.28, 1 }
local GOLD_SOFT = { 0.93, 0.82, 0.55, 1 }
local TEAL = { 0.10, 0.22, 0.28, 0.96 }

local function ApplyBackdrop(frame, bg, border, edgeSize)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = edgeSize or 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
    frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
end

local function MakeLabel(parent, fontObject, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", fontObject or "GameFontHighlightSmall")
    fs:SetJustifyH(justify or "LEFT")
    return fs
end

local function SaveBarPosition()
    if not bar then
        return
    end
    local point, _, relPoint, x, y = bar:GetPoint(1)
    LazyFishingDB.barPoint = { point, nil, relPoint, x, y }
end

local function RestoreBarPosition()
    local point = LazyFishingDB.barPoint
    bar:ClearAllPoints()
    if point and point[1] then
        bar:SetPoint(point[1], UIParent, point[3] or point[1], point[4] or 0, point[5] or -180)
    else
        bar:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
    end
end

local function CreateIconButton(parent, name, icon, tooltipTitle, tooltipBody)
    local button = CreateFrame("Button", name, parent, "BackdropTemplate")
    button:SetSize(32, 32)
    ApplyBackdrop(button, { 0.06, 0.10, 0.14, 0.95 }, GOLD, 1)

    local tex = button:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 3, -3)
    tex:SetPoint("BOTTOMRIGHT", -3, 3)
    tex:SetTexture(icon)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    button.icon = tex

    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    highlight:SetBlendMode("ADD")

    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(tooltipTitle, GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])
        if tooltipBody then
            GameTooltip:AddLine(tooltipBody, 0.85, 0.88, 0.90, true)
        end
        if self.tooltipExtra then
            self.tooltipExtra(GameTooltip)
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return button
end

function ns.SetKeybindButtonLabel(text)
    if bar and bar.keybindText then
        bar.keybindText:SetText(text or "Space")
    end
end

function ns.CreateBar()
    if bar then
        return
    end

    bar = CreateFrame("Frame", "LazyFishingBar", UIParent, "BackdropTemplate")
    bar:SetSize(438, 156)
    bar:SetFrameStrata("MEDIUM")
    bar:SetClampedToScreen(true)
    bar:SetMovable(true)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", bar.StartMoving)
    bar:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SaveBarPosition()
    end)
    RestoreBarPosition()
    bar:Hide()

    local main = CreateFrame("Frame", "LazyFishingMainBar", bar, "BackdropTemplate")
    main:SetSize(438, 114)
    main:SetPoint("TOP", bar, "TOP", 0, 0)
    ApplyBackdrop(main, NAVY, GOLD, 2)
    bar.main = main

    local iconFrame = CreateFrame("Frame", nil, main, "BackdropTemplate")
    iconFrame:SetSize(42, 42)
    iconFrame:SetPoint("TOPLEFT", main, "TOPLEFT", 7, -8)
    ApplyBackdrop(iconFrame, { 0.02, 0.05, 0.08, 1 }, GOLD, 1)

    local icon = iconFrame:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 3, -3)
    icon:SetPoint("BOTTOMRIGHT", -3, 3)
    icon:SetTexture("Interface\\Icons\\Trade_Fishing")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    bar.fishingIcon = icon

    local modeButton = CreateFrame("Button", "LazyFishingModeButton", main, "BackdropTemplate")
    modeButton:SetSize(78, 20)
    modeButton:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 10, -2)
    ApplyBackdrop(modeButton, TEAL, { 0.35, 0.55, 0.62, 1 }, 1)
    local modeText = MakeLabel(modeButton, "GameFontHighlightSmall", "CENTER")
    modeText:SetPoint("CENTER")
    modeText:SetText("Mode: ON")
    bar.modeButton = modeButton
    bar.modeText = modeText
    modeButton:SetScript("OnClick", function()
        ns.ToggleFishingMode()
    end)

    local skillText = MakeLabel(main, "GameFontNormal")
    skillText:SetPoint("LEFT", modeButton, "RIGHT", 8, 0)
    skillText:SetPoint("RIGHT", main, "RIGHT", -92, 0)
    skillText:SetTextColor(GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])
    bar.skillText = skillText

    local poleText = MakeLabel(main, "GameFontHighlightSmall")
    poleText:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 10, -24)
    poleText:SetPoint("RIGHT", main, "RIGHT", -92, 0)
    bar.poleText = poleText

    local lureText = MakeLabel(main, "GameFontHighlightSmall")
    lureText:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 10, -40)
    lureText:SetPoint("RIGHT", main, "RIGHT", -10, 0)
    bar.lureText = lureText

    local statusText = MakeLabel(main, "GameFontHighlightSmall")
    statusText:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 10, -56)
    statusText:SetPoint("RIGHT", main, "RIGHT", -10, 0)
    statusText:SetTextColor(0.40, 0.86, 0.42)
    bar.statusText = statusText

    local function MakeToggle(name, label, x)
        local button = CreateFrame("Button", name, main, "BackdropTemplate")
        button:SetSize(86, 18)
        button:SetPoint("BOTTOMLEFT", main, "BOTTOMLEFT", x, 8)
        ApplyBackdrop(button, TEAL, { 0.35, 0.55, 0.62, 1 }, 1)
        local text = MakeLabel(button, "GameFontHighlightSmall", "CENTER")
        text:SetPoint("CENTER")
        text:SetText(label)
        button.label = text
        return button
    end

    local lureToggle = MakeToggle("LazyFishingAutoLureToggle", "Auto-Lure", 8)
    lureToggle:SetScript("OnClick", function()
        LazyFishingDB.autoLure = not LazyFishingDB.autoLure
        ns.RefreshSecureAction()
        ns.UpdateBar()
    end)
    bar.lureToggle = lureToggle

    local dblToggle = MakeToggle("LazyFishingDblClickToggle", "Dbl-RClick", 98)
    dblToggle:SetScript("OnClick", function()
        LazyFishingDB.doubleRightClick = not LazyFishingDB.doubleRightClick
        ns.UpdateBar()
    end)
    bar.dblToggle = dblToggle

    local splashToggle = MakeToggle("LazyFishingSplashToggle", "Splash SFX", 188)
    splashToggle:SetScript("OnClick", function()
        ns.SetFocusSplashSound(not LazyFishingDB.focusSplashSound)
        ns.UpdateBar()
    end)
    bar.splashToggle = splashToggle

    local statsText = MakeLabel(main, "GameFontHighlightSmall", "RIGHT")
    statsText:SetPoint("BOTTOMRIGHT", main, "BOTTOMRIGHT", -10, 10)
    bar.statsText = statsText

    local keybindButton = CreateFrame("Button", "LazyFishingKeybindPill", main, "BackdropTemplate")
    keybindButton:SetSize(62, 24)
    keybindButton:SetPoint("TOPRIGHT", main, "TOPRIGHT", -18, -8)
    ApplyBackdrop(keybindButton, TEAL, { 0.35, 0.55, 0.62, 1 }, 1)
    local keybindText = MakeLabel(keybindButton, "GameFontHighlightSmall", "CENTER")
    keybindText:SetPoint("CENTER")
    keybindText:SetText("Space")
    bar.keybindButton = keybindButton
    bar.keybindText = keybindText
    keybindButton:SetScript("OnClick", function()
        ns.StartKeybindCapture()
    end)
    keybindButton:SetScript("OnKeyDown", function(self, key)
        if ns.HandleBarKey(key) then
            self:SetPropagateKeyboardInput(false)
        else
            self:SetPropagateKeyboardInput(true)
        end
    end)
    keybindButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Fishing Key", GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])
        GameTooltip:AddLine("Click to rebind. Default is Space.", 0.85, 0.88, 0.90, true)
        GameTooltip:Show()
    end)
    keybindButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local close = CreateFrame("Button", nil, main)
    close:SetSize(14, 14)
    close:SetPoint("TOPRIGHT", main, "TOPRIGHT", -4, -3)
    local closeText = MakeLabel(close, "GameFontNormal", "CENTER")
    closeText:SetPoint("CENTER")
    closeText:SetText("×")
    closeText:SetTextColor(0.92, 0.22, 0.18)
    close:SetScript("OnClick", function()
        ns.DisableFishingMode()
    end)
    close:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Turn Fishing Mode off", 1, 0.4, 0.35)
        GameTooltip:Show()
    end)
    close:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    bar.close = close

    local dock = CreateFrame("Frame", "LazyFishingDock", bar)
    dock:SetSize(196, 34)
    dock:SetPoint("TOP", main, "BOTTOM", 0, -6)
    bar.dock = dock

    local buttons = {
        {
            key = "gear",
            icon = "Interface\\Icons\\INV_Fishingpole_02",
            title = "Pole / Gear",
            body = "Show equipped pole, saved combat weapons, and swap or restore.",
        },
        {
            key = "lure",
            icon = "Interface\\Icons\\INV_Misc_Orb_03",
            title = "Lures",
            body = "Left-click applies the chosen lure. Right-click opens lure options.",
        },
        {
            key = "cook",
            icon = "Interface\\Icons\\Spell_Fire_Fire",
            title = "Campfire / Cooking",
            body = "Drop a Basic Campfire if known, or open Cooking.",
        },
        {
            key = "session",
            icon = "Interface\\Icons\\INV_Misc_Book_09",
            title = "Session Tracker",
            body = "Show session catches, bag fish quantities, vendor value, and Auction House value.",
        },
        {
            key = "settings",
            icon = "Interface\\Icons\\Trade_Engineering",
            title = "Settings",
            body = "Auto-Lure, Double Right-Click, Focus Splash, Auto-Loot, rebind, and reset.",
        },
    }

    bar.dockButtons = {}
    for i = 1, #buttons do
        local info = buttons[i]
        local button = CreateIconButton(dock, "LazyFishingDock" .. info.key, info.icon, info.title, info.body)
        button:SetPoint("LEFT", dock, "LEFT", (i - 1) * 40, 0)
        button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        bar.dockButtons[info.key] = button
    end

    local lureBadge = MakeLabel(bar.dockButtons.lure, "GameFontNormalSmall", "CENTER")
    lureBadge:SetPoint("BOTTOM", bar.dockButtons.lure, "BOTTOM", 0, 1)
    lureBadge:SetTextColor(1, 0.92, 0.55)
    bar.lureBadge = lureBadge

    bar.dockButtons.gear:SetScript("OnClick", function()
        ns.TogglePopover("gear")
    end)
    bar.dockButtons.lure:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then
            ns.TogglePopover("lure")
        else
            ns.ApplyBestLureNow()
        end
    end)
    bar.dockButtons.lure.tooltipExtra = function(tooltip)
        local lureInfo = ns.GetActiveLureInfo()
        if lureInfo then
            local remain = math.floor(((lureInfo.remainingTimeMs or 0) / 1000) + 0.5)
            tooltip:AddLine("Active lure: " .. ns.FormatDuration(remain) .. " remaining", 0.4, 0.9, 0.45)
        else
            local chosen = ns.GetChosenLure()
            if chosen then
                tooltip:AddLine("Chosen: " .. chosen.name .. " (+" .. chosen.bonus .. ")", 0.9, 0.85, 0.6)
            else
                tooltip:AddLine("No usable lure in bags.", 0.8, 0.5, 0.4)
            end
        end
        tooltip:AddLine("Auto-Lure: " .. (LazyFishingDB.autoLure and "ON" or "OFF"), 0.75, 0.8, 0.85)
    end
    bar.dockButtons.cook:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then
            ns.TogglePopover("cook")
        else
            ns.OpenCookingOrCampfire()
        end
    end)
    bar.dockButtons.session:SetScript("OnClick", function()
        ns.TogglePopover("session")
    end)
    bar.dockButtons.settings:SetScript("OnClick", function()
        ns.TogglePopover("settings")
    end)

    ns.bar = bar
    if ns.CreatePopovers then
        ns.CreatePopovers(bar)
    end
end

local function GetStatusText()
    if ns.IsListeningForKey() then
        return "Press a key to bind…"
    end
    if ns.IsApplyingLure and ns.IsApplyingLure() then
        return "Applying " .. ns.applyingLureName .. "…"
    end
    if ns.IsFishingChannel() then
        return "|cff55dd66✓|r Good cast • press at the splash"
    end
    if not ns.IsFishingPole(GetInventoryItemID("player", ns.SLOT_MAINHAND)) then
        return "Equip a fishing pole to begin"
    end
    local key = ns.FormatKeybind(LazyFishingDB.keybind)
    if LazyFishingDB.autoLure and not ns.HasActiveLure() and ns.GetChosenLure() then
        return "Ready • press " .. key .. " to lure"
    end
    return "Ready • press " .. key .. " to cast"
end

function ns.UpdateBar()
    if not bar or not LazyFishingDB then
        return
    end

    local skill, maxSkill, modifier = ns.GetFishingSkill()
    local bonus = modifier or 0
    if bonus == 0 then
        bonus = ns.GetPoleBonus()
        local lureInfo = ns.GetActiveLureInfo()
        if lureInfo then
            local chosen = ns.GetChosenLure()
            if chosen then
                bonus = bonus + (chosen.bonus or 0)
            end
        end
    end
    local rank = ns.GetFishingRankName()
    local skillLine = string.format("%s %d/%d", rank, skill or 0, maxSkill or 0)
    if bonus and bonus > 0 then
        skillLine = skillLine .. string.format(" (+%d)", bonus)
    end
    bar.skillText:SetText(skillLine)
    bar.statusText:SetText(GetStatusText())
    bar.modeText:SetText((ns.channeling or ns.IsFishingChannel()) and "Reeling" or "Mode: ON")
    bar.poleText:SetText("Pole: " .. ns.GetEquippedPoleName())

    local lureInfo = ns.GetActiveLureInfo()
    if lureInfo then
        local remain = math.floor(((lureInfo.remainingTimeMs or 0) / 1000) + 0.5)
        local lureName = "Active lure"
        local chosen = ns.GetChosenLure()
        if chosen then
            lureName = chosen.name
        end
        bar.lureText:SetText(string.format("Lure: %s  %s", lureName, ns.FormatDuration(remain)))
        bar.lureBadge:SetText(ns.FormatDuration(remain))
    else
        local chosen = ns.GetChosenLure()
        if chosen then
            bar.lureText:SetText("Lure: none  (next: " .. chosen.name .. ")")
        else
            bar.lureText:SetText("Lure: none")
        end
        bar.lureBadge:SetText("")
    end

    local function PaintToggle(button, on, onLabel, offLabel)
        button.label:SetText(on and onLabel or offLabel)
        if on then
            button:SetBackdropColor(0.10, 0.32, 0.22, 0.96)
        else
            button:SetBackdropColor(0.28, 0.12, 0.12, 0.96)
        end
    end
    PaintToggle(bar.lureToggle, LazyFishingDB.autoLure, "Auto-Lure", "Lure: Off")
    PaintToggle(bar.dblToggle, LazyFishingDB.doubleRightClick, "Dbl-RClick", "RClick: Off")
    PaintToggle(bar.splashToggle, LazyFishingDB.focusSplashSound, "Splash SFX", "SFX: Off")
    bar.statsText:SetText(string.format("Catches %d   %s", LazyFishingDB.sessionCatches or 0, ns.FormatDuration(ns.GetSessionDuration())))

    if not ns.IsListeningForKey() then
        ns.SetKeybindButtonLabel(ns.FormatKeybind(LazyFishingDB.keybind))
    end

    if lureInfo then
        local icon = lureInfo.enchantIconID
        if icon then
            bar.dockButtons.lure.icon:SetTexture(icon)
        else
            bar.dockButtons.lure.icon:SetTexture("Interface\\Icons\\INV_Misc_Orb_03")
        end
    else
        bar.dockButtons.lure.icon:SetTexture("Interface\\Icons\\INV_Misc_Orb_03")
    end

    if ns.UpdatePopovers then
        ns.UpdatePopovers()
    end
end

function ns.ShowBar()
    ns.CreateBar()
    RestoreBarPosition()
    bar:Show()
    ns.UpdateBar()
    if ticker then
        ticker:Cancel()
    end
    ticker = C_Timer.NewTicker(0.25, function()
        if bar:IsShown() then
            ns.UpdateBar()
        end
    end)
end

function ns.HideBar()
    if ticker then
        ticker:Cancel()
        ticker = nil
    end
    if ns.HideAllPopovers then
        ns.HideAllPopovers()
    end
    if bar then
        bar:Hide()
    end
end

function ns.ResetBar()
    LazyFishingDB.barPoint = { "CENTER", nil, "CENTER", 0, -180 }
    LazyFishingDB.keybind = "SPACE"
    LazyFishingDB.autoLure = true
    LazyFishingDB.autoLoot = true
    LazyFishingDB.doubleRightClick = true
    LazyFishingDB.focusSplashSound = true
    LazyFishingDB.autoEquipHatBoots = true
    LazyFishingDB.preferredLureID = nil
    LazyFishingDB.sessionCatches = 0
    LazyFishingDB.sessionCatchLog = {}
    LazyFishingDB.caughtFishIDs = LazyFishingDB.caughtFishIDs or {}
    if bar then
        RestoreBarPosition()
    end
    if LazyFishingDB.fishingMode then
        ns.ApplyFishingBindings()
        ns.RefreshSecureAction()
        ns.UpdateBar()
    end
    ns.Print("Settings reset. Fishing Key is SPACE.")
end

function ns.RegisterSettings()
    if not Settings or not Settings.RegisterCanvasLayoutCategory then
        return
    end
    local panel = CreateFrame("Frame")
    panel.name = "LazyFishing"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("LazyFishing")

    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    subtitle:SetWidth(520)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetText("Use /fish to toggle Fishing Mode. While it is on, the Fishing Key (SPACE by default) casts, applies a lure, and reels with Soft Target Interact. Type /fish help for commands.")

    local category = Settings.RegisterCanvasLayoutCategory(panel, "LazyFishing")
    category.ID = "LazyFishing"
    Settings.RegisterAddOnCategory(category)
end
