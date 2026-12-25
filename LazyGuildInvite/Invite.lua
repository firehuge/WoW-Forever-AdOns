-- Name capture and guild invite helpers.
local LGI = _G.LazyGuildInvite

local function SurnameSeparator()
  if Constants and Constants.CharacterNameSeparatorConsts and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR then
    return Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR
  end
  return " "
end

function LGI:JoinName(firstName, surname)
  firstName = self:SafeString(firstName)
  surname = self:SafeString(surname)
  if not firstName then
    return nil
  end
  if surname then
    return firstName .. SurnameSeparator() .. surname
  end
  return firstName
end

function LGI:GetUnitFullName(unit)
  if not unit or not UnitExists or not UnitExists(unit) then
    return nil
  end
  if UnitIsPlayer and not UnitIsPlayer(unit) then
    return nil
  end

  if NameUtil and NameUtil.GetUnmodifiedUnitFullName then
    local fullName = NameUtil.GetUnmodifiedUnitFullName(unit)
    fullName = self:SafeString(fullName)
    if fullName then
      return fullName
    end
  end

  local name, surname
  if UnitNameUnmodified then
    name, surname = UnitNameUnmodified(unit)
  else
    name, surname = UnitName(unit)
  end
  return self:JoinName(name, surname)
end

function LGI:GetPlayerFullName()
  return self:GetUnitFullName("player")
end

function LGI:NamesMatch(a, b)
  a = self:SafeString(a)
  b = self:SafeString(b)
  if not a or not b then
    return false
  end
  return strlower(a) == strlower(b)
end

function LGI:IsSelfName(name)
  name = self:SafeString(name)
  if not name then
    return false
  end
  local myName = self:GetPlayerFullName()
  if self:NamesMatch(name, myName) then
    return true
  end
  local firstName = UnitName("player")
  firstName = self:SafeString(firstName)
  if firstName and self:NamesMatch(name, firstName) then
    -- First-name-only matches are treated as self only when the local player has no surname.
    local _, surname = UnitName("player")
    if not self:SafeString(surname) then
      return true
    end
  end
  return false
end

function LGI:IsAlreadyInMyGuild(name, unit)
  local myGuild = GetGuildInfo and GetGuildInfo("player")
  myGuild = self:SafeString(myGuild)
  if not myGuild then
    return false
  end

  if unit and UnitExists and UnitExists(unit) and GetGuildInfo then
    local theirGuild = GetGuildInfo(unit)
    theirGuild = self:SafeString(theirGuild)
    if theirGuild and theirGuild == myGuild then
      return true
    end
  end

  name = self:SafeString(name)
  if name and C_GuildInfo and C_GuildInfo.MemberExistsByName then
    local ok, exists = pcall(C_GuildInfo.MemberExistsByName, name)
    if ok and exists then
      return true
    end
  end
  return false
end

function LGI:NormalizeInviteName(name)
  name = self:SafeString(name)
  if not name then
    return nil
  end
  -- Chat links and slash input may include a realm suffix on non-Forever clients.
  if Ambiguate and not self:IsForeverClient() then
    local short = Ambiguate(name, "none")
    short = self:SafeString(short)
    if short then
      name = short
    end
  end
  return name
end

function LGI:SetSelectedName(name, unit)
  name = self:NormalizeInviteName(name)
  if not name then
    return
  end
  if self:IsSelfName(name) then
    return
  end
  self.selectedName = name
  self.selectedUnit = unit
  self:RefreshButton()
end

function LGI:ClearSelectedName()
  self.selectedName = nil
  self.selectedUnit = nil
  self:RefreshButton()
end

function LGI:GetSelectedName()
  return self.selectedName
end

function LGI:SendGuildInvite(name)
  -- Prefer the modern C_GuildInfo API, with the legacy global as a fallback.
  local inviteFn = (C_GuildInfo and C_GuildInfo.Invite) or GuildInvite
  if not inviteFn then
    return false, "Guild invite API is unavailable."
  end

  -- Forever 1.60.1 forbids C_GuildInfo.Invite / GuildInvite from addon code.
  -- Calling either raises ADDON_ACTION_FORBIDDEN, and pcall does not suppress it.
  if self:IsForeverClient() then
    return false, "WoW Forever blocks addon guild invites. Type /ginvite " .. name .. " in chat."
  end

  local ok, err = pcall(inviteFn, name)
  if not ok then
    return false, "Invite failed: " .. tostring(err)
  end
  return true
end

function LGI:InvitePlayer(name)
  name = self:NormalizeInviteName(name or self.selectedName)
  if not name then
    self:Print("Click a player name in chat or target a friendly player first.")
    return false
  end
  if self:IsSelfName(name) then
    self:Print("You cannot invite yourself.")
    return false
  end

  local allowed, reason = self:CanInvite()
  if not allowed then
    self:Print(reason)
    return false
  end

  if self:IsAlreadyInMyGuild(name, self.selectedUnit) then
    self:Print(name .. " is already in your guild.")
    return false
  end

  local sent, err = self:SendGuildInvite(name)
  if not sent then
    self:Print(err)
    return false
  end

  self:Print("Invited " .. name .. " to the guild.")
  return true
end
