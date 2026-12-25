local _, ns = ...

local BUTTON_HEIGHT = 21
local BUTTON_GAP = 1
local BAR_PAD = 1
local TAB_GAP = 2

local BACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 0 },
}

local FALLBACK_COLORS = {
    SAY = { 1.00, 1.00, 1.00 },
    YELL = { 1.00, 0.25, 0.25 },
    PARTY = { 0.67, 0.67, 1.00 },
    RAID = { 1.00, 0.50, 0.00 },
    INSTANCE_CHAT = { 1.00, 0.50, 0.00 },
    GUILD = { 0.25, 1.00, 0.25 },
    OFFICER = { 0.25, 0.75, 0.25 },
    WHISPER = { 1.00, 0.50, 1.00 },
    BN_WHISPER = { 1.00, 0.50, 1.00 },
    CHANNEL = { 1.00, 0.75, 0.75 },
}

ns.BUTTONS = {
    { id = "say", label = "Say", width = 34, chatType = "SAY", tip = "Say", slash = "/s" },
    { id = "gen", label = "Gen", width = 34, chatType = "CHANNEL", tip = "General", slash = "/1" },
    { id = "trade", label = "Trade", width = 42, chatType = "CHANNEL", tip = "Trade", slash = "/2" },
    { id = "lfg", label = "LFG", width = 34, chatType = "CHANNEL", tip = "LookingForGroup", slash = "/4" },
    { id = "party", label = "Party", width = 40, chatType = "PARTY", tip = "Party", slash = "/p" },
    { id = "raid", label = "Raid", width = 38, chatType = "RAID", tip = "Raid / Instance", slash = "/ra" },
    { id = "guild", label = "Guild", width = 40, chatType = "GUILD", tip = "Guild", slash = "/g" },
    { id = "yell", label = "Yell", width = 36, chatType = "YELL", tip = "Yell", slash = "/y" },
    { id = "reply", label = "Reply", width = 42, chatType = "WHISPER", tip = "Whisper Reply", slash = "/r" },
    { id = "officer", label = "Off", width = 32, chatType = "OFFICER", tip = "Officer", slash = "/o" },
}

local function ApplyTabBackdrop(frame, bgR, bgG, bgB, bgA, borderR, borderG, borderB, borderA)
    if not frame.SetBackdrop then
        return
    end
    frame:SetBackdrop(BACKDROP)
    frame:SetBackdropColor(bgR, bgG, bgB, bgA)
    frame:SetBackdropBorderColor(borderR, borderG, borderB, borderA)
end

local function ColorFromChatType(chatType, channelId)
    local info
    if channelId and ChatTypeInfo then
        info = ChatTypeInfo["CHANNEL" .. tostring(channelId)]
    end
    if not info and ChatTypeInfo and chatType then
        info = ChatTypeInfo[chatType]
    end
    if info and info.r and info.g and info.b then
        return info.r, info.g, info.b
    end
    local fallback = FALLBACK_COLORS[chatType] or FALLBACK_COLORS.SAY
    return fallback[1], fallback[2], fallback[3]
end

local function GetAnchorTab()
    if ChatFrame1Tab and ChatFrame1Tab.IsShown then
        return ChatFrame1Tab
    end
    if GeneralDockManager then
        return GeneralDockManager
    end
    return ChatFrame1 or UIParent
end

function ns.SaveFreePosition()
    local bar = ns.bar
    local db = LazyChatDB
    if not bar or not db then
        return
    end
    local point, _, relativePoint, xOfs, yOfs = bar:GetPoint(1)
    if not point then
        return
    end
    db.point = point
    db.relativePoint = relativePoint or point
    db.xOfs = xOfs or 0
    db.yOfs = yOfs or 0
    db.useDefaultAnchor = false
end

function ns.AnchorBar()
    local bar = ns.bar
    local db = LazyChatDB
    if not bar or not db then
        return
    end

    bar:ClearAllPoints()
    if db.useDefaultAnchor ~= false then
        local tab = GetAnchorTab()
        bar:SetPoint("BOTTOMLEFT", tab, "TOPLEFT", 0, TAB_GAP)
        return
    end

    bar:SetPoint(
        db.point or "BOTTOMLEFT",
        UIParent,
        db.relativePoint or db.point or "BOTTOMLEFT",
        db.xOfs or 32,
        db.yOfs or 180
    )
end

function ns.ResetBarPosition()
    local db = LazyChatDB
    if not db then
        return
    end
    db.useDefaultAnchor = true
    db.point = nil
    db.relativePoint = nil
    db.xOfs = nil
    db.yOfs = nil
    db.locked = true
    ns.ApplyLock()
    ns.AnchorBar()
    ns.Print("Chat bar snapped back above the General and Combat Log tabs.")
end

function ns.SetLocked(locked)
    local db = LazyChatDB
    if not db then
        return
    end
    db.locked = locked and true or false
    ns.ApplyLock()
    if db.locked then
        ns.Print("Chat bar locked.")
    else
        ns.Print("Chat bar unlocked. Drag it anywhere, then /lc lock.")
    end
end

function ns.ApplyLock()
    local bar = ns.bar
    local db = LazyChatDB
    if not bar or not db then
        return
    end
    local unlocked = not db.locked
    bar:SetMovable(unlocked)
    bar:EnableMouse(true)
    bar:RegisterForDrag(unlocked and "LeftButton" or nil)
    if ns.buttons then
        for _, button in pairs(ns.buttons) do
            button:RegisterForDrag(unlocked and "LeftButton" or nil)
        end
    end
end

function ns.SetBarShown(shown)
    local db = LazyChatDB
    if not db then
        return
    end
    db.shown = shown and true or false
    ns.RefreshBar()
    ns.Print(db.shown and "Chat bar shown." or "Chat bar hidden.")
end

function ns.SetScale(scale)
    local db = LazyChatDB
    if not db then
        return
    end
    db.scale = ns.Clamp(scale, 0.75, 1.50)
    if ns.bar then
        ns.bar:SetScale(db.scale)
    end
    ns.AnchorBar()
end

local function ButtonChatType(spec)
    if spec.id == "raid" then
        return ns.GetRaidChatType()
    end
    if spec.id == "reply" then
        local _, chatType = ns.GetLastWhisperTarget()
        return chatType or "WHISPER"
    end
    return spec.chatType
end

local function ButtonChannelId(spec)
    if spec.id == "gen" or spec.id == "trade" or spec.id == "lfg" then
        local state = ns.GetChannelState(spec.id)
        return state and state.id or nil
    end
    return nil
end

local function IsButtonActive(spec)
    local activeType = ns.GetActiveChatType()
    if not activeType then
        return false
    end
    if spec.id == "gen" or spec.id == "trade" or spec.id == "lfg" then
        if activeType ~= "CHANNEL" then
            return false
        end
        local channelId = tonumber(ns.GetActiveChannelTarget())
        local state = ns.GetChannelState(spec.id)
        return channelId and state and state.id and channelId == state.id
    end
    if spec.id == "raid" then
        return activeType == "RAID" or activeType == "INSTANCE_CHAT"
    end
    if spec.id == "reply" then
        return activeType == "WHISPER" or activeType == "BN_WHISPER" or activeType == "SMART_WHISPER"
    end
    return activeType == spec.chatType
end

local function PaintButton(button, hovered)
    local spec = button.spec
    local available = button.available
    local active = button.active
    local r, g, b = ColorFromChatType(ButtonChatType(spec), ButtonChannelId(spec))

    local bgA = 0.72
    local borderR, borderG, borderB, borderA = 0.28, 0.28, 0.30, 0.90
    if active then
        bgA = 0.88
        borderR, borderG, borderB, borderA = 1.00, 0.82, 0.28, 1
    elseif hovered then
        bgA = 0.84
        borderR, borderG, borderB, borderA = 0.95, 0.82, 0.45, 1
    end

    ApplyTabBackdrop(button, 0.05, 0.05, 0.06, bgA, borderR, borderG, borderB, borderA)

    if not available then
        button.label:SetTextColor(r * 0.45, g * 0.45, b * 0.45, 0.85)
    elseif active or hovered then
        button.label:SetTextColor(1, 0.92, 0.55, 1)
    else
        button.label:SetTextColor(r, g, b, 1)
    end
end

local function ShowButtonTooltip(button)
    local spec = button.spec
    GameTooltip:SetOwner(button, "ANCHOR_TOP")
    GameTooltip:SetText(spec.tip, 1, 0.92, 0.55)

    if spec.id == "gen" or spec.id == "trade" or spec.id == "lfg" then
        local state = ns.GetChannelState(spec.id)
        if state and state.joined and state.id then
            GameTooltip:AddLine("Channel /" .. state.id .. "  " .. (state.name or spec.tip), 0.90, 0.90, 0.90, true)
            GameTooltip:AddLine("Zone: " .. ns.GetZoneLabel(), 0.75, 0.78, 0.82, true)
            if state.disabled then
                GameTooltip:AddLine("This channel is currently disabled.", 1, 0.55, 0.35, true)
            end
        else
            GameTooltip:AddLine("Not joined.", 0.80, 0.80, 0.80, true)
        end
    elseif spec.id == "raid" then
        if ns.GetRaidChatType() == "INSTANCE_CHAT" then
            GameTooltip:AddLine("Switches to Instance chat (/i).", 0.90, 0.90, 0.90, true)
        else
            GameTooltip:AddLine("Raid chat (/ra).", 0.90, 0.90, 0.90, true)
        end
    elseif spec.id == "reply" then
        local target = ns.GetLastWhisperTarget()
        if target then
            GameTooltip:AddLine("Reply to " .. target, 1.00, 0.50, 1.00, true)
        else
            GameTooltip:AddLine("No whisper to reply to.", 0.80, 0.80, 0.80, true)
        end
    else
        GameTooltip:AddLine(spec.slash .. "  " .. spec.tip, 0.90, 0.90, 0.90, true)
    end

    local available, reason = ns.GetButtonAvailability(spec.id)
    if not available and reason then
        GameTooltip:AddLine(reason, 1, 0.55, 0.35, true)
    else
        GameTooltip:AddLine("Click to switch chat. Right-click for options.", 0.70, 0.74, 0.78, true)
    end
    if LazyChatDB and not LazyChatDB.locked then
        GameTooltip:AddLine("Drag to move the bar.", 0.70, 0.74, 0.78, true)
    end
    GameTooltip:Show()
end

local function LayoutButtons()
    local bar = ns.bar
    if not bar or not ns.buttons then
        return
    end

    local db = LazyChatDB
    local x = BAR_PAD
    local shownCount = 0
    for i = 1, #ns.BUTTONS do
        local spec = ns.BUTTONS[i]
        local button = ns.buttons[spec.id]
        local visible = db and db.buttons and db.buttons[spec.id] ~= false
        if spec.id == "officer" then
            visible = ns.ShouldShowOfficerButton()
        end
        if visible then
            button:ClearAllPoints()
            button:SetPoint("LEFT", bar, "LEFT", x, 0)
            button:Show()
            x = x + spec.width + BUTTON_GAP
            shownCount = shownCount + 1
        else
            button:Hide()
        end
    end

    local width = math.max(40, x + BAR_PAD - BUTTON_GAP)
    if shownCount == 0 then
        width = 40
    end
    bar:SetSize(width, BUTTON_HEIGHT + 2)
end

function ns.RefreshActiveHighlight()
    if not ns.buttons then
        return
    end
    for i = 1, #ns.BUTTONS do
        local spec = ns.BUTTONS[i]
        local button = ns.buttons[spec.id]
        if button then
            button.active = IsButtonActive(spec)
            PaintButton(button, button.hovered)
        end
    end
end

function ns.RefreshBar()
    local bar = ns.bar
    local db = LazyChatDB
    if not bar or not db then
        return
    end

    bar:SetScale(db.scale or 1)
    ns.ApplyLock()
    LayoutButtons()
    ns.AnchorBar()

    for i = 1, #ns.BUTTONS do
        local spec = ns.BUTTONS[i]
        local button = ns.buttons[spec.id]
        local available = ns.GetButtonAvailability(spec.id)
        button.available = available
        button.active = IsButtonActive(spec)
        if spec.id == "raid" then
            button.label:SetText(ns.GetRaidChatType() == "INSTANCE_CHAT" and "Inst" or "Raid")
        elseif spec.id == "gen" then
            local state = ns.GetChannelState("gen")
            if state and state.id then
                button.label:SetText("Gen")
            end
        end
        PaintButton(button, button.hovered)
    end

    if db.shown then
        bar:Show()
    else
        bar:Hide()
        ns.HideOptions()
    end
end

local function StartDrag(bar)
    if LazyChatDB and not LazyChatDB.locked then
        bar:StartMoving()
        bar.isMoving = true
    end
end

local function StopDrag(bar)
    if bar.isMoving then
        bar:StopMovingOrSizing()
        bar.isMoving = false
        ns.SaveFreePosition()
    end
end

function ns.CreateBar()
    if ns.bar then
        return
    end

    local bar = CreateFrame("Frame", "LazyChatBar", UIParent, "BackdropTemplate")
    bar:SetSize(360, BUTTON_HEIGHT + 2)
    bar:SetFrameStrata("MEDIUM")
    bar:SetFrameLevel(20)
    bar:SetClampedToScreen(true)
    bar:SetMovable(true)
    bar:EnableMouse(true)
    ApplyTabBackdrop(bar, 0.02, 0.02, 0.03, 0.35, 0.18, 0.18, 0.20, 0.55)
    bar:SetScript("OnDragStart", StartDrag)
    bar:SetScript("OnDragStop", StopDrag)
    bar:SetScript("OnEvent", nil)

    local elapsed = 0
    bar:SetScript("OnUpdate", function(self, delta)
        elapsed = elapsed + delta
        if elapsed < 0.25 then
            return
        end
        elapsed = 0
        if LazyChatDB and LazyChatDB.useDefaultAnchor ~= false and LazyChatDB.shown then
            ns.AnchorBar()
        end
        if ns.GetActiveEditBox() then
            ns.RefreshActiveHighlight()
        end
    end)

    ns.bar = bar
    ns.buttons = {}

    for i = 1, #ns.BUTTONS do
        local spec = ns.BUTTONS[i]
        local button = CreateFrame("Button", "LazyChatButton" .. spec.id, bar, "BackdropTemplate")
        button:SetSize(spec.width, BUTTON_HEIGHT)
        button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        button.spec = spec
        button.available = true
        button.active = false
        button.hovered = false

        local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", 0, 0)
        label:SetText(spec.label)
        button.label = label

        button:SetScript("OnEnter", function(self)
            self.hovered = true
            PaintButton(self, true)
            ShowButtonTooltip(self)
        end)
        button:SetScript("OnLeave", function(self)
            self.hovered = false
            PaintButton(self, false)
            GameTooltip:Hide()
        end)
        button:SetScript("OnClick", function(self, mouseButton)
            if mouseButton == "RightButton" then
                ns.ToggleOptions()
                return
            end
            ns.SwitchChat(self.spec.id)
        end)
        button:SetScript("OnDragStart", function()
            StartDrag(bar)
        end)
        button:SetScript("OnDragStop", function()
            StopDrag(bar)
        end)

        ns.buttons[spec.id] = button
    end

    ns.ApplyLock()
    ns.AnchorBar()
end
