-- LazyGuildInvite core: saved settings, helpers, slash commands, and startup.
local ADDON_NAME = ...
local LGI = {}
_G.LazyGuildInvite = LGI

LGI.ADDON_NAME = ADDON_NAME
LGI.VERSION = "0.1.0"
LGI.PREFIX = "|cffcc1f1fLazyGuildInvite|r"
LGI.EMPTY_LABEL = "Click a name..."

local defaults = {
  shown = true,
  locked = false,
  autoHide = false,
  point = "CENTER",
  relativePoint = "CENTER",
  xOfs = 0,
  yOfs = 140,
}

local function CopyDefaults(src, dst)
  if type(dst) ~= "table" then
    dst = {}
  end
  for key, value in pairs(src) do
    if dst[key] == nil then
      dst[key] = value
    end
  end
  return dst
end

function LGI:Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage(self.PREFIX .. ": " .. tostring(msg))
end

function LGI:IsSecret(value)
  return issecretvalue and issecretvalue(value)
end

function LGI:SafeString(value)
  if value == nil or self:IsSecret(value) then
    return nil
  end
  if type(value) ~= "string" then
    return nil
  end
  value = strtrim(value)
  if value == "" then
    return nil
  end
  return value
end

function LGI:IsForeverClient()
  if WOW_PROJECT_CAMELOT and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT then
    return true
  end
  local tocVersion = select(4, GetBuildInfo())
  tocVersion = tonumber(tocVersion)
  return tocVersion ~= nil and tocVersion >= 16000 and tocVersion < 20000
end

function LGI:GetDB()
  return LazyGuildInviteDB
end

function LGI:InitDB()
  LazyGuildInviteDB = CopyDefaults(defaults, LazyGuildInviteDB)
  self.db = LazyGuildInviteDB
end

function LGI:CanInvite()
  if not IsInGuild or not IsInGuild() then
    return false, "You are not in a guild."
  end
  if CanGuildInvite and not CanGuildInvite() then
    return false, "You do not have permission to invite players to the guild."
  end
  return true
end

function LGI:ShouldAutoHide()
  if not self.db or not self.db.autoHide then
    return false
  end
  local allowed = self:CanInvite()
  return not allowed
end

function LGI:PrintHelp()
  self:Print("commands:")
  self:Print("/lgi  — show or hide the Invite button")
  self:Print("/lgi <name>  — invite that player to your guild")
  self:Print("/lgi lock  — lock or unlock dragging")
  self:Print("/lgi reset  — move the button back to the center of the screen")
  self:Print("/lgi autohide  — toggle auto-hide when you cannot invite")
  self:Print("/lgi help  — show this help")
  self:Print("Left-click a name in chat, or target a friendly player, then click Invite.")
end

function LGI:HandleSlash(msg)
  msg = self:SafeString(msg or "") or ""
  local command, rest = msg:match("^(%S+)%s*(.-)$")
  if not command then
    self:ToggleShown()
    return
  end

  local lowered = strlower(command)
  if lowered == "help" or lowered == "?" then
    self:PrintHelp()
  elseif lowered == "lock" then
    self:ToggleLock()
  elseif lowered == "reset" then
    self:ResetPosition()
  elseif lowered == "autohide" then
    self.db.autoHide = not self.db.autoHide
    self:Print("Auto-hide is now " .. (self.db.autoHide and "on" or "off") .. ".")
    self:RefreshButton()
  elseif lowered == "show" then
    self.db.shown = true
    self:RefreshButton()
  elseif lowered == "hide" then
    self.db.shown = false
    self:RefreshButton()
  else
    local name = msg
    if rest and rest ~= "" then
      name = command .. " " .. rest
    end
    self:InvitePlayer(name)
  end
end

function LGI:RegisterSlash()
  SLASH_LAZYGUILDINVITE1 = "/lgi"
  SLASH_LAZYGUILDINVITE2 = "/lazyguild"
  SLASH_LAZYGUILDINVITE3 = "/ginv"
  SlashCmdList.LAZYGUILDINVITE = function(msg)
    LGI:HandleSlash(msg)
  end
end

function LGI:OnEvent(event, ...)
  if event == "ADDON_LOADED" then
    local loaded = ...
    if loaded ~= ADDON_NAME then
      return
    end
    self:InitDB()
    self:RegisterSlash()
    self:CreateButton()
    self:RegisterHooks()
    self:RegisterMenus()
    self.eventFrame:UnregisterEvent("ADDON_LOADED")
  elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
    self:RefreshButton()
  elseif event == "PLAYER_TARGET_CHANGED" then
    self:CaptureTarget()
  elseif event == "PLAYER_GUILD_UPDATE" or event == "GUILD_RANKS_UPDATE" or event == "GUILD_RANKS_UPDATE_ACTIVE_PLAYER" then
    self:RefreshButton()
  end
end

function LGI:Start()
  local frame = CreateFrame("Frame")
  self.eventFrame = frame
  frame:RegisterEvent("ADDON_LOADED")
  frame:RegisterEvent("PLAYER_LOGIN")
  frame:RegisterEvent("PLAYER_ENTERING_WORLD")
  frame:RegisterEvent("PLAYER_TARGET_CHANGED")
  frame:RegisterEvent("PLAYER_GUILD_UPDATE")
  frame:RegisterEvent("GUILD_RANKS_UPDATE")
  pcall(frame.RegisterEvent, frame, "GUILD_RANKS_UPDATE_ACTIVE_PLAYER")
  frame:SetScript("OnEvent", function(_, event, ...)
    LGI:OnEvent(event, ...)
  end)
end

LGI:Start()
