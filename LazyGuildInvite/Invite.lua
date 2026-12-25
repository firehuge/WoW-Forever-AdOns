-- Name capture, guild inspection, and Forever-safe Copy Box invite flow.
-- This addon never sends guild invites. It only prepares /ginvite text for the player to paste.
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

function LGI:StripRealm(name)
  name = self:SafeString(name)
  if not name then
    return nil
  end
  -- Realm suffixes use a hyphen. Two-word Forever names use a space and must stay intact.
  local withoutRealm = name:match("^(.+)%-.+$")
  withoutRealm = self:SafeString(withoutRealm)
  if withoutRealm then
    return withoutRealm
  end
  return name
end

function LGI:NormalizeInviteName(name)
  name = self:SafeString(name)
  if not name then
    return nil
  end
  name = self:StripRealm(name)
  if Ambiguate and not self:IsForeverClient() then
    local short = Ambiguate(name, "none")
    short = self:SafeString(short)
    if short then
      name = short
    end
  end
  return name
end

function LGI:GetTargetGuildName()
  if not UnitExists or not UnitExists("target") then
    return nil
  end
  if not UnitIsPlayer or not UnitIsPlayer("target") then
    return nil
  end
  if not GetGuildInfo then
    return nil
  end
  local guildName = GetGuildInfo("target")
  return self:SafeString(guildName)
end

function LGI:GetSelectedGuildName()
  local selected = self.selectedName
  if not selected then
    return nil
  end

  if UnitExists and UnitExists("target") and UnitIsPlayer and UnitIsPlayer("target") then
    local targetName = self:GetUnitFullName("target")
    if self:NamesMatch(targetName, selected) then
      return self:GetTargetGuildName()
    end
  end

  local unit = self.selectedUnit
  if unit and not self:IsSecret(unit) and UnitExists and UnitExists(unit) and GetGuildInfo then
    local unitName = self:GetUnitFullName(unit)
    if self:NamesMatch(unitName, selected) then
      return self:SafeString(GetGuildInfo(unit))
    end
  end
  return nil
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

  local selectedGuild = self:GetSelectedGuildName()
  if selectedGuild and selectedGuild == myGuild and self:NamesMatch(name, self.selectedName) then
    return true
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

function LGI:SetSelectedName(name, unit)
  name = self:NormalizeInviteName(name)
  if not name then
    return false
  end
  if self:IsSelfName(name) then
    return false
  end
  self.selectedName = name
  self.selectedUnit = unit
  self:RefreshButton()
  return true
end

function LGI:ClearSelectedName()
  self.selectedName = nil
  self.selectedUnit = nil
  self.selectedGuildName = nil
  self:HideCopyBox()
  self:RefreshButton()
end

function LGI:GetSelectedName()
  return self.selectedName
end

function LGI:BuildInviteCommand(name)
  name = self:NormalizeInviteName(name or self.selectedName)
  if not name then
    return nil
  end
  return "/ginvite " .. name
end

function LGI:SelectPlayerAndOpenCopyBox(name, unit)
  if not self:SetSelectedName(name, unit) then
    self:Print("Click a player name in chat or target a friendly player first.")
    return false
  end
  return self:OpenInviteCopyBox(self.selectedName)
end

function LGI:OpenInviteCopyBox(name)
  name = self:NormalizeInviteName(name or self.selectedName)
  if not name then
    self:CaptureTarget()
    name = self.selectedName
  end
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

  local guildName = self:GetSelectedGuildName()
  if guildName then
    self:Print(name .. " is already in <" .. guildName .. ">.")
  end

  self:SetSelectedName(name, self.selectedUnit)
  self:ShowCopyBox(name)
  return true
end
