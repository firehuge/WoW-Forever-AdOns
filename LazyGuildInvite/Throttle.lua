-- Rolling 60-second counter for copied /ginvite commands.
-- WoW Forever caps outgoing guild invites at 10 per minute.
local LGI = _G.LazyGuildInvite

function LGI:PruneCopyTimes()
  self.copyTimes = self.copyTimes or {}
  local now = GetTime and GetTime() or 0
  local kept = {}
  for i = 1, #self.copyTimes do
    local stamp = self.copyTimes[i]
    if type(stamp) == "number" and (now - stamp) < (self.INVITE_WINDOW or 60) then
      kept[#kept + 1] = stamp
    end
  end
  self.copyTimes = kept
end

function LGI:GetCopyCount()
  self:PruneCopyTimes()
  return #self.copyTimes
end

function LGI:RecordInviteCopy()
  self.copyTimes = self.copyTimes or {}
  self:PruneCopyTimes()
  self.copyTimes[#self.copyTimes + 1] = GetTime and GetTime() or 0
  self:RefreshThrottleBadge()
end

function LGI:GetThrottleColor(count)
  count = count or self:GetCopyCount()
  local limit = self.INVITE_LIMIT or 10
  if count >= limit then
    return 1, 0.25, 0.25
  end
  if count >= 8 then
    return 1, 0.72, 0.22
  end
  return 0.72, 0.72, 0.72
end

function LGI:RefreshThrottleBadge()
  local label = self.throttleLabel
  if not label then
    return
  end
  local count = self:GetCopyCount()
  local limit = self.INVITE_LIMIT or 10
  label:SetText(tostring(count) .. "/" .. tostring(limit) .. " min")
  label:SetTextColor(self:GetThrottleColor(count))
end

function LGI:StartThrottleTicker()
  if self.throttleTicker then
    return
  end
  if C_Timer and C_Timer.NewTicker then
    self.throttleTicker = C_Timer.NewTicker(1, function()
      LGI:RefreshThrottleBadge()
    end)
  end
end
