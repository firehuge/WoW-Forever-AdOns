-- Floating solid-red Invite button, name label, dragging, and visibility.
local LGI = _G.LazyGuildInvite

local RED_R, RED_G, RED_B = 0.80, 0.12, 0.12
local HOVER_R, HOVER_G, HOVER_B = 0.90, 0.20, 0.20
local PRESS_R, PRESS_G, PRESS_B = 0.62, 0.08, 0.08
local EDGE_R, EDGE_G, EDGE_B = 0.45, 0.05, 0.05

local BUTTON_WIDTH = 108
local BUTTON_HEIGHT = 28
local FRAME_WIDTH = 124
local FRAME_HEIGHT = 50

local function ApplySolidBackdrop(frame, r, g, b)
  if not frame.SetBackdrop then
    return
  end
  frame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    tile = false,
    edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
  })
  frame:SetBackdropColor(r, g, b, 1)
  frame:SetBackdropBorderColor(EDGE_R, EDGE_G, EDGE_B, 1)
end

function LGI:SavePosition()
  local frame = self.buttonFrame
  if not frame or not self.db then
    return
  end
  local point, _, relativePoint, xOfs, yOfs = frame:GetPoint(1)
  if not point then
    return
  end
  self.db.point = point
  self.db.relativePoint = relativePoint or point
  self.db.xOfs = xOfs or 0
  self.db.yOfs = yOfs or 0
end

function LGI:RestorePosition()
  local frame = self.buttonFrame
  if not frame or not self.db then
    return
  end
  frame:ClearAllPoints()
  frame:SetPoint(
    self.db.point or "CENTER",
    UIParent,
    self.db.relativePoint or "CENTER",
    self.db.xOfs or 0,
    self.db.yOfs or 140
  )
end

function LGI:ResetPosition()
  if not self.db then
    return
  end
  self.db.point = "CENTER"
  self.db.relativePoint = "CENTER"
  self.db.xOfs = 0
  self.db.yOfs = 140
  self:RestorePosition()
  self:Print("Invite button position reset.")
end

function LGI:ToggleLock()
  if not self.db then
    return
  end
  self.db.locked = not self.db.locked
  self:ApplyLock()
  self:Print(self.db.locked and "Invite button locked." or "Invite button unlocked.")
end

function LGI:ApplyLock()
  local frame = self.buttonFrame
  if not frame then
    return
  end
  local unlocked = not (self.db and self.db.locked)
  frame:SetMovable(unlocked)
  frame:EnableMouse(true)
  if self.inviteButton then
    self.inviteButton:RegisterForDrag(unlocked and "LeftButton" or nil)
  end
  frame:RegisterForDrag(unlocked and "LeftButton" or nil)
end

function LGI:ToggleShown()
  if not self.db then
    return
  end
  self.db.shown = not self.db.shown
  self:RefreshButton()
  self:Print(self.db.shown and "Invite button shown." or "Invite button hidden.")
end

function LGI:UpdateButtonVisual(state)
  local button = self.inviteButton
  if not button then
    return
  end
  if state == "hover" then
    ApplySolidBackdrop(button, HOVER_R, HOVER_G, HOVER_B)
  elseif state == "pressed" then
    ApplySolidBackdrop(button, PRESS_R, PRESS_G, PRESS_B)
  else
    ApplySolidBackdrop(button, RED_R, RED_G, RED_B)
  end
end

function LGI:RefreshButton()
  local frame = self.buttonFrame
  if not frame or not self.db then
    return
  end

  local name = self.selectedName
  if self.nameLabel then
    if name then
      self.nameLabel:SetText(name)
      self.nameLabel:SetTextColor(1, 0.92, 0.55, 1)
    else
      self.nameLabel:SetText(self.EMPTY_LABEL)
      self.nameLabel:SetTextColor(0.75, 0.75, 0.75, 1)
    end
  end

  if self.clearButton then
    if name then
      self.clearButton:Show()
    else
      self.clearButton:Hide()
    end
  end

  local show = self.db.shown and not self:ShouldAutoHide()
  if show then
    frame:Show()
  else
    frame:Hide()
  end
end

function LGI:ShowInviteTooltip(owner)
  GameTooltip:SetOwner(owner, "ANCHOR_TOP")
  GameTooltip:SetText("Invite to Guild", 1, 1, 1)
  local name = self.selectedName
  if name then
    GameTooltip:AddLine("Selected: " .. name, 1, 0.92, 0.55, true)
    GameTooltip:AddLine("Click to invite this player.", 0.8, 0.8, 0.8, true)
  else
    GameTooltip:AddLine("Click a name in chat or target a player.", 0.8, 0.8, 0.8, true)
  end
  if self.db and self.db.locked then
    GameTooltip:AddLine("Dragging is locked. /lgi lock to unlock.", 0.7, 0.7, 0.7, true)
  else
    GameTooltip:AddLine("Drag to move. /lgi lock to lock.", 0.7, 0.7, 0.7, true)
  end
  GameTooltip:Show()
end

function LGI:CreateButton()
  if self.buttonFrame then
    return
  end

  local frame = CreateFrame("Frame", "LazyGuildInviteButtonFrame", UIParent, "BackdropTemplate")
  frame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
  frame:SetClampedToScreen(true)
  frame:SetFrameStrata("MEDIUM")
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  ApplySolidBackdrop(frame, 0.05, 0.05, 0.05, 0.85)
  if frame.SetBackdropColor then
    frame:SetBackdropColor(0.04, 0.04, 0.04, 0.82)
    frame:SetBackdropBorderColor(0.18, 0.18, 0.18, 1)
  end

  local invite = CreateFrame("Button", "LazyGuildInviteButton", frame, "BackdropTemplate")
  invite:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
  invite:SetPoint("TOP", frame, "TOP", 0, -4)
  invite:RegisterForClicks("LeftButtonUp")
  invite:RegisterForDrag("LeftButton")
  ApplySolidBackdrop(invite, RED_R, RED_G, RED_B)

  local label = invite:CreateFontString(nil, "OVERLAY")
  local fontObject = GameFontHighlightLarge or GameFontNormalLarge
  if fontObject then
    label:SetFontObject(fontObject)
    local fontPath, fontSize = fontObject:GetFont()
    if fontPath and fontSize then
      label:SetFont(fontPath, fontSize, "OUTLINE")
    end
  else
    label:SetFont("Fonts\\FRIZQT__.TTF", 16, "OUTLINE")
  end
  label:SetText("Invite")
  label:SetTextColor(1, 1, 1, 1)
  label:SetPoint("CENTER", invite, "CENTER", 0, 0)
  invite.label = label

  local nameLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  nameLabel:SetPoint("TOP", invite, "BOTTOM", 0, -3)
  nameLabel:SetWidth(FRAME_WIDTH - 8)
  nameLabel:SetJustifyH("CENTER")
  nameLabel:SetWordWrap(false)
  nameLabel:SetText(self.EMPTY_LABEL)

  local clear = CreateFrame("Button", "LazyGuildInviteClearButton", frame)
  clear:SetSize(14, 14)
  clear:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
  clear:RegisterForClicks("LeftButtonUp")
  local clearText = clear:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  clearText:SetPoint("CENTER")
  clearText:SetText("x")
  clearText:SetTextColor(0.85, 0.85, 0.85, 1)
  clear:SetScript("OnEnter", function(self)
    clearText:SetTextColor(1, 0.3, 0.3, 1)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Clear selected player", 1, 1, 1)
    GameTooltip:Show()
  end)
  clear:SetScript("OnLeave", function()
    clearText:SetTextColor(0.85, 0.85, 0.85, 1)
    GameTooltip:Hide()
  end)
  clear:SetScript("OnClick", function()
    LGI:ClearSelectedName()
  end)
  clear:Hide()

  local function startDrag()
    if LGI.db and not LGI.db.locked then
      frame:StartMoving()
    end
  end
  local function stopDrag()
    frame:StopMovingOrSizing()
    LGI:SavePosition()
  end

  frame:SetScript("OnDragStart", startDrag)
  frame:SetScript("OnDragStop", stopDrag)
  invite:SetScript("OnDragStart", startDrag)
  invite:SetScript("OnDragStop", stopDrag)

  invite:SetScript("OnEnter", function(self)
    LGI:UpdateButtonVisual("hover")
    LGI:ShowInviteTooltip(self)
  end)
  invite:SetScript("OnLeave", function()
    LGI:UpdateButtonVisual("normal")
    GameTooltip:Hide()
  end)
  invite:SetScript("OnMouseDown", function()
    LGI:UpdateButtonVisual("pressed")
  end)
  invite:SetScript("OnMouseUp", function(self)
    if self:IsMouseOver() then
      LGI:UpdateButtonVisual("hover")
    else
      LGI:UpdateButtonVisual("normal")
    end
  end)
  invite:SetScript("OnClick", function()
    LGI:InvitePlayer(LGI.selectedName)
  end)

  self.buttonFrame = frame
  self.inviteButton = invite
  self.nameLabel = nameLabel
  self.clearButton = clear

  self:RestorePosition()
  self:ApplyLock()
  self:RefreshButton()
end
