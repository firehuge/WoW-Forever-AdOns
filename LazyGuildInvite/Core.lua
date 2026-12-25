-- LazyGuildInvite core: saved settings, helpers, slash commands, and startup.
local ADDON_NAME = ...
local LGI = {}
_G.LazyGuildInvite = LGI

LGI.ADDON_NAME = ADDON_NAME
LGI.VERSION = "0.2.0"
LGI.PREFIX = "|cffcc1f1fLazyGuildInvite|r"
LGI.EMPTY_LABEL = "No target"
LGI.INVITE_LIMIT = 10
LGI.INVITE_WINDOW = 60
LGI.COPIED_HINT = "Copied! Enter → Ctrl+V → Enter"

BINDING_HEADER_LAZYGUILDINVITE = "LazyGuildInvite"
BINDING_NAME_LAZYGUILDINVITE_COPYBOX = "Open Invite Copy Box"

local defaults = {
  shown = true,
  locked = false,
  autoHide = false,
  queueEnabled = true,
  minimap = true,
  minimapAngle = 150,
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
  if LazyGuildInviteDB.queueEnabled == nil then
    LazyGuildInviteDB.queueEnabled = true
  end
  self.db = LazyGuildInviteDB
  self.copyTimes = self.copyTimes or {}
  self.whisperQueue = self.whisperQueue or {}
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

function LGI:IsQueueEnabled()
  return self.db and self.db.queueEnabled ~= false
end

function LGI:PrintHelp()
  self:Print("commands:")
  self:Print("/lgi  — show or hide the Invite button")
  self:Print("/lgi <name>  — select that player and open the Copy Box")
  self:Print("/lgi reset  — move the button back to the center of the screen")
  self:Print("/lgi queue  — toggle the passive Whisper Queue")
  self:Print("/lgi lock  — lock or unlock dragging")
  self:Print("/lgi autohide  — toggle auto-hide when you cannot invite")
  self:Print("/lgi minimap  — show or hide the minimap button")
  self:Print("/lgi minimap reset  — restore the default minimap rim position")
  self:Print("/lgi help  — show this help")
  self:Print("Click a player, click Invite, then Ctrl+C → Enter → Ctrl+V → Enter.")
  self:Print("WoW Forever blocks addon guild invites. LazyGuildInvite never sends them.")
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
  elseif lowered == "queue" then
    self:ToggleQueue()
  elseif lowered == "autohide" then
    self.db.autoHide = not self.db.autoHide
    self:Print("Auto-hide is now " .. (self.db.autoHide and "on" or "off") .. ".")
    self:RefreshButton()
  elseif lowered == "minimap" then
    self:HandleMinimapCommand(rest)
  elseif lowered == "show" then
    self.db.shown = true
    self:RefreshButton()
  elseif lowered == "hide" then
    self.db.shown = false
    self:HideCopyBox()
    self:RefreshButton()
  else
    local name = msg
    if rest and rest ~= "" then
      name = command .. " " .. rest
    end
    self:SelectPlayerAndOpenCopyBox(name)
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
    self:CreateCopyBox()
    self:CreateQueueList()
    self:RegisterHooks()
    self:RegisterMenus()
    self:StartThrottleTicker()
    if self.UpdateMinimap then
      self:UpdateMinimap()
    end
    self.eventFrame:UnregisterEvent("ADDON_LOADED")
  elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
    self:RefreshButton()
  elseif event == "PLAYER_TARGET_CHANGED" then
    self:CaptureTarget()
  elseif event == "CHAT_MSG_WHISPER" then
    local text, sender = ...
    self:HandleWhisper(text, sender)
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
  frame:RegisterEvent("CHAT_MSG_WHISPER")
  frame:RegisterEvent("PLAYER_GUILD_UPDATE")
  frame:RegisterEvent("GUILD_RANKS_UPDATE")
  pcall(frame.RegisterEvent, frame, "GUILD_RANKS_UPDATE_ACTIVE_PLAYER")
  frame:SetScript("OnEvent", function(_, event, ...)
    LGI:OnEvent(event, ...)
  end)
end

function LazyGuildInvite_OpenCopyBox()
  local addon = _G.LazyGuildInvite
  if addon then
    addon:OpenInviteCopyBox()
  end
end

LGI:Start()
