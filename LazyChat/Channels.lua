local _, ns = ...

local CHANNEL_BUTTONS = {
    gen = { needles = { "general" }, label = "General" },
    trade = { needles = { "trade" }, label = "Trade" },
    lfg = { needles = { "lookingforgroup", "lfg" }, label = "LookingForGroup" },
}

ns.channelState = {
    gen = { id = nil, name = nil, disabled = false, joined = false },
    trade = { id = nil, name = nil, disabled = false, joined = false },
    lfg = { id = nil, name = nil, disabled = false, joined = false },
}

local function NormalizeChannelName(name)
    name = ns.SafeString(name)
    if not name then
        return nil
    end
    return strlower(name)
end

local function ChannelBaseName(name)
    local lower = NormalizeChannelName(name)
    if not lower then
        return nil
    end
    local base = string.match(lower, "^([^%-]+)") or lower
    return strtrim(base)
end

local function NameMatches(name, needles)
    local lower = NormalizeChannelName(name)
    local base = ChannelBaseName(name)
    if not lower or not base then
        return false
    end
    for i = 1, #needles do
        local needle = needles[i]
        if lower == needle or base == needle then
            return true
        end
        if needle == "general" or needle == "trade" or needle == "lookingforgroup" then
            if string.find(base, needle, 1, true) == 1 or string.find(lower, needle, 1, true) == 1 then
                return true
            end
        elseif needle == "lfg" then
            if base == "lfg" or string.find(lower, "lookingforgroup", 1, true) then
                return true
            end
        end
    end
    return false
end

local function ReadChannelList()
    local list = {}
    if type(GetChannelList) ~= "function" then
        return list
    end
    local ok, packed = pcall(function()
        return { GetChannelList() }
    end)
    if not ok or type(packed) ~= "table" then
        return list
    end
    for i = 1, #packed, 3 do
        local id, name, disabled = packed[i], packed[i + 1], packed[i + 2]
        if type(id) == "number" and id > 0 then
            list[#list + 1] = {
                id = id,
                name = ns.SafeString(name) or ("Channel " .. id),
                disabled = disabled and true or false,
            }
        end
    end
    return list
end

local function FindJoinedChannel(needles)
    local channels = ReadChannelList()
    for i = 1, #channels do
        local channel = channels[i]
        if NameMatches(channel.name, needles) then
            return channel
        end
    end
    return nil
end

local function LookupIdentifier(identifier)
    if not (C_ChatInfo and C_ChatInfo.GetChannelInfoFromIdentifier) then
        return nil
    end
    local info = ns.SafeCall(C_ChatInfo.GetChannelInfoFromIdentifier, identifier)
    if type(info) ~= "table" then
        return nil
    end
    local localID = tonumber(info.localID)
    if not localID or localID <= 0 then
        return nil
    end
    return {
        id = localID,
        name = ns.SafeString(info.name) or identifier,
        disabled = false,
    }
end

function ns.GetZoneLabel()
    local zone = ns.SafeString(GetRealZoneText and GetRealZoneText())
        or ns.SafeString(GetZoneText and GetZoneText())
        or ns.SafeString(GetMinimapZoneText and GetMinimapZoneText())
    return zone or "Unknown zone"
end

function ns.RefreshChannels()
    for key, spec in pairs(CHANNEL_BUTTONS) do
        local found = FindJoinedChannel(spec.needles)
        if not found and key == "gen" and C_ChatInfo and C_ChatInfo.GetGeneralChannelLocalID then
            local localID = ns.SafeCall(C_ChatInfo.GetGeneralChannelLocalID)
            if type(localID) == "number" and localID > 0 then
                local name = spec.label
                if GetChannelName then
                    local _, channelName = ns.SafeCall(GetChannelName, localID)
                    name = ns.SafeString(channelName) or name
                end
                found = { id = localID, name = name, disabled = false }
            end
        end
        if not found then
            found = LookupIdentifier(spec.label)
        end
        local state = ns.channelState[key]
        if found then
            state.id = found.id
            state.name = found.name
            state.disabled = found.disabled and true or false
            state.joined = true
        else
            state.id = nil
            state.name = spec.label
            state.disabled = false
            state.joined = false
        end
    end
end

function ns.GetChannelState(key)
    return ns.channelState[key]
end

function ns.IsInHomeParty()
    if IsInRaid and IsInRaid() then
        return false
    end
    if LE_PARTY_CATEGORY_HOME and IsInGroup then
        return IsInGroup(LE_PARTY_CATEGORY_HOME) and true or false
    end
    if IsInGroup then
        return IsInGroup() and true or false
    end
    return false
end

function ns.IsInHomeRaid()
    if LE_PARTY_CATEGORY_HOME and IsInRaid then
        return IsInRaid(LE_PARTY_CATEGORY_HOME) and true or false
    end
    if IsInRaid then
        return IsInRaid() and true or false
    end
    return false
end

function ns.IsInInstanceGroup()
    if LE_PARTY_CATEGORY_INSTANCE and IsInGroup then
        return IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and true or false
    end
    return false
end

function ns.GetRaidChatType()
    if ns.IsInHomeRaid() then
        return "RAID"
    end
    if ns.IsInInstanceGroup() then
        return "INSTANCE_CHAT"
    end
    return "RAID"
end

function ns.IsInGuild()
    if IsInGuild then
        return IsInGuild() and true or false
    end
    return false
end

function ns.CanSpeakInGuild()
    if not ns.IsInGuild() then
        return false
    end
    if C_GuildInfo and C_GuildInfo.CanSpeakInGuildChat then
        local canSpeak = ns.SafeCall(C_GuildInfo.CanSpeakInGuildChat)
        if canSpeak ~= nil then
            return canSpeak and true or false
        end
    end
    return true
end

function ns.CanSpeakInOfficerChat()
    if not ns.IsInGuild() then
        return false
    end
    if C_GuildInfo and type(C_GuildInfo.CanSpeakInOfficerChat) == "function" then
        local canSpeak = ns.SafeCall(C_GuildInfo.CanSpeakInOfficerChat)
        if canSpeak ~= nil then
            return canSpeak and true or false
        end
    end
    if C_GuildInfo and C_GuildInfo.GetGuildRankOrder and C_GuildInfo.GuildControlGetRankFlags and UnitGUID then
        local guid = ns.SafeCall(UnitGUID, "player")
        if guid and not ns.IsSecret(guid) then
            local rankOrder = ns.SafeCall(C_GuildInfo.GetGuildRankOrder, guid)
            if type(rankOrder) == "number" and rankOrder > 0 then
                local permissions = ns.SafeCall(C_GuildInfo.GuildControlGetRankFlags, rankOrder)
                if type(permissions) == "table" then
                    local speak = permissions[4]
                    if speak == nil then
                        speak = permissions.officerchat_speak
                    end
                    if speak ~= nil then
                        return speak and true or false
                    end
                end
            end
        end
    end
    if C_GuildInfo and C_GuildInfo.IsGuildOfficer then
        return ns.SafeCall(C_GuildInfo.IsGuildOfficer) and true or false
    end
    return false
end

function ns.ShouldShowOfficerButton()
    local db = LazyChatDB
    if db and db.showOfficer then
        return db.buttons and db.buttons.officer ~= false
    end
    return ns.CanSpeakInOfficerChat() and (not db or not db.buttons or db.buttons.officer ~= false)
end

function ns.GetLastWhisperTarget()
    local getter
    if ChatFrameUtil and ChatFrameUtil.GetLastTellTarget then
        getter = ChatFrameUtil.GetLastTellTarget
    elseif ChatEdit_GetLastTellTarget then
        getter = ChatEdit_GetLastTellTarget
    end
    if not getter then
        return nil, nil
    end
    local target, chatType = ns.SafeCall(getter)
    target = ns.SafeString(target)
    if not target then
        return nil, nil
    end
    return target, chatType or "WHISPER"
end

function ns.GetButtonAvailability(buttonId)
    if buttonId == "say" or buttonId == "yell" then
        return true, nil
    end
    if buttonId == "gen" then
        local state = ns.channelState.gen
        if state.joined and state.id and not state.disabled then
            return true, nil
        end
        return false, "General channel is not available yet."
    end
    if buttonId == "trade" then
        local state = ns.channelState.trade
        if state.joined and state.id and not state.disabled then
            return true, nil
        end
        if state.joined and state.disabled then
            return false, "Trade is unavailable outside a city."
        end
        return false, "You are not in the Trade channel."
    end
    if buttonId == "lfg" then
        local state = ns.channelState.lfg
        if state.joined and state.id and not state.disabled then
            return true, nil
        end
        return false, "You are not in LookingForGroup."
    end
    if buttonId == "party" then
        if ns.IsInHomeParty() then
            return true, nil
        end
        if ns.IsInInstanceGroup() then
            return false, "You are in an instance group. Use Raid/Instance chat."
        end
        return false, "You are not in a party."
    end
    if buttonId == "raid" then
        if ns.IsInHomeRaid() or ns.IsInInstanceGroup() then
            return true, nil
        end
        return false, "You are not in a raid or instance group."
    end
    if buttonId == "guild" then
        if ns.CanSpeakInGuild() then
            return true, nil
        end
        if ns.IsInGuild() then
            return false, "You cannot speak in guild chat."
        end
        return false, "You are not in a guild."
    end
    if buttonId == "reply" then
        local target = ns.GetLastWhisperTarget()
        if target then
            return true, nil
        end
        return false, "No one has whispered you yet."
    end
    if buttonId == "officer" then
        if ns.CanSpeakInOfficerChat() then
            return true, nil
        end
        if ns.IsInGuild() then
            return false, "You cannot speak in officer chat."
        end
        return false, "You are not in a guild."
    end
    return false, "That chat channel is unavailable."
end
