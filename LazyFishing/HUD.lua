local _, ns = ...

local bar
local ticker

local function MakeLabel(parent, size, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetJustifyH(justify or "LEFT")
    if size then
        fs:SetFont(fs:GetFont(), size)
    end
    return fs
end

local function MakeCheck(parent, label, x, y, getter, setter)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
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

function ns.CreateBar()
    if bar then
        return
    end

    bar = CreateFrame("Frame", "LazyFishingBar", UIParent, "BackdropTemplate")
    bar:SetSize(460, 108)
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
    bar:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    bar:SetBackdropColor(0.04, 0.07, 0.10, 0.90)
    bar:SetBackdropBorderColor(0.25, 0.72, 0.92, 0.95)
    RestoreBarPosition()
    bar:Hide()

    local title = MakeLabel(bar, 13)
    title:SetPoint("TOPLEFT", 10, -8)
    title:SetText("|cff4fc3f7LazyFishing|r")

    local toggle = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
    toggle:SetSize(72, 20)
    toggle:SetPoint("TOPRIGHT", -8, -6)
    toggle:SetText("Turn Off")
    toggle:SetScript("OnClick", function()
        ns.DisableFishingMode()
    end)
    bar.toggle = toggle

    bar.poleText = MakeLabel(bar)
    bar.poleText:SetPoint("TOPLEFT", 10, -28)
    bar.poleText:SetWidth(280)

    bar.lureText = MakeLabel(bar)
    bar.lureText:SetPoint("TOPLEFT", 10, -44)
    bar.lureText:SetWidth(280)

    bar.skillText = MakeLabel(bar)
    bar.skillText:SetPoint("TOPLEFT", 10, -60)
    bar.skillText:SetWidth(220)

    bar.statsText = MakeLabel(bar)
    bar.statsText:SetPoint("TOPRIGHT", -10, -28)
    bar.statsText:SetJustifyH("RIGHT")
    bar.statsText:SetWidth(150)

    local keybindButton = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
    keybindButton:SetSize(110, 20)
    keybindButton:SetPoint("TOPRIGHT", -86, -6)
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
    bar.keybindButton = keybindButton

    bar.autoLureCheck = MakeCheck(bar, "Auto-Lure", 8, -78, function()
        return LazyFishingDB.autoLure
    end, function(value)
        LazyFishingDB.autoLure = value
        ns.RefreshSecureAction()
    end)

    bar.doubleClickCheck = MakeCheck(bar, "Double Right-Click", 118, -78, function()
        return LazyFishingDB.doubleRightClick
    end, function(value)
        LazyFishingDB.doubleRightClick = value
    end)

    bar.soundCheck = MakeCheck(bar, "Focus Splash", 268, -78, function()
        return LazyFishingDB.focusSplashSound
    end, function(value)
        ns.SetFocusSplashSound(value)
    end)

    ns.bar = bar
end

function ns.UpdateBar()
    if not bar or not LazyFishingDB then
        return
    end
    local skill, _, modifier = ns.GetFishingSkill()
    local poleBonus = ns.GetPoleBonus()
    local lureInfo = ns.GetActiveLureInfo()
    local lureLabel = "None"
    if lureInfo then
        local remain = math.floor(((lureInfo.remainingTimeMs or 0) / 1000) + 0.5)
        lureLabel = "Active (" .. ns.FormatDuration(remain) .. ")"
    else
        local best = ns.FindBestLure()
        if LazyFishingDB.autoLure and best then
            lureLabel = "Ready: " .. best.name .. " (+" .. best.bonus .. ")"
        end
    end

    bar.poleText:SetText("Pole: |cffffffff" .. ns.GetEquippedPoleName() .. "|r")
    bar.lureText:SetText("Lure: |cffffffff" .. lureLabel .. "|r")
    local bonusText = ""
    local totalBonus = (modifier or 0)
    if totalBonus == 0 then
        totalBonus = poleBonus
    end
    if totalBonus > 0 then
        bonusText = " |cff88ff88(+" .. totalBonus .. ")|r"
    end
    bar.skillText:SetText("Fishing: |cffffffff" .. tostring(skill) .. "|r" .. bonusText)
    bar.statsText:SetText(string.format("Catches: %d\nTime: %s", LazyFishingDB.sessionCatches or 0, ns.FormatDuration(ns.GetSessionDuration())))

    if not ns.IsListeningForKey() then
        bar.keybindButton:SetText(LazyFishingDB.keybind or "SPACE")
    end
    bar.autoLureCheck:SetChecked(LazyFishingDB.autoLure)
    bar.doubleClickCheck:SetChecked(LazyFishingDB.doubleRightClick)
    bar.soundCheck:SetChecked(LazyFishingDB.focusSplashSound)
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
    if bar then
        bar:Hide()
    end
end

function ns.ResetBar()
    LazyFishingDB.barPoint = { "CENTER", nil, "CENTER", 0, -180 }
    LazyFishingDB.keybind = "SPACE"
    LazyFishingDB.autoLure = true
    LazyFishingDB.doubleRightClick = true
    LazyFishingDB.focusSplashSound = true
    LazyFishingDB.autoEquipHatBoots = true
    LazyFishingDB.sessionCatches = 0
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
