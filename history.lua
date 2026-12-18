local _, ChatUtils = ...
local HISTORY_MAX_LINES = 1000
local DEFAULT_HISTORY_HOURS = 24
local PLAYER_CHAT_EVENTS = {
    "CHAT_MSG_SAY",
    "CHAT_MSG_YELL",
    "CHAT_MSG_EMOTE",
    "CHAT_MSG_TEXT_EMOTE",
    "CHAT_MSG_WHISPER",
    "CHAT_MSG_WHISPER_INFORM",
    "CHAT_MSG_BN_WHISPER",
    "CHAT_MSG_BN_WHISPER_INFORM",
    "CHAT_MSG_PARTY",
    "CHAT_MSG_PARTY_LEADER",
    "CHAT_MSG_RAID",
    "CHAT_MSG_RAID_LEADER",
    "CHAT_MSG_RAID_WARNING",
    "CHAT_MSG_INSTANCE_CHAT",
    "CHAT_MSG_INSTANCE_CHAT_LEADER",
    "CHAT_MSG_BATTLEGROUND",
    "CHAT_MSG_BATTLEGROUND_LEADER",
    "CHAT_MSG_GUILD",
    "CHAT_MSG_OFFICER",
    "CHAT_MSG_CHANNEL",
    "CHAT_MSG_COMMUNITIES_CHANNEL"
}

local PLAYER_CHAT_TYPES = {
    "SAY",
    "YELL",
    "EMOTE",
    "TEXT_EMOTE",
    "WHISPER",
    "WHISPER_INFORM",
    "BN_WHISPER",
    "BN_WHISPER_INFORM",
    "PARTY",
    "PARTY_LEADER",
    "RAID",
    "RAID_LEADER",
    "RAID_WARNING",
    "INSTANCE_CHAT",
    "INSTANCE_CHAT_LEADER",
    "BATTLEGROUND",
    "BATTLEGROUND_LEADER",
    "GUILD",
    "OFFICER",
    "CHANNEL",
    "COMMUNITIES_CHANNEL"
}

for i = 1, 20 do
    PLAYER_CHAT_TYPES[#PLAYER_CHAT_TYPES + 1] = "CHANNEL" .. i
end

local allowedChatIDs = {}
local pendingFrameEvent = {}
local hookedFrames = {}
local filtersRegistered = false
local isRestoring = false
local logoutFrame = nil
local function CanTouchValue(v)
    return ChatUtils:CanAccessValue(v)
end

local function GetHistoryMaxAge()
    local hours = tonumber(CHUT and CHUT["CHATHISTORYHOURS"]) or DEFAULT_HISTORY_HOURS
    if hours < 1 then hours = 1 end
    return hours * 3600
end

local function GetHistoryStore(create)
    if type(CHUTPC) ~= "table" then
        if not create then return nil end
        CHUTPC = {}
    end

    if type(CHUTPC["CHATHISTORY"]) ~= "table" then
        if not create then return nil end
        CHUTPC["CHATHISTORY"] = {}
    end

    return CHUTPC["CHATHISTORY"]
end

local function AddChatEventFilter(event, fn)
    if ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter then
        ChatFrameUtil.AddMessageEventFilter(event, fn)
    elseif ChatFrame_AddMessageEventFilter then
        ChatFrame_AddMessageEventFilter(event, fn)
    end
end

local function RegisterChatTypeID(chatType)
    if ChatTypeInfo then
        local info = ChatTypeInfo[chatType]
        if type(info) == "table" and type(info.id) == "number" then allowedChatIDs[info.id] = true end
    end

    if GetChatTypeIndex then
        local ok, id = pcall(GetChatTypeIndex, chatType)
        if ok and type(id) == "number" and id > 0 then allowedChatIDs[id] = true end
    end
end

local function ScanChatTypeTable(tbl)
    if type(tbl) ~= "table" then return end
    for key, info in pairs(tbl) do
        if type(key) == "string" and (key:match("^CHANNEL%d+$") or key:match("^COMMUNITIES_")) and type(info) == "table" and type(info.id) == "number" then allowedChatIDs[info.id] = true end
    end
end

local function RefreshAllowedChatIDs()
    for _, chatType in ipairs(PLAYER_CHAT_TYPES) do
        RegisterChatTypeID(chatType)
    end

    if ChatTypeInfo then
        ScanChatTypeTable(ChatTypeInfo)
        local mt = getmetatable(ChatTypeInfo)
        if mt and type(mt.__index) == "table" then ScanChatTypeTable(mt.__index) end
    end
end

local function IsPlayerChatID(id)
    if not CanTouchValue(id) or type(id) ~= "number" then return false end
    if allowedChatIDs[id] then return true end
    RefreshAllowedChatIDs()
    return allowedChatIDs[id] == true
end

local function IsTrackedFrame(frame)
    if frame == nil or frame == ChatFrame2 or frame.isTemporary then return nil end
    if frame.GetName == nil then return nil end
    local frameName = frame:GetName()
    if type(frameName) ~= "string" then return nil end
    local index = tonumber(frameName:match("^ChatFrame(%d+)$"))
    if index == nil or index == 2 then return nil end
    return frameName
end

local function PruneList(list, now, maxAge)
    if type(list) ~= "table" then return nil end
    local kept = {}
    for _, entry in ipairs(list) do
        if type(entry) == "table" and type(entry.m) == "string" and entry.m ~= "" and type(entry.t) == "number" and now - entry.t <= maxAge then kept[#kept + 1] = entry end
    end

    if #kept > HISTORY_MAX_LINES then
        local trimmed = {}
        local startIdx = #kept - HISTORY_MAX_LINES + 1
        for i = startIdx, #kept do
            trimmed[#trimmed + 1] = kept[i]
        end

        kept = trimmed
    end

    if #kept == 0 then return nil end
    return kept
end

local function EnsureMaxLines(frame, origAdd)
    if frame == nil or frame.GetMaxLines == nil or frame.SetMaxLines == nil then return end
    local current = frame:GetMaxLines()
    if type(current) ~= "number" or current >= HISTORY_MAX_LINES then return end
    local existing = {}
    if frame.GetNumMessages and frame.GetMessageInfo then
        local count = frame:GetNumMessages()
        if type(count) == "number" and count > 0 then
            for i = 1, count do
                local text, r, g, b, id = frame:GetMessageInfo(i)
                if type(text) == "string" and CanTouchValue(text) then
                    existing[#existing + 1] = {
                        m = text,
                        r = CanTouchValue(r) and type(r) == "number" and r or nil,
                        g = CanTouchValue(g) and type(g) == "number" and g or nil,
                        b = CanTouchValue(b) and type(b) == "number" and b or nil,
                        id = CanTouchValue(id) and type(id) == "number" and id or nil
                    }
                end
            end
        end
    end

    frame:SetMaxLines(HISTORY_MAX_LINES)
    if #existing > 0 and frame.GetNumMessages and frame:GetNumMessages() == 0 then
        local add = origAdd or frame.AddMessage
        local wasRestoring = isRestoring
        isRestoring = true
        ChatUtils.isRestoringHistory = true
        pcall(function()
            for _, entry in ipairs(existing) do
                add(frame, entry.m, entry.r, entry.g, entry.b, entry.id)
            end
        end)
        isRestoring = wasRestoring
        ChatUtils.isRestoringHistory = wasRestoring
    end
end

local function OnPlayerChatFilter(frame)
    if CHUT and CHUT["CHATHISTORY"] and IsTrackedFrame(frame) then pendingFrameEvent[frame] = GetTime() end
    return false
end

local function OnHistoryAddMessage(frame, msg, r, g, b, id)
    if isRestoring then return end
    if not (CHUT and CHUT["CHATHISTORY"]) then return end
    local frameName = IsTrackedFrame(frame)
    if not frameName then return end
    if not CanTouchValue(msg) or type(msg) ~= "string" or msg == "" then return end
    local nowTick = GetTime()
    if ChatUtils.lastRewrittenFrame == frame and ChatUtils.lastRewrittenOrig == msg and ChatUtils.lastRewrittenTick == nowTick then
        msg = ChatUtils.lastRewrittenMsg
        ChatUtils.lastRewrittenFrame = nil
        ChatUtils.lastRewrittenOrig = nil
        ChatUtils.lastRewrittenMsg = nil
        ChatUtils.lastRewrittenTick = nil
    end

    local pending = pendingFrameEvent[frame]
    if pending == nil or pending ~= nowTick then
        pendingFrameEvent[frame] = nil
        return
    end

    if not IsPlayerChatID(id) then return end
    pendingFrameEvent[frame] = nil
    local store = GetHistoryStore(true)
    local list = store[frameName]
    if type(list) ~= "table" then
        list = {}
        store[frameName] = list
    end

    list[#list + 1] = {
        m = msg,
        t = time(),
        r = CanTouchValue(r) and type(r) == "number" and r or nil,
        g = CanTouchValue(g) and type(g) == "number" and g or nil,
        b = CanTouchValue(b) and type(b) == "number" and b or nil,
        id = id
    }

    while #list > HISTORY_MAX_LINES do
        table.remove(list, 1)
    end
end

function ChatUtils:PruneChatHistory()
    local store = GetHistoryStore(false)
    if store == nil then return end
    local now = time()
    local maxAge = GetHistoryMaxAge()
    for frameName, list in pairs(store) do
        store[frameName] = PruneList(list, now, maxAge)
    end
end

function ChatUtils:HookChatHistory()
    RefreshAllowedChatIDs()
    if not filtersRegistered then
        filtersRegistered = true
        for _, event in ipairs(PLAYER_CHAT_EVENTS) do
            AddChatEventFilter(event, OnPlayerChatFilter)
        end
    end

    for i = 1, NUM_CHAT_WINDOWS or 10 do
        if i ~= 2 then
            local frame = _G["ChatFrame" .. i]
            if frame and not hookedFrames[frame] and frame.AddMessage then
                hookedFrames[frame] = true
                hooksecurefunc(frame, "AddMessage", OnHistoryAddMessage)
            end
        end
    end

    if not logoutFrame then
        logoutFrame = CreateFrame("Frame")
        ChatUtils:RegisterEvent(logoutFrame, "PLAYER_LOGOUT")
        logoutFrame:SetScript("OnEvent", function() ChatUtils:PruneChatHistory() end)
    end
end

function ChatUtils:UpdateChatHistory()
    ChatUtils:PruneChatHistory()
    if not (CHUT and CHUT["CHATHISTORY"]) then return end
    local hooks = ChatUtils.historyOrigAdd
    for i = 1, NUM_CHAT_WINDOWS or 10 do
        if i ~= 2 then
            local frame = _G["ChatFrame" .. i]
            if IsTrackedFrame(frame) then EnsureMaxLines(frame, hooks and hooks[frame]) end
        end
    end
end

local function RestoreFrameEntries(frame, list, origAdd)
    if type(list) ~= "table" or #list == 0 then return end
    isRestoring = true
    ChatUtils.isRestoringHistory = true
    pcall(function()
        if frame.BackFillMessage then
            for idx = #list, 1, -1 do
                local entry = list[idx]
                frame:BackFillMessage(entry.m, entry.r, entry.g, entry.b, entry.id)
            end
        else
            local add = origAdd or frame.AddMessage
            for idx = 1, #list do
                local entry = list[idx]
                add(frame, entry.m, entry.r, entry.g, entry.b, entry.id)
            end
        end
    end)
    isRestoring = false
    ChatUtils.isRestoringHistory = false
    if frame.ResetAllFadeTimes then frame:ResetAllFadeTimes() end
end

function ChatUtils:RestoreChatHistory(hooks)
    ChatUtils.historyOrigAdd = hooks
    if not (CHUT and CHUT["CHATHISTORY"]) then return end
    ChatUtils:PruneChatHistory()
    local store = GetHistoryStore(false)
    for i = 1, NUM_CHAT_WINDOWS or 10 do
        if i ~= 2 then
            local frame = _G["ChatFrame" .. i]
            local frameName = IsTrackedFrame(frame)
            if frameName then
                local origAdd = hooks and hooks[frame]
                EnsureMaxLines(frame, origAdd)
                RestoreFrameEntries(frame, store and store[frameName], origAdd)
            end
        end
    end
end
