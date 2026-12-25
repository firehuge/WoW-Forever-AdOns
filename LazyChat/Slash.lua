local _, ns = ...

local function PrintHelp()
    ns.Print("Commands:")
    ns.Print("/lc  or  /lc options  — open the LazyChat options popover")
    ns.Print("/lc lock  — lock the chat bar")
    ns.Print("/lc unlock  — unlock the chat bar so you can drag it")
    ns.Print("/lc reset  — snap the bar back above General and Combat Log")
    ns.Print("/lc hide  — hide the chat bar")
    ns.Print("/lc show  — show the chat bar")
    ns.Print("/lc minimap  — show or hide the minimap button")
    ns.Print("/lc minimap reset  — restore the default minimap rim position")
    ns.Print("/lc help  — show this help")
    ns.Print("Right-click any LazyChat button to open the same options.")
end

local function HandleSlash(msg)
    msg = string.lower(strtrim(msg or ""))
    if msg == "" or msg == "options" or msg == "config" or msg == "menu" then
        ns.ToggleOptions()
    elseif msg == "lock" then
        ns.SetLocked(true)
        ns.RefreshOptions()
    elseif msg == "unlock" then
        ns.SetLocked(false)
        ns.RefreshOptions()
    elseif msg == "reset" then
        ns.ResetBarPosition()
        ns.RefreshOptions()
    elseif msg == "hide" or msg == "off" then
        ns.SetBarShown(false)
    elseif msg == "show" or msg == "on" then
        ns.SetBarShown(true)
    elseif msg == "minimap" or string.match(msg, "^minimap%s") then
        ns.HandleMinimapCommand(string.match(msg, "^minimap%s+(.+)$") or "")
    elseif msg == "help" or msg == "?" then
        PrintHelp()
    else
        PrintHelp()
    end
end

function ns.RegisterSlash()
    SLASH_LAZYCHAT1 = "/lc"
    SLASH_LAZYCHAT2 = "/lazychat"
    SLASH_LAZYCHAT3 = "/chatbar"
    SlashCmdList.LAZYCHAT = HandleSlash
end
