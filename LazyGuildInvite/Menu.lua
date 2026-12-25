-- Add "Invite to Guild" to Mainline player right-click menus.
local LGI = _G.LazyGuildInvite

local MENU_TAGS = {
  "MENU_UNIT_PLAYER",
  "MENU_UNIT_FRIEND",
  "MENU_UNIT_PARTY",
  "MENU_UNIT_RAID_PLAYER",
  "MENU_UNIT_TARGET",
  "MENU_UNIT_CHAT_ROSTER",
}

local EXCLUDED_TAGS = {
  MENU_UNIT_OTHERPET = true,
  MENU_UNIT_SELF = true,
  MENU_UNIT_PET = true,
}

function LGI:NameFromMenuContext(contextData)
  if type(contextData) ~= "table" then
    return nil, nil
  end

  local unit = contextData.unit
  if unit and not self:IsSecret(unit) and UnitExists and UnitExists(unit) then
    if UnitIsPlayer and UnitIsPlayer(unit) then
      return self:GetUnitFullName(unit), unit
    end
  end

  local name = self:SafeString(contextData.name)
  local surname = self:SafeString(contextData.surname)
  if name and surname and not name:find(surname, 1, true) then
    name = self:JoinName(name, surname)
  end
  return self:NormalizeInviteName(name), unit
end

function LGI:ShouldShowMenuInvite(contextData)
  local allowed = self:CanInvite()
  if not allowed then
    return false
  end

  local name, unit = self:NameFromMenuContext(contextData)
  if not name then
    return false
  end
  if unit and UnitIsUnit and UnitIsUnit(unit, "player") then
    return false
  end
  if self:IsSelfName(name) then
    return false
  end
  if self:IsAlreadyInMyGuild(name, unit) then
    return false
  end
  return true, name, unit
end

function LGI:AddInviteMenuButton(rootDescription, contextData)
  local show, name, unit = self:ShouldShowMenuInvite(contextData)
  if not show then
    return
  end

  rootDescription:CreateDivider()
  rootDescription:CreateButton("Invite to Guild", function()
    LGI:SetSelectedName(name, unit)
    LGI:InvitePlayer(name)
  end)
end

function LGI:RegisterMenus()
  if self.menusRegistered then
    return
  end
  if not Menu or type(Menu.ModifyMenu) ~= "function" then
    return
  end
  self.menusRegistered = true

  for i = 1, #MENU_TAGS do
    local tag = MENU_TAGS[i]
    if not EXCLUDED_TAGS[tag] then
      Menu.ModifyMenu(tag, function(_, rootDescription, contextData)
        LGI:AddInviteMenuButton(rootDescription, contextData)
      end)
    end
  end
end
