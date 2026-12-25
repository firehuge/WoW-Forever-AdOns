-- Passive Whisper Queue. Listens for invite trigger phrases and never replies.
local LGI = _G.LazyGuildInvite

local TRIGGER_WORDS = {
  inv = true,
  ginv = true,
  ginvite = true,
  guild = true,
}

local QUEUE_ROW_HEIGHT = 16
local QUEUE_MAX_VISIBLE = 6
local QUEUE_WIDTH = 148

local function NormalizeWhisperText(message)
  message = strlower(message)
  message = message:gsub("[^%w%s]", " ")
  message = strtrim(message)
  message = message:gsub("%s+", " ")
  return message
end

function LGI:IsInviteWhisper(message)
  message = self:SafeString(message)
  if not message then
    return false
  end
  local normalized = NormalizeWhisperText(message)
  if normalized == "" then
    return false
  end
  local padded = " " .. normalized .. " "
  if padded:find(" guild invite ", 1, true) then
    return true
  end
  for word in normalized:gmatch("%S+") do
    if TRIGGER_WORDS[word] then
      return true
    end
  end
  return false
end

function LGI:GetQueueCount()
  return self.whisperQueue and #self.whisperQueue or 0
end

function LGI:FindQueuedIndex(name)
  name = self:NormalizeInviteName(name)
  if not name or not self.whisperQueue then
    return nil
  end
  for i = 1, #self.whisperQueue do
    if self:NamesMatch(self.whisperQueue[i], name) then
      return i
    end
  end
  return nil
end

function LGI:RemoveQueuedPlayer(name)
  local index = self:FindQueuedIndex(name)
  if not index then
    return
  end
  table.remove(self.whisperQueue, index)
  self:RefreshQueueUI()
  self:RefreshButton()
end

function LGI:EnqueueWhisper(name)
  name = self:NormalizeInviteName(name)
  if not name or self:IsSelfName(name) then
    return
  end
  if self:FindQueuedIndex(name) then
    return
  end
  self.whisperQueue = self.whisperQueue or {}
  self.whisperQueue[#self.whisperQueue + 1] = name
  self:RefreshQueueUI()
  self:RefreshButton()
end

function LGI:HandleWhisper(text, sender)
  if not self:IsQueueEnabled() then
    return
  end
  if not self:IsInviteWhisper(text) then
    return
  end
  self:EnqueueWhisper(sender)
end

function LGI:ToggleQueue()
  if not self.db then
    return
  end
  self.db.queueEnabled = not self:IsQueueEnabled()
  if not self.db.queueEnabled then
    self.whisperQueue = {}
    self.queueListShown = false
  end
  self:Print("Whisper Queue is now " .. (self.db.queueEnabled and "on" or "off") .. ".")
  self:RefreshQueueUI()
  self:RefreshButton()
end

function LGI:ToggleQueueList()
  if not self:IsQueueEnabled() or self:GetQueueCount() == 0 then
    self.queueListShown = false
    self:RefreshQueueUI()
    return
  end
  self.queueListShown = not self.queueListShown
  self:RefreshQueueUI()
end

function LGI:SelectQueuedPlayer(name)
  name = self:NormalizeInviteName(name)
  if not name then
    return
  end
  self.pendingQueueName = name
  self:SetSelectedName(name)
  self:OpenInviteCopyBox(name)
end

function LGI:RefreshQueueBadge()
  local badge = self.queueBadge
  if not badge then
    return
  end
  local count = self:GetQueueCount()
  if self:IsQueueEnabled() and count > 0 then
    badge:SetText("Q: " .. tostring(count))
    badge:Show()
    if self.queueHit then
      self.queueHit:Show()
    end
  else
    badge:Hide()
    if self.queueHit then
      self.queueHit:Hide()
    end
  end
end

function LGI:RefreshQueueUI()
  self:RefreshQueueBadge()
  local list = self.queueList
  if not list then
    return
  end

  local count = self:GetQueueCount()
  if not self:IsQueueEnabled() or count == 0 or not self.queueListShown then
    list:Hide()
    return
  end

  local visible = math.min(count, QUEUE_MAX_VISIBLE)
  list:SetHeight(8 + visible * QUEUE_ROW_HEIGHT)
  for i = 1, QUEUE_MAX_VISIBLE do
    local row = self.queueRows[i]
    local name = self.whisperQueue[i]
    if row then
      if name and i <= visible then
        row.name = name
        row.label:SetText(name)
        row:Show()
      else
        row.name = nil
        row:Hide()
      end
    end
  end
  list:Show()
end

function LGI:CreateQueueList()
  if self.queueList or not self.buttonFrame then
    return
  end

  local list = CreateFrame("Frame", "LazyGuildInviteQueueList", self.buttonFrame, "BackdropTemplate")
  list:SetWidth(QUEUE_WIDTH)
  list:SetPoint("TOP", self.buttonFrame, "BOTTOM", 0, -2)
  list:SetFrameStrata("MEDIUM")
  if list.SetBackdrop then
    list:SetBackdrop({
      bgFile = "Interface\\Buttons\\WHITE8X8",
      edgeFile = "Interface\\Buttons\\WHITE8X8",
      tile = false,
      edgeSize = 1,
      insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    list:SetBackdropColor(0.05, 0.05, 0.05, 0.92)
    list:SetBackdropBorderColor(0.35, 0.12, 0.12, 1)
  end
  list:Hide()

  self.queueRows = {}
  for i = 1, QUEUE_MAX_VISIBLE do
    local row = CreateFrame("Button", nil, list)
    row:SetHeight(QUEUE_ROW_HEIGHT)
    row:SetPoint("TOPLEFT", list, "TOPLEFT", 4, -4 - (i - 1) * QUEUE_ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", list, "TOPRIGHT", -4, -4 - (i - 1) * QUEUE_ROW_HEIGHT)
    row:RegisterForClicks("LeftButtonUp")
    local label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("LEFT", row, "LEFT", 2, 0)
    label:SetPoint("RIGHT", row, "RIGHT", -2, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetTextColor(1, 0.92, 0.55, 1)
    row.label = label
    row:SetScript("OnEnter", function(self)
      self.label:SetTextColor(1, 1, 1, 1)
    end)
    row:SetScript("OnLeave", function(self)
      self.label:SetTextColor(1, 0.92, 0.55, 1)
    end)
    row:SetScript("OnClick", function(self)
      if self.name then
        LGI:SelectQueuedPlayer(self.name)
      end
    end)
    row:Hide()
    self.queueRows[i] = row
  end

  self.queueList = list
  self.queueListShown = false
end
