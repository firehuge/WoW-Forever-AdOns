local _, ns = ...

local GOLD = { 0.93, 0.82, 0.55 }
local TEXT = { 0.86, 0.89, 0.92 }

local function ApplyBackdrop(frame)
    if not frame.SetBackdrop then
        return
    end
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(0.05, 0.06, 0.08, 0.96)
    frame:SetBackdropBorderColor(0.78, 0.62, 0.28, 1)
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
    text:SetTextColor(TEXT[1], TEXT[2], TEXT[3])
    check:SetScript("OnClick", function(self)
        setter(self:GetChecked() and true or false)
        ns.RefreshOptions()
        ns.RefreshBar()
    end)
    check.getter = getter
    return check
end

local function MakeTinyButton(parent, text, width)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width or 54, 18)
    button:SetText(text)
    return button
end

function ns.HideOptions()
    if ns.options then
        ns.options:Hide()
    end
end

function ns.RefreshOptions()
    local frame = ns.options
    if not frame or not frame.checks then
        return
    end
    for i = 1, #frame.checks do
        local check = frame.checks[i]
        check:SetChecked(check.getter() and true or false)
    end
    if frame.scaleLabel then
        frame.scaleLabel:SetText(string.format("Scale  %.2f", LazyChatDB.scale or 1))
    end
    if frame.lockButton then
        frame.lockButton:SetText(LazyChatDB.locked and "Unlock" or "Lock")
    end
end

function ns.ToggleOptions()
    if not ns.options then
        ns.CreateOptions()
    end
    if ns.options:IsShown() then
        ns.options:Hide()
    else
        ns.ShowOptions()
    end
end

function ns.ShowOptions()
    if not ns.options then
        ns.CreateOptions()
    end
    ns.RefreshOptions()
    ns.options:ClearAllPoints()
    if ns.bar and ns.bar:IsShown() then
        ns.options:SetPoint("BOTTOMLEFT", ns.bar, "TOPLEFT", 0, 4)
    else
        ns.options:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
    end
    ns.options:Show()
end

function ns.CreateOptions()
    if ns.options then
        return
    end

    local frame = CreateFrame("Frame", "LazyChatOptions", UIParent, "BackdropTemplate")
    frame:SetSize(196, 328)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    ApplyBackdrop(frame)
    frame:Hide()

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 10, -8)
    title:SetText("LazyChat")
    title:SetTextColor(GOLD[1], GOLD[2], GOLD[3])

    local close = CreateFrame("Button", nil, frame)
    close:SetSize(16, 16)
    close:SetPoint("TOPRIGHT", -4, -4)
    local closeText = close:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    closeText:SetPoint("CENTER")
    closeText:SetText("x")
    closeText:SetTextColor(0.92, 0.22, 0.18)
    close:SetScript("OnClick", function()
        frame:Hide()
    end)

    local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 10, -26)
    hint:SetText("Show or hide buttons")
    hint:SetTextColor(0.70, 0.74, 0.78)

    frame.checks = {}
    local y = -44
    for i = 1, #ns.BUTTONS do
        local spec = ns.BUTTONS[i]
        local check = MakeCheck(frame, spec.tip, y, function()
            return LazyChatDB.buttons[spec.id] ~= false
        end, function(value)
            LazyChatDB.buttons[spec.id] = value
        end)
        frame.checks[#frame.checks + 1] = check
        y = y - 18
    end

    local officerCheck = MakeCheck(frame, "Always show Officer", y - 2, function()
        return LazyChatDB.showOfficer and true or false
    end, function(value)
        LazyChatDB.showOfficer = value
    end)
    frame.checks[#frame.checks + 1] = officerCheck

    local scaleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    scaleLabel:SetPoint("TOPLEFT", 12, y - 26)
    scaleLabel:SetTextColor(TEXT[1], TEXT[2], TEXT[3])
    frame.scaleLabel = scaleLabel

    local minus = MakeTinyButton(frame, "-", 22)
    minus:SetPoint("TOPLEFT", 118, y - 24)
    minus:SetScript("OnClick", function()
        ns.SetScale((LazyChatDB.scale or 1) - 0.05)
        ns.RefreshOptions()
    end)

    local plus = MakeTinyButton(frame, "+", 22)
    plus:SetPoint("LEFT", minus, "RIGHT", 4, 0)
    plus:SetScript("OnClick", function()
        ns.SetScale((LazyChatDB.scale or 1) + 0.05)
        ns.RefreshOptions()
    end)

    local lockButton = MakeTinyButton(frame, "Lock", 58)
    lockButton:SetPoint("BOTTOMLEFT", 10, 10)
    lockButton:SetScript("OnClick", function()
        ns.SetLocked(not LazyChatDB.locked)
        ns.RefreshOptions()
    end)
    frame.lockButton = lockButton

    local resetButton = MakeTinyButton(frame, "Reset", 58)
    resetButton:SetPoint("LEFT", lockButton, "RIGHT", 6, 0)
    resetButton:SetScript("OnClick", function()
        ns.ResetBarPosition()
        ns.RefreshOptions()
    end)

    local hideButton = MakeTinyButton(frame, "Hide", 48)
    hideButton:SetPoint("LEFT", resetButton, "RIGHT", 6, 0)
    hideButton:SetScript("OnClick", function()
        ns.SetBarShown(false)
    end)

    ns.options = frame
end
