-- Compact Copy Box: focused, highlighted /ginvite text for the player to copy and paste.
-- The addon never pastes into chat and never sends the invite.
local LGI = _G.LazyGuildInvite

local COPY_WIDTH = 196
local COPY_HEIGHT = 28

local function ApplyCopyBackdrop(frame)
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
  frame:SetBackdropColor(0.06, 0.06, 0.06, 0.95)
  frame:SetBackdropBorderColor(0.80, 0.12, 0.12, 1)
end

function LGI:IsCopyBoxShown()
  return self.copyFrame and self.copyFrame:IsShown()
end

function LGI:HideCopyBox()
  if self.copyEdit then
    self.copyEdit:ClearFocus()
  end
  if self.copyFrame then
    self.copyFrame:Hide()
  end
  if self.copyCatcher then
    self.copyCatcher:Hide()
  end
  self.copyHidePending = false
end

function LGI:ShowCopiedHint()
  if not self.hintLabel then
    return
  end
  self.hintLabel:SetText(self.COPIED_HINT)
  self.hintLabel:Show()
  self.hintSerial = (self.hintSerial or 0) + 1
  local serial = self.hintSerial
  if C_Timer and C_Timer.After then
    C_Timer.After(3, function()
      if LGI.hintSerial == serial and LGI.hintLabel then
        LGI.hintLabel:Hide()
      end
    end)
  end
end

function LGI:OnCopyBoxCopied()
  if self.copyHidePending then
    return
  end
  self.copyHidePending = true
  local copiedName = self.copyBoxName
  self:RecordInviteCopy()
  self:ShowCopiedHint()
  -- Hide on the next frame so the OS clipboard receives Ctrl+C first.
  if C_Timer and C_Timer.After then
    C_Timer.After(0, function()
      LGI:HideCopyBox()
      if copiedName then
        LGI:RemoveQueuedPlayer(copiedName)
      end
      LGI:RefreshButton()
    end)
  else
    self:HideCopyBox()
    if copiedName then
      self:RemoveQueuedPlayer(copiedName)
    end
    self:RefreshButton()
  end
end

function LGI:AnchorCopyBox()
  local copyFrame = self.copyFrame
  local buttonFrame = self.buttonFrame
  if not copyFrame or not buttonFrame then
    return
  end
  copyFrame:ClearAllPoints()
  copyFrame:SetPoint("LEFT", buttonFrame, "RIGHT", 6, 8)
  copyFrame:Show()

  local right = copyFrame:GetRight()
  local screenWidth = UIParent and UIParent:GetWidth()
  if right and screenWidth and right > screenWidth - 8 then
    copyFrame:ClearAllPoints()
    copyFrame:SetPoint("TOP", buttonFrame, "BOTTOM", 0, -18)
  end
end

function LGI:ShowCopyBox(name)
  name = self:NormalizeInviteName(name or self.selectedName)
  local command = self:BuildInviteCommand(name)
  if not command or not self.copyFrame or not self.copyEdit then
    return
  end

  if self.db and not self.db.shown then
    self.db.shown = true
    self:RefreshButton()
  end

  self.copyBoxName = name
  if self.copyCatcher then
    self.copyCatcher:Show()
  end
  self:AnchorCopyBox()
  self.copyEdit:SetText(command)
  self.copyEdit:SetFocus()
  self.copyEdit:HighlightText()
end

function LGI:CreateCopyBox()
  if self.copyFrame then
    return
  end

  local catcher = CreateFrame("Button", "LazyGuildInviteCopyCatcher", UIParent)
  catcher:SetAllPoints(UIParent)
  catcher:SetFrameStrata("DIALOG")
  catcher:RegisterForClicks("AnyUp")
  catcher:EnableMouse(true)
  catcher:Hide()
  catcher:SetScript("OnClick", function()
    LGI:HideCopyBox()
  end)

  local copyFrame = CreateFrame("Frame", "LazyGuildInviteCopyBox", UIParent, "BackdropTemplate")
  copyFrame:SetSize(COPY_WIDTH, COPY_HEIGHT)
  copyFrame:SetFrameStrata("FULLSCREEN_DIALOG")
  copyFrame:SetClampedToScreen(true)
  copyFrame:EnableMouse(true)
  ApplyCopyBackdrop(copyFrame)
  copyFrame:Hide()

  local edit = CreateFrame("EditBox", "LazyGuildInviteCopyEditBox", copyFrame)
  edit:SetPoint("TOPLEFT", copyFrame, "TOPLEFT", 6, -4)
  edit:SetPoint("BOTTOMRIGHT", copyFrame, "BOTTOMRIGHT", -6, 4)
  edit:SetAutoFocus(false)
  edit:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  edit:SetTextColor(1, 1, 1, 1)
  edit:SetMaxLetters(80)
  edit:EnableMouse(true)
  edit:SetScript("OnEscapePressed", function()
    LGI:HideCopyBox()
  end)
  edit:SetScript("OnEditFocusGained", function(self)
    self:HighlightText()
  end)
  edit:SetScript("OnKeyDown", function(self, key)
    local upper = key and strupper(key) or ""
    local control = IsControlKeyDown and IsControlKeyDown()
    local meta = IsMetaKeyDown and IsMetaKeyDown()
    local isCopy = upper == "C" and (control or meta)
    local isEscape = upper == "ESCAPE"

    -- Combat lockdown requires EditBoxes to propagate unused keys.
    if self.SetPropagateKeyboardInput and InCombatLockdown and InCombatLockdown() then
      self:SetPropagateKeyboardInput(not isEscape)
    end

    if isEscape then
      LGI:HideCopyBox()
      return
    end
    if isCopy then
      LGI:OnCopyBoxCopied()
    end
  end)
  -- Keep the prepared command intact; this box is for copy, not editing.
  edit:SetScript("OnTextChanged", function(self, userInput)
    if not userInput then
      return
    end
    local command = LGI:BuildInviteCommand(LGI.copyBoxName)
    if command and self:GetText() ~= command then
      self:SetText(command)
      self:HighlightText()
    end
  end)

  copyFrame:SetScript("OnHide", function()
    if LGI.copyCatcher then
      LGI.copyCatcher:Hide()
    end
  end)

  self.copyCatcher = catcher
  self.copyFrame = copyFrame
  self.copyEdit = edit
end
