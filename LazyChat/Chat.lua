local _, ns = ...

local function GetUtilFn(utilName, globalName)
    if ChatFrameUtil and type(ChatFrameUtil[utilName]) == "function" then
        return ChatFrameUtil[utilName]
    end
    if type(_G[globalName]) == "function" then
        return _G[globalName]
    end
    return nil
end

function ns.ChooseBoxForSend()
    local choose = GetUtilFn("ChooseBoxForSend", "ChatEdit_ChooseBoxForSend")
    if choose then
        local editBox = ns.SafeCall(choose)
        if editBox then
            return editBox
        end
    end
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox then
        return DEFAULT_CHAT_FRAME.editBox
    end
    return ChatFrame1EditBox
end

function ns.GetActiveEditBox()
    local getter = GetUtilFn("GetActiveWindow", "ChatEdit_GetActiveWindow")
    if getter then
        local editBox = ns.SafeCall(getter)
        if editBox then
            return editBox
        end
    end
    return ACTIVE_CHAT_EDIT_BOX
end

local function ReadEditText(editBox)
    if not editBox or not editBox.GetText then
        return ""
    end
    local text = ns.SafeCall(editBox.GetText, editBox)
    if ns.IsSecret(text) or type(text) ~= "string" then
        return nil
    end
    return text
end

local function RestoreDraft(editBox, draft)
    if not editBox or draft == nil or draft == "" then
        return
    end
    local current = ReadEditText(editBox)
    if current == nil then
        return
    end
    if current ~= draft then
        ns.SafeCall(editBox.SetText, editBox, draft)
        if editBox.SetCursorPosition then
            ns.SafeCall(editBox.SetCursorPosition, editBox, #draft)
        end
    end
end

function ns.OpenChatPreservingDraft()
    local editBox = ns.ChooseBoxForSend()
    if not editBox then
        ns.Print("Could not find a chat edit box.")
        return nil
    end

    local active = ns.GetActiveEditBox()
    local wasOpen = active == editBox or (editBox.HasFocus and ns.SafeCall(editBox.HasFocus, editBox))
    local draft = nil
    if wasOpen then
        draft = ReadEditText(editBox)
    end

    local openChat = GetUtilFn("OpenChat", "ChatFrame_OpenChat")
    local activate = GetUtilFn("ActivateChat", "ChatEdit_ActivateChat")

    -- OpenChat() with no text focuses chat without replacing a draft.
    -- Never pass a slash command string: that taints send parsing and wipes typed text.
    if openChat then
        local opened = ns.SafeCall(openChat)
        if opened then
            editBox = opened
        end
    elseif activate then
        ns.SafeCall(activate, editBox)
    else
        ns.SafeCall(editBox.Show, editBox)
        ns.SafeCall(editBox.SetFocus, editBox)
    end

    if wasOpen then
        RestoreDraft(editBox, draft)
    end

    if editBox.SetAlpha then
        ns.SafeCall(editBox.SetAlpha, editBox, 1)
    end
    if editBox.Show then
        ns.SafeCall(editBox.Show, editBox)
    end
    if editBox.SetFocus then
        ns.SafeCall(editBox.SetFocus, editBox)
    end

    return editBox
end

local function SetChatType(editBox, chatType)
    if editBox.SetChatType then
        ns.SafeCall(editBox.SetChatType, editBox, chatType)
    elseif editBox.SetAttribute then
        ns.SafeCall(editBox.SetAttribute, editBox, "chatType", chatType)
    end
end

local function SetChannelTarget(editBox, channelTarget)
    if editBox.SetChannelTarget then
        ns.SafeCall(editBox.SetChannelTarget, editBox, channelTarget)
    elseif editBox.SetAttribute then
        ns.SafeCall(editBox.SetAttribute, editBox, "channelTarget", channelTarget)
    end
end

local function SetTellTarget(editBox, tellTarget)
    if editBox.SetTellTarget then
        ns.SafeCall(editBox.SetTellTarget, editBox, tellTarget)
    elseif editBox.SetAttribute then
        ns.SafeCall(editBox.SetAttribute, editBox, "tellTarget", tellTarget)
    end
end

local function UpdateHeader(editBox)
    if editBox.UpdateHeader then
        ns.SafeCall(editBox.UpdateHeader, editBox)
    elseif ChatEdit_UpdateHeader then
        ns.SafeCall(ChatEdit_UpdateHeader, editBox)
    end
end

function ns.GetActiveChatType()
    local getter = GetUtilFn("GetActiveChatType", "ChatEdit_GetActiveChatType")
    if getter then
        local chatType = ns.SafeCall(getter)
        if type(chatType) == "string" then
            return chatType
        end
    end
    local editBox = ns.GetActiveEditBox()
    if editBox and editBox.GetChatType then
        return ns.SafeCall(editBox.GetChatType, editBox)
    end
    if editBox and editBox.GetAttribute then
        return ns.SafeCall(editBox.GetAttribute, editBox, "chatType")
    end
    return nil
end

function ns.GetActiveChannelTarget()
    local editBox = ns.GetActiveEditBox()
    if not editBox then
        return nil
    end
    if editBox.GetChannelTarget then
        return ns.SafeCall(editBox.GetChannelTarget, editBox)
    end
    if editBox.GetAttribute then
        return ns.SafeCall(editBox.GetAttribute, editBox, "channelTarget")
    end
    return nil
end

function ns.SwitchChat(buttonId)
    local available, reason = ns.GetButtonAvailability(buttonId)
    if not available then
        ns.Print(reason or "That chat channel is unavailable.")
        return false
    end

    local editBox = ns.OpenChatPreservingDraft()
    if not editBox then
        return false
    end

    if buttonId == "say" then
        SetChatType(editBox, "SAY")
    elseif buttonId == "yell" then
        SetChatType(editBox, "YELL")
    elseif buttonId == "party" then
        SetChatType(editBox, "PARTY")
    elseif buttonId == "raid" then
        SetChatType(editBox, ns.GetRaidChatType())
    elseif buttonId == "guild" then
        SetChatType(editBox, "GUILD")
    elseif buttonId == "officer" then
        SetChatType(editBox, "OFFICER")
    elseif buttonId == "reply" then
        local target, chatType = ns.GetLastWhisperTarget()
        SetTellTarget(editBox, target)
        SetChatType(editBox, chatType or "WHISPER")
    elseif buttonId == "gen" or buttonId == "trade" or buttonId == "lfg" then
        local state = ns.GetChannelState(buttonId)
        SetChannelTarget(editBox, state.id)
        SetChatType(editBox, "CHANNEL")
    else
        ns.Print("Unknown chat button.")
        return false
    end

    UpdateHeader(editBox)
    ns.RefreshActiveHighlight()
    return true
end

function ns.HookChatActivity()
    if ns.chatHooksReady then
        return
    end
    ns.chatHooksReady = true

    local function RefreshSoon()
        ns.RefreshActiveHighlight()
    end

    if ChatFrameUtil then
        if type(ChatFrameUtil.ActivateChat) == "function" then
            hooksecurefunc(ChatFrameUtil, "ActivateChat", RefreshSoon)
        end
        if type(ChatFrameUtil.DeactivateChat) == "function" then
            hooksecurefunc(ChatFrameUtil, "DeactivateChat", RefreshSoon)
        end
        if type(ChatFrameUtil.OpenChat) == "function" then
            hooksecurefunc(ChatFrameUtil, "OpenChat", RefreshSoon)
        end
    end
    if type(ChatEdit_ActivateChat) == "function" then
        hooksecurefunc("ChatEdit_ActivateChat", RefreshSoon)
    end
    if type(ChatEdit_DeactivateChat) == "function" then
        hooksecurefunc("ChatEdit_DeactivateChat", RefreshSoon)
    end
    if type(ChatEdit_UpdateHeader) == "function" then
        hooksecurefunc("ChatEdit_UpdateHeader", RefreshSoon)
    end

    local editBoxes = { ChatFrame1EditBox }
    for i = 1, 10 do
        editBoxes[#editBoxes + 1] = _G["ChatFrame" .. i .. "EditBox"]
    end
    for i = 1, #editBoxes do
        local editBox = editBoxes[i]
        if editBox and editBox.HookScript then
            editBox:HookScript("OnShow", RefreshSoon)
            editBox:HookScript("OnHide", RefreshSoon)
            editBox:HookScript("OnEditFocusGained", RefreshSoon)
            editBox:HookScript("OnEditFocusLost", RefreshSoon)
            if editBox.UpdateHeader then
                hooksecurefunc(editBox, "UpdateHeader", RefreshSoon)
            end
        end
    end
end
