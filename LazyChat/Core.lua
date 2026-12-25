local ADDON_NAME, ns = ...

LazyChat = ns
ns.ADDON_NAME = ADDON_NAME
ns.VERSION = "0.1.0"
ns.PREFIX = "|cff7ec8e3LazyChat|r"

local eventFrame = CreateFrame("Frame")
ns.eventFrame = eventFrame

ns.DEFAULTS = {
    shown = true,
    locked = true,
    useDefaultAnchor = true,
    scale = 1,
    minimap = true,
    minimapAngle = 125,
    showOfficer = false,
    buttons = {
        say = true,
        gen = true,
        trade = true,
        lfg = true,
        party = true,
        raid = true,
        guild = true,
        yell = true,
        reply = true,
        officer = true,
    },
}

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(ns.PREFIX .. ": " .. tostring(msg))
end

function ns.CopyDefaults(dst, src)
    for key, value in pairs(src) do
        if dst[key] == nil then
            if type(value) == "table" then
                dst[key] = {}
                ns.CopyDefaults(dst[key], value)
            else
                dst[key] = value
            end
        elseif type(value) == "table" and type(dst[key]) == "table" then
            ns.CopyDefaults(dst[key], value)
        end
    end
end

function ns.IsSecret(value)
    return issecretvalue and issecretvalue(value)
end

function ns.SafeCall(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, a, b, c, d, e = pcall(fn, ...)
    if not ok then
        return nil
    end
    return a, b, c, d, e
end

function ns.SafeString(value)
    if value == nil or ns.IsSecret(value) then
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

function ns.Clamp(value, minValue, maxValue)
    if value < minValue then
        return minValue
    end
    if value > maxValue then
        return maxValue
    end
    return value
end

function ns.GetDB()
    return LazyChatDB
end

function ns.InitDB()
    LazyChatDB = LazyChatDB or {}
    ns.CopyDefaults(LazyChatDB, ns.DEFAULTS)
    LazyChatDB.scale = ns.Clamp(tonumber(LazyChatDB.scale) or 1, 0.75, 1.50)
    ns.db = LazyChatDB
end

local function RegisterOptionalEvent(event)
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

local function OnAddonLoaded(name)
    if name ~= ADDON_NAME then
        return
    end
    ns.InitDB()
    ns.CreateBar()
    ns.CreateOptions()
    ns.RegisterSlash()
    if ns.UpdateMinimap then
        ns.UpdateMinimap()
    end
    ns.HookChatActivity()
    ns.RefreshChannels()
    ns.RefreshBar()
    eventFrame:UnregisterEvent("ADDON_LOADED")
end

local function OnWorldReady()
    if not LazyChatDB then
        return
    end
    ns.RefreshChannels()
    ns.RefreshBar()
    ns.AnchorBar()
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        OnAddonLoaded(...)
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        OnWorldReady()
    elseif event == "CHANNEL_UI_UPDATE"
        or event == "CHAT_MSG_CHANNEL_NOTICE"
        or event == "GROUP_ROSTER_UPDATE"
        or event == "PLAYER_GUILD_UPDATE"
        or event == "GUILD_RANKS_UPDATE"
        or event == "GUILD_RANKS_UPDATE_ACTIVE_PLAYER"
        or event == "CHAT_MSG_WHISPER"
        or event == "CHAT_MSG_BN_WHISPER"
        or event == "ZONE_CHANGED_NEW_AREA"
        or event == "ZONE_CHANGED"
        or event == "UPDATE_CHAT_COLOR"
        or event == "UPDATE_FLOATING_CHAT_WINDOWS"
        or event == "EDIT_MODE_LAYOUTS_UPDATED" then
        ns.RefreshChannels()
        ns.RefreshBar()
        ns.AnchorBar()
        ns.RefreshActiveHighlight()
    end
end)

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("CHANNEL_UI_UPDATE")
eventFrame:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
eventFrame:RegisterEvent("PLAYER_GUILD_UPDATE")
eventFrame:RegisterEvent("CHAT_MSG_WHISPER")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:RegisterEvent("UPDATE_CHAT_COLOR")
RegisterOptionalEvent("GUILD_RANKS_UPDATE")
RegisterOptionalEvent("GUILD_RANKS_UPDATE_ACTIVE_PLAYER")
RegisterOptionalEvent("CHAT_MSG_BN_WHISPER")
RegisterOptionalEvent("ZONE_CHANGED")
RegisterOptionalEvent("UPDATE_FLOATING_CHAT_WINDOWS")
RegisterOptionalEvent("EDIT_MODE_LAYOUTS_UPDATED")
