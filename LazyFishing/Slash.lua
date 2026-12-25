local _, ns = ...

local function PrintHelp()
    ns.Print("Commands:")
    ns.Print("/fish  — toggle Fishing Mode on or off")
    ns.Print("/fish on | off  — enable or disable Fishing Mode")
    ns.Print("/fish bind  — set the 1-button Fishing Key (default SPACE)")
    ns.Print("/fish lure  — toggle Auto-Lure")
    ns.Print("/fish minimap  — show or hide the minimap button")
    ns.Print("/fish minimap reset  — restore the default minimap rim position")
    ns.Print("/fish reset  — reset bar position and preferences")
    ns.Print("/fish help  — show this help")
    ns.Print("While Fishing Mode is on, press your Fishing Key to lure/cast, then again to reel.")
    ns.Print("Shift+Space jumps if Spacebar is the Fishing Key.")
end

local function HandleSlash(msg)
    msg = string.lower(strtrim(msg or ""))
    if msg == "" then
        ns.ToggleFishingMode()
    elseif msg == "on" then
        if LazyFishingDB.fishingMode then
            ns.Print("Fishing Mode is already ON.")
        else
            ns.EnableFishingMode()
        end
    elseif msg == "off" then
        if not LazyFishingDB.fishingMode and not ns.pending.enable then
            ns.Print("Fishing Mode is already OFF.")
        else
            ns.DisableFishingMode()
        end
    elseif msg == "bind" then
        if not LazyFishingDB.fishingMode then
            ns.EnableFishingMode()
        end
        ns.StartKeybindCapture()
    elseif msg == "lure" then
        LazyFishingDB.autoLure = not LazyFishingDB.autoLure
        ns.Print("Auto-Lure " .. (LazyFishingDB.autoLure and "ON" or "OFF") .. ".")
        ns.RefreshSecureAction()
        ns.UpdateBar()
    elseif msg == "minimap" or string.match(msg, "^minimap%s") then
        ns.HandleMinimapCommand(string.match(msg, "^minimap%s+(.+)$") or "")
    elseif msg == "reset" then
        ns.ResetBar()
    elseif msg == "help" then
        PrintHelp()
    else
        PrintHelp()
    end
end

SLASH_LAZYFISHING1 = "/fish"
SLASH_LAZYFISHING2 = "/lazyfish"
SLASH_LAZYFISHING3 = "/lf"
SlashCmdList.LAZYFISHING = HandleSlash
