-- Capture player names from chat hyperlinks and world targeting without
-- replacing Blizzard's whisper / link behavior.
local LGI = _G.LazyGuildInvite

local function ExtractLinkPayload(link)
  if type(link) ~= "string" then
    return nil
  end
  local payload = link:match("|H([^|]+)|h")
  return payload or link
end

function LGI:ParsePlayerLink(link)
  if self:IsSecret(link) then
    return nil
  end
  local payload = ExtractLinkPayload(link)
  payload = self:SafeString(payload)
  if not payload then
    return nil
  end

  local linkType, rest = payload:match("^([^:]+):?(.*)$")
  if not linkType then
    return nil
  end
  linkType = strlower(linkType)
  if linkType ~= "player" and linkType ~= "playergm" then
    return nil
  end

  local name = rest:match("^([^:]+)")
  return self:NormalizeInviteName(name)
end

function LGI:CapturePlayerLink(link, button)
  -- Shift-click inserts the name into chat; still select the player.
  -- Left-click (whisper) and right-click (menu) both select the name.
  if button and button ~= "LeftButton" and button ~= "RightButton" then
    return
  end
  local name = self:ParsePlayerLink(link)
  if name then
    self:SetSelectedName(name)
  end
end

function LGI:CaptureTarget()
  if not UnitExists or not UnitExists("target") then
    return
  end
  if not UnitIsPlayer or not UnitIsPlayer("target") then
    return
  end
  if UnitIsUnit and UnitIsUnit("target", "player") then
    return
  end
  if UnitIsFriend and not UnitIsFriend("player", "target") then
    return
  end

  local name = self:GetUnitFullName("target")
  if name then
    self:SetSelectedName(name, "target")
  end
end

function LGI:RegisterHooks()
  if self.hooksRegistered then
    return
  end
  self.hooksRegistered = true

  if type(SetItemRef) == "function" then
    hooksecurefunc("SetItemRef", function(link, text, button)
      LGI:CapturePlayerLink(link, button)
    end)
  end

  if type(ChatFrame_OnHyperlinkShow) == "function" then
    hooksecurefunc("ChatFrame_OnHyperlinkShow", function(_, link, text, button)
      LGI:CapturePlayerLink(link, button)
    end)
  end

  -- Forever / Mainline chat frames fire this EventRegistry callback, then SetItemRef.
  if EventRegistry and EventRegistry.RegisterCallback then
    pcall(EventRegistry.RegisterCallback, EventRegistry, "ChatFrame.OnHyperlinkClick", function(_, chatFrame, link, text, button)
      LGI:CapturePlayerLink(link, button)
    end, self)
  end
end
