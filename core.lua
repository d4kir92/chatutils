local _, ChatUtils = ...
local InviteUnit = getglobal("InviteUnit")
local GetNumPartyMembers = getglobal("GetNumPartyMembers")
local GetNumRaidMembers = getglobal("GetNumRaidMembers")
local gold = "|TInterface\\MoneyFrame\\UI-GoldIcon:%d:%d:0:0|t"
local silver = "|TInterface\\MoneyFrame\\UI-SilverIcon:%d:%d:0:0|t"
local copper = "|TInterface\\MoneyFrame\\UI-CopperIcon:%d:%d:0:0|t"
local isSecretValue = type(_G["issecretvalue"]) == "function" and _G["issecretvalue"] or nil
local canAccessValue = type(_G["canaccessvalue"]) == "function" and _G["canaccessvalue"] or nil
local function CanTouchValue(v)
    return ChatUtils:CanAccessValue(v)
end

local function CanAccessFast(v)
    if v == nil or isSecretValue == nil then return true end
    if not isSecretValue(v) then return true end
    return canAccessValue ~= nil and canAccessValue(v) == true
end

local function CanTouchAll(...)
    return ChatUtils:CanAccessValues(...)
end

local moneyTab = {
    ["gold"] = {},
    ["silver"] = {},
    ["copper"] = {}
}

local function AddMoneyLang(lang, wg, ws, wc)
    if moneyTab["gold"] and not tContains(moneyTab["gold"], wg) then tinsert(moneyTab["gold"], wg) end
    if moneyTab["silver"] and not tContains(moneyTab["silver"], ws) then tinsert(moneyTab["silver"], ws) end
    if moneyTab["copper"] and not tContains(moneyTab["copper"], wc) then tinsert(moneyTab["copper"], wc) end
    if false then ChatUtils:MSG(lang) end
end

AddMoneyLang("enUS", "Gold", "Silver", "Copper")
AddMoneyLang("deDE", "Gold", "Silber", "Kupfer")
local moneyTabIcons = {
    ["gold"] = gold,
    ["silver"] = silver,
    ["copper"] = copper
}

local gShort = "g"
local gLong = "Gold"
local sShort = "s"
local sLong = "Silver"
local cShort = "c"
local cLong = "Copper"
function ChatUtils:GetMoney()
    if GOLD_AMOUNT_SYMBOL then
        local sGold = string.gsub(GOLD_AMOUNT_SYMBOL, "%%d", "")
        sGold = string.gsub(sGold, " ", "")
        gShort = strlower(sGold)
    end

    if GOLD_AMOUNT then
        local sGold = string.gsub(GOLD_AMOUNT, "%%d", "")
        sGold = string.gsub(sGold, " ", "")
        gLong = sGold
    end

    if SILVER_AMOUNT_SYMBOL then
        local sSilver = string.gsub(SILVER_AMOUNT_SYMBOL, "%%d", "")
        sSilver = string.gsub(sSilver, " ", "")
        sShort = strlower(sSilver)
    end

    if SILVER_AMOUNT then
        local sSilver = string.gsub(SILVER_AMOUNT, "%%d", "")
        sSilver = string.gsub(sSilver, " ", "")
        sLong = sSilver
    end

    if COPPER_AMOUNT_SYMBOL then
        local sCopper = string.gsub(COPPER_AMOUNT_SYMBOL, "%%d", "")
        sCopper = string.gsub(sCopper, " ", "")
        cShort = strlower(sCopper)
    end

    if COPPER_AMOUNT then
        local sCopper = string.gsub(COPPER_AMOUNT, "%%d", "")
        sCopper = string.gsub(sCopper, " ", "")
        cLong = sCopper
    end
end

ChatUtils:GetMoney()
function ChatUtils:ReplaceMoneyStart(message, word, rIcon)
    return message:gsub("^(%d+)%s*" .. word .. "%f[%A]", "%1" .. rIcon)
end

function ChatUtils:ReplaceMoneyMid(message, word, rIcon)
    return message:gsub("(%s%d+)%s*" .. word .. "%f[%A]", "%1" .. rIcon)
end

function ChatUtils:ReplaceMoney(message, sWord, lWord, icon, foundGold)
    local _, fs = ChatFrame1:GetFont()
    if fs then
        fs = fs - 2
        if moneyTab[strlower(lWord)] then
            local rIcon = format(moneyTabIcons[strlower(lWord)], fs, fs)
            if rIcon then
                for i, word in pairs(moneyTab[strlower(lWord)]) do
                    message = ChatUtils:ReplaceMoneyStart(message, word, rIcon)
                    message = ChatUtils:ReplaceMoneyMid(message, word, rIcon)
                    message = ChatUtils:ReplaceMoneyStart(message, strlower(word), rIcon)
                    message = ChatUtils:ReplaceMoneyMid(message, strlower(word), rIcon)
                    message = ChatUtils:ReplaceMoneyStart(message, strupper(word), rIcon)
                    message = ChatUtils:ReplaceMoneyMid(message, strupper(word), rIcon)
                end
            end
        else
            local rIcon = format(icon, fs, fs)
            if rIcon then
                message = ChatUtils:ReplaceMoneyStart(message, lWord, rIcon)
                message = ChatUtils:ReplaceMoneyMid(message, lWord, rIcon)
                message = ChatUtils:ReplaceMoneyStart(message, strlower(lWord), rIcon)
                message = ChatUtils:ReplaceMoneyMid(message, strlower(lWord), rIcon)
                message = ChatUtils:ReplaceMoneyStart(message, strupper(lWord), rIcon)
                message = ChatUtils:ReplaceMoneyMid(message, strupper(lWord), rIcon)
            end
        end

        local rIcon = format(icon, fs, fs)
        if rIcon and foundGold then
            message = ChatUtils:ReplaceMoneyStart(message, sWord, rIcon)
            message = ChatUtils:ReplaceMoneyMid(message, sWord, rIcon)
            message = ChatUtils:ReplaceMoneyStart(message, strupper(sWord), rIcon)
            message = ChatUtils:ReplaceMoneyMid(message, strupper(sWord), rIcon)
        end
    end
    return message
end

local function stringToTable(str)
    local t = {}
    for value in str:gmatch("%S+") do
        table.insert(t, value)
    end
    return t
end

function ChatUtils:ReplaceRealmName(name)
    if CHUT["SHOWREALMNAME"] then return name end
    if name == nil then return name end
    if not CanTouchValue(name) then return name end
    local ok, newName = pcall(function(author) return author:gsub("%-.+", "") end, name)
    if ok then return newName end
    return name
end

function ChatUtils:ConvertMessage(typ, msg, name, ...)
    if not CanTouchValue(msg) or type(msg) ~= "string" then return false, msg, name, ... end
    if CHUT["SHOWGROUPINVITELINKS"] then
        msg = ChatUtils:CheckWords(msg, name, "invite", "inv")
        msg = ChatUtils:CheckWords(msg, name, "einladen")
        msg = ChatUtils:CheckWords(msg, name, "layer")
    end

    local foundGold = false
    if string.find(msg, gShort, 1, true) then foundGold = true end
    if CHUT["SHOWGOLDICON"] then msg = ChatUtils:ReplaceMoney(msg, gShort, gLong, gold, foundGold) end
    if CHUT["SHOWSILVERICON"] then msg = ChatUtils:ReplaceMoney(msg, sShort, sLong, silver, foundGold) end
    if CHUT["SHOWCOPPERICON"] then msg = ChatUtils:ReplaceMoney(msg, cShort, cLong, copper, foundGold) end
    return false, msg, name, ...
end

function ChatUtils:ChatOnlyBig(str, imax)
    if not str then return nil end
    if not CanTouchValue(str) then return str end
    local smax = imax or 4
    local res = str:gsub("[^%u%d-]", "")
    if res:match("^%d+$") then
        local num = str:match("^(%d+%.)") or (res .. ".")
        local text = str:match("%.%s*(.+)$") or ""
        -- Kürze Text auf 3 Zeichen und mache ihn groß
        text = text:gsub("[^%a]", ""):sub(1, 3):upper()
        return num .. " " .. text
    end

    if #res == 0 then
        local fallback = str:gsub("[^%l-]", "")
        if #fallback == 0 then fallback = str end
        return fallback:sub(1, smax):upper()
    end

    res = res:sub(1, smax)
    res = res:gsub("(%d+)", "%1.")
    if res:sub(-1) == "-" then res = str:gsub("[^%u%d%.]", ""):sub(1, smax) end
    return res:upper()
end

function ChatUtils:CheckWord(msg, name, word)
    if name == nil then return msg end
    if not CanTouchAll(msg, name) then return msg end
    local words = stringToTable(msg)
    local res = ""
    for i, v in pairs(words) do
        if i > 0 then res = res .. " " end
        local isWholeWord = v:len() == word:len()
        local w = string.gsub(v, word, "|cff" .. "FFFF00" .. "|H" .. word .. ":" .. name .. "|h" .. "[" .. word .. "]" .. "|h|r")
        if isWholeWord then
            res = res .. w
        else
            res = res .. v
        end
    end
    return res
end

function ChatUtils:CheckWords(msg, name, word, word2, word3)
    if name == nil then return msg end
    if not CanTouchAll(msg, name) then return msg end
    if word and string.find(msg, word, 0, true) then
        return ChatUtils:CheckWord(msg, name, word)
    elseif word2 and string.find(msg, word2, 0, true) then
        return ChatUtils:CheckWord(msg, name, word2)
    elseif word3 and string.find(msg, word3, 0, true) then
        return ChatUtils:CheckWord(msg, name, word3)
    end
    return msg
end

function ChatUtils:SetHyperlink(link, text, button)
    if link == nil then return false end
    if not CanTouchValue(link) or type(link) ~= "string" then return false end
    local poi = string.find(link, ":", 1, true)
    if not poi then return false end
    local typ = string.sub(link, 1, poi - 1)
    if typ == "url" then
        local url = string.sub(link, 5)
        local tab = {}
        tab.url = url
        StaticPopup_Show("CLICK_LINK_URL", "", "", tab)
        return true
    elseif typ == "invite" or typ == "inv" or typ == "einladen" or typ == "layer" then
        local name = string.sub(link, poi + 1)
        if button == "RightButton" then
            ChatUtils:InviteToGuild(name)
            return true
        elseif button == "MiddleButton" then
            CommunitiesFrame:Show()
            ChatUtils:MSG("Currently only open the Window, later you can enter invitelink in settings to send the link directly to the player")
        else
            ChatUtils:InviteToGroup(name)
        end
        return true
    end
    return false
end

function ChatUtils:InviteToGroup(name)
    if C_PartyInfo and C_PartyInfo.InviteUnit then
        C_PartyInfo.InviteUnit(name)
    elseif InviteUnit then
        InviteUnit(name)
    end
end

function ChatUtils:ConvertGroupToRaid()
    if IsInRaid and IsInRaid() then return true end
    if not (IsInGroup and IsInGroup()) then return false end
    if UnitIsGroupLeader and not UnitIsGroupLeader("player") then return true end
    if C_PartyInfo and C_PartyInfo.ConvertToRaid then
        C_PartyInfo.ConvertToRaid()
    elseif ConvertToRaid then
        ConvertToRaid()
    end
    return true
end

function ChatUtils:IsInviteRequest(msg, command, key)
    local word = CHUT and CHUT[key]
    if type(word) ~= "string" then return false end
    word = strlower(strtrim(word))
    if word == "" then return false end
    local cmd, rest = strlower(strtrim(msg)):match("^(%S+)%s+(.+)$")
    return cmd == command and rest == word
end

function ChatUtils:IsOwnName(name)
    local key, ownName, ownRealm = self:GetPlayerCharacterKey()
    if key and (name == key or name == ownName) then return true end
    if key and not self:IsForever() then return false end

    local short, realm = strsplit("-", name)
    local legacyName = UnitName("player")
    if not CanTouchValue(legacyName) or short ~= legacyName then return false end
    return realm == nil or realm == "" or GetNormalizedRealmName == nil or realm == (ownRealm or GetNormalizedRealmName())
end

function ChatUtils:OnInviteMessage(msg, name)
    if not CanTouchAll(msg, name) then return end
    if type(msg) ~= "string" or type(name) ~= "string" or name == "" then return end
    if ChatUtils:IsOwnName(name) then return end
    if CHUT["AUTORAIDINVITE"] and ChatUtils:IsInviteRequest(msg, "rinv", "RAIDINVITEWORD") then
        if not ChatUtils:ConvertGroupToRaid() then ChatUtils.pendingRaidConvert = GetTime() end
        ChatUtils:InviteToGroup(name)
    end
end

local PLYCache = {}
function ChatUtils:GetGUID(name)
    if not CanTouchValue(name) then return nil end
    return PLYCache[name]
end

function ChatUtils:FixName(name, realm)
    if not CanTouchAll(name, realm) then return name, realm end
    if name and (realm == nil or realm == "") then
        local s1 = string.find(name, "-", 0, true)
        if name and s1 then
            realm = string.sub(name, s1 + 1)
            name = string.sub(name, 1, s1 - 1)
        else
            realm = GetRealmName()
        end
    end

    if not CanTouchValue(realm) or type(realm) ~= "string" then return name, realm end
    realm = string.gsub(realm, "-", "")
    realm = string.gsub(realm, " ", "")
    return name, realm
end

local levelTab = {}
ChatUtils.guidLevels = {}
function ChatUtils:GetLevelByGUID(guid)
    if not guid or not CanTouchValue(guid) then return nil end
    return ChatUtils.guidLevels[guid]
end

function ChatUtils:GetLevel(name, realm)
    if not CanTouchAll(name, realm) then return nil end
    name, realm = ChatUtils:FixName(name, realm)
    if not CanTouchAll(name, realm) then return nil end
    return levelTab[name .. "-" .. realm]
end

function ChatUtils:SetLevel(name, realm, level, from)
    if not CanTouchAll(name, realm, level) then return end
    name, realm = ChatUtils:FixName(name, realm)
    if not CanTouchAll(name, realm) then return end
    if name and realm then levelTab[name .. "-" .. realm] = level end
end

local function UpdatePlayerLevel()
    local key, name, realm = ChatUtils:GetPlayerCharacterKey()
    local level = UnitLevel("player")
    if key then ChatUtils:SetLevel(name, realm, level) end
    if not key or ChatUtils:IsForever() then
        local legacyName = UnitName("player")
        if CanTouchValue(legacyName) and legacyName then ChatUtils:SetLevel(legacyName, realm, level) end
    end
end

function ChatUtils:WhoScan()
    if C_FriendList == nil then return end
    for i = 1, C_FriendList.GetNumWhoResults() do
        local info = C_FriendList.GetWhoInfo(i)
        if info and info.fullName and info.level and CanTouchAll(info.fullName, info.level) then
            ChatUtils:SetLevel(info.fullName, nil, info.level, "WhoScan")
            if ChatUtils:IsForever() then
                local short, realm = strsplit("-", info.fullName)
                local first = short and strsplit(" ", short)
                if first and first ~= short then ChatUtils:SetLevel(first, realm, info.level, "WhoScan") end
            end
        end
    end
end

function ChatUtils:FriendScan()
    if C_FriendList == nil then return end
    for i = 1, C_FriendList.GetNumFriends() do
        local info = C_FriendList.GetFriendInfoByIndex(i)
        if info and info.name and info.level then ChatUtils:SetLevel(info.name, nil, info.level, "FriendScan") end
    end
end

function ChatUtils:StoreUnitLevel(unit, from)
    local exists = UnitExists(unit)
    if not CanTouchValue(exists) or not exists then return true end
    local level = UnitLevel(unit)
    if not CanTouchValue(level) or not level or level <= 0 then return false end
    local guid = UnitGUID(unit)
    if guid and CanTouchValue(guid) then ChatUtils.guidLevels[guid] = level end
    local name, second = UnitName(unit)
    if not CanTouchAll(name, second) or not name then return true end
    if ChatUtils:IsForever() then
        if second and second ~= "" and not name:find(" ", 1, true) then ChatUtils:SetLevel(name .. " " .. second, nil, level, from) end
        ChatUtils:SetLevel(name, nil, level, from)
    else
        ChatUtils:SetLevel(name, second, level, from)
    end

    return true
end

ChatUtils.partyScanTries = 0
function ChatUtils:PartyScan()
    local max = GetNumSubgroupMembers or GetNumPartyMembers
    local success = true
    for i = 1, max() do
        if not ChatUtils:StoreUnitLevel("party" .. i, "PartyScan") then success = false end
    end

    if success then
        ChatUtils.partyScanTries = 0
    elseif ChatUtils.partyScanTries < 30 then
        ChatUtils.partyScanTries = ChatUtils.partyScanTries + 1
        C_Timer.After(1, ChatUtils.PartyScan)
    end
end

function ChatUtils:RaidScan()
    if IsInRaid and not IsInRaid() then return end
    local max = GetNumGroupMembers or GetNumRaidMembers
    for i = 1, max() do
        ChatUtils:StoreUnitLevel("raid" .. i, "RaidScan")
    end
end

function ChatUtils:GuildScan()
    if IsInGuild() then
        C_GuildInfo.GuildRoster()
        local max = GetNumGuildMembers()
        for i = 1, max do
            local Name, _, _, Level, _, _, _, _, _, _, _, _, _, _, _, _, guid = GetGuildRosterInfo(i)
            if guid and Level and CanTouchAll(guid, Level) then ChatUtils.guidLevels[guid] = Level end
            if Name and CanTouchValue(Name) then
                local name, realm = Name:match("([^%-]+)%-?(.*)")
                if name then ChatUtils:SetLevel(name, realm, Level, "GuildScan") end
            end
        end
    end
end

function ChatUtils:NormalizeBlockword(text)
    text = strlower(text)
    for upper, lower in pairs({ ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü", ["ẞ"] = "ß" }) do
        text = text:gsub(upper, lower)
    end
    text = text:gsub("%d", { ["0"] = "o", ["1"] = "i", ["2"] = "z", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["6"] = "g", ["7"] = "t", ["8"] = "b", ["9"] = "g" })
    text = text:gsub("[%p]", "")
    text = text:gsub("[%z\1-\127\194-\244][\128-\191]*", function(character)
        if #character < 2 then return character end
        local code = character:byte(1) % (2 ^ (7 - #character))
        for index = 2, #character do
            code = code * 64 + character:byte(index) - 128
        end

        if code == 169 or code == 174 or code >= 768 and code <= 879 or code >= 8192 and code <= 11263 or code >= 126976 and code <= 129791 or code >= 11776 and code <= 11903 or code >= 12288 and code <= 12351 or code >= 65281 and code <= 65295 or code >= 65306 and code <= 65312 or code >= 65339 and code <= 65344 or code >= 65371 and code <= 65381 then return "" end
        return character
    end)
    return text
end

function ChatUtils:MatchesBlockword(message, word)
    if type(word) ~= "string" then return false end
    word = word:match("^%s*(.-)%s*$")
    if not word:find("*", 1, true) then
        word = self:NormalizeBlockword(word)
        return word ~= "" and message:find(word, 1, true) ~= nil
    end

    local parts = {}
    local hasLetters = false
    for part in (word .. "*"):gmatch("(.-)%*") do
        part = self:NormalizeBlockword(part)
        if part ~= "" then hasLetters = true end
        local escaped = part:gsub("(%W)", "%%%1")
        table.insert(parts, escaped)
    end

    if not hasLetters then return false end
    local pattern = "^" .. table.concat(parts, ".*") .. "$"
    for token in message:gmatch("%S+") do
        if token:match(pattern) then return true end
    end

    return false
end

function ChatUtils.RemoveBadWords(self, event, msg)
    if not CanTouchValue(msg) or type(msg) ~= "string" then return end
    if CHUT and CHUT["BLOCKWORDSENABLED"] == false then return end
    local words = CHUT and CHUT["BLOCKWORDS"]
    if type(words) ~= "table" and type(words) ~= "string" then return end
    msg = ChatUtils:NormalizeBlockword(msg)
    if type(words) == "table" then
        for _, word in ipairs(words) do
            if ChatUtils:MatchesBlockword(msg, word) then return true end
        end
    else
        for word in words:gmatch("[^,]+") do
            if ChatUtils:MatchesBlockword(msg, word) then return true end
        end
    end
end

function ChatUtils:NeedsChatRewrite()
    if CHUT == nil then return false end
    if not CHUT["SHOWREALMNAME"] or CHUT["USESMALLCHANNELNAMES"] then return true end
    if CHUT["SHOWCLASSICON"] or CHUT["SHOWRACEICON"] or CHUT["SHOWPLAYERLEVEL"] or CHUT["STRONGCLASSCOLORS"] then return true end
    return CHUT["SHOWROLEICON"] and UnitGroupRolesAssigned ~= nil
end

function ChatUtils:RefreshChatHooks()
    if ChatUtils.UpdateChatHooks then ChatUtils.UpdateChatHooks() end
end

ChatUtils.fadeDefaults = {}
function ChatUtils:ApplyChatFading(frame)
    if frame == nil or frame.SetTimeVisible == nil or frame.GetTimeVisible == nil then return end
    local defaults = ChatUtils.fadeDefaults[frame]
    if CHUT and CHUT["CHATFADE"] then
        if defaults == nil then
            ChatUtils.fadeDefaults[frame] = {
                time = frame:GetTimeVisible(),
                fading = frame.GetFading and frame:GetFading()
            }
        end

        frame:SetFading(true)
        frame:SetTimeVisible(tonumber(CHUT["CHATFADETIME"]) or 60)
    elseif defaults then
        frame:SetTimeVisible(defaults.time)
        if defaults.fading ~= nil then frame:SetFading(defaults.fading) end
        ChatUtils.fadeDefaults[frame] = nil
    end
end

function ChatUtils:UpdateChatFading()
    for i = 1, NUM_CHAT_WINDOWS or 10 do
        ChatUtils:ApplyChatFading(_G["ChatFrame" .. i])
    end

    for _, name in ipairs(CHAT_FRAMES or {}) do
        ChatUtils:ApplyChatFading(_G[name])
    end
end

function ChatUtils:Init()
    ChatUtils:UpdateChatFading()
    if FCF_OpenTemporaryWindow then hooksecurefunc("FCF_OpenTemporaryWindow", function() ChatUtils:UpdateChatFading() end) end
    if FCF_SetWindowFading then hooksecurefunc("FCF_SetWindowFading", function(frame) ChatUtils:ApplyChatFading(frame) end) end
    for _, event in ipairs({"CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER"}) do
        ChatFrame_AddMessageEventFilter(event, ChatUtils.RemoveBadWords)
    end

    local guildInviteKeys = {
        LINKS = "SHOWGUILDINVITELINKS",
        KEYWORD = "AUTOGUILDINVITE",
        WORD = "GUILDINVITEWORD"
    }

    if ChatUtils.CreateGuildInvite then
        ChatUtils.GuildInvite = ChatUtils:CreateGuildInvite({
            owner = "ChatUtils",
            priority = 10,
            get = function(key) return CHUT and CHUT[guildInviteKeys[key]] end,
            trans = function(key) return ChatUtils:Trans(key) end
        })
    end

    local inviteFrame = CreateFrame("Frame")
    for _, event in ipairs({"CHAT_MSG_WHISPER", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_CHANNEL", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER"}) do
        ChatUtils:RegisterEvent(inviteFrame, event)
    end

    ChatUtils:RegisterEvent(inviteFrame, "GROUP_ROSTER_UPDATE")
    inviteFrame:SetScript("OnEvent", function(_, event, msg, name)
        if event ~= "GROUP_ROSTER_UPDATE" then
            ChatUtils:OnInviteMessage(msg, name)
        elseif ChatUtils.pendingRaidConvert then
            if GetTime() - ChatUtils.pendingRaidConvert > 120 then
                ChatUtils.pendingRaidConvert = nil
            elseif ChatUtils:ConvertGroupToRaid() then
                ChatUtils.pendingRaidConvert = nil
            end
        end
    end)

    local chatTypes = {}
    for i, v in pairs(_G) do
        if string.find(i, "CHAT_MSG_") and not tContains(chatTypes, i) then tinsert(chatTypes, i) end
    end

    if ChatTypeInfo and getmetatable(ChatTypeInfo) then
        for typ in next, getmetatable(ChatTypeInfo).__index do
            if not tContains(chatTypes, "CHAT_MSG_" .. typ) then tinsert(chatTypes, "CHAT_MSG_" .. typ) end
        end
    end

    for i, typ in pairs(chatTypes) do
        if not string.find(i, "BOSS") then ChatFrame_AddMessageEventFilter(typ, ChatUtils.ConvertMessage) end
    end

    if ChatUtils:GetWoWBuild() == "RETAIL" then
        hooksecurefunc("SetItemRef", function(link, text, button) ChatUtils:SetHyperlink(link, text, button) end)
    else
        ItemRefTooltip.OldSetHyperlink = ItemRefTooltip.SetHyperlink
        function ItemRefTooltip:SetHyperlink(link, text, button)
            local worked = ChatUtils:SetHyperlink(link, text, button)
            if not worked then ItemRefTooltip:OldSetHyperlink(link, text, button) end
        end
    end

    local function LOCALChatAddItemIcons(msg)
        if msg == nil then return msg end
        if not CanTouchValue(msg) then return msg end
        msg = string.gsub(msg, "(|H.-|h.-|h)", function(itemString)
            local typ, id = string.match(itemString, "|H(.-):(.-)|h")
            if typ == "item" then
                id = string.match(id, "(%d+)")
                local itemIcon = select(5, ChatUtils:GetItemInfoInstant(id))
                if itemIcon and not msg:find("|T" .. itemIcon, 1, true) then
                    if CHUT["SHOWITEMICON"] then
                        return "|T" .. itemIcon .. ":0|t" .. itemString
                    else
                        return itemString
                    end
                else
                    return itemString
                end
            elseif typ == "enchant" or typ == "spell" then
                id = string.match(id, "(%d+)")
                local spellIcon = select(3, ChatUtils:GetSpellInfo(id))
                if spellIcon and not msg:find("|T" .. spellIcon, 1, true) then
                    if CHUT["SHOWITEMICON"] then
                        return "|T" .. spellIcon .. ":0|t" .. itemString
                    else
                        return itemString
                    end
                else
                    return itemString
                end
            else
                return itemString
            end
        end)
        return msg
    end

    local allowedTyp = {}
    allowedTyp["player"] = true
    allowedTyp["playerCommunity"] = true
    allowedTyp["playerGM"] = true
    local function LOCALChatAddPlayerIcons(msg, author, c)
        if not CanTouchValue(msg) then return msg, author end
        local links = {}
        for i = 1, string.len(msg) do
            local _, _, itemString = strfind(msg, "|H(.+)|h", i)
            if not tContains(links, itemString) then table.insert(links, itemString) end
        end

        for i, itemString in ipairs(links) do
            local typ, id = string.split(":", itemString)
            if allowedTyp[typ] then
                local guid = ChatUtils:GetGUID(id)
                if guid then
                    local _, engClass, _, engRace, gender, name, realm = GetPlayerInfoByGUID(guid)
                    if engClass and engRace and gender and CanTouchAll(engClass, engRace, gender) then
                        if CHUT["SHOWCLASSICON"] and ChatUtils:GetClassIcon(engClass) then msg = ChatUtils:GetClassIcon(engClass, 0) .. msg end
                        if CHUT["SHOWRACEICON"] and ChatUtils:GetRaceIcon(engRace, gender) then msg = ChatUtils:GetRaceIcon(engRace, gender) .. msg end
                    end

                    if CHUT["SHOWROLEICON"] and UnitGroupRolesAssigned and guid then
                        local role = ChatUtils:GetRoleByGuid(guid)
                        if role and CanTouchValue(role) and role ~= "" and role ~= "NONE" then msg = "|A:" .. ChatUtils:GetRoleIcon(role) .. ":16:16:0:0|a" .. msg end
                    end

                    local level = ChatUtils:GetLevelByGUID(guid) or ChatUtils:GetLevel(name, realm) or ChatUtils:GetLevel(id)
                    if CHUT["SHOWPLAYERLEVEL"] and level and CanTouchAll(level, name) and level > 0 then
                        if string.find(msg, name .. "|r%]") then
                            msg = string.gsub(msg, name .. "|r%]", level .. ":" .. name .. "|r%]", 1)
                        elseif string.find(msg, name .. "%]") then
                            msg = string.gsub(msg, name .. "%]", level .. ":" .. name .. "%]", 1)
                        else
                            local _, e1 = string.find(msg, name)
                            if e1 then
                                local s2 = string.find(msg, name, e1)
                                if s2 then msg = msg:sub(1, s2 - 1) .. level .. ":" .. msg:sub(s2) end
                            end
                        end
                    end
                end
            end
        end
        return msg, author
    end

    local hooks = {}
    local function SafeGsub(text, pattern, repl, n)
        if not text then return text end
        if type(text) ~= "string" then return text end
        if not CanTouchValue(text) then return text end
        local ok, res = pcall(string.gsub, text, pattern, repl, n)
        return ok and res or text
    end

    local function SafeSplit(text, sep)
        if not text then return {} end
        if type(text) ~= "string" then return {} end
        if not CanTouchValue(text) then return {} end
        local ok, res = pcall(function()
            local t = {}
            for s in string.gmatch(text, "([^" .. sep .. "]+)") do
                t[#t + 1] = s
            end
            return t
        end)
        return ok and res or {text}
    end

    local function ReplaceLeader(msg, leadername)
        if leadername then
            local s = msg:find(leadername)
            if s and s < 80 then return leadername end
        end
        return nil
    end

    local function ReplaceHeader(msg, headername)
        if headername then
            local s = msg:find(headername)
            if s and s < 80 then return headername end
        end
        return nil
    end

    local function ShortenLinkRealms(msg)
        if CHUT and CHUT["SHOWREALMNAME"] then return msg end
        if type(msg) ~= "string" then return msg end
        if not CanTouchValue(msg) then return msg end
        if not string.find(msg, "|Hplayer:", 1, true) then return msg end
        local ok, res = pcall(string.gsub, msg, "(|Hplayer:.-|h)(.-)(|h)", function(pre, disp, post) return pre .. string.gsub(disp, "%-[^%]|]+", "") .. post end)
        return ok and res or msg
    end

    local strongerClassColors = {}
    for _, color in pairs(RAID_CLASS_COLORS or {}) do
        local code = color.colorStr
        if code and code:match("^%x%x%x%x%x%x%x%x$") then
            local r = tonumber(code:sub(3, 4), 16)
            local g = tonumber(code:sub(5, 6), 16)
            local b = tonumber(code:sub(7, 8), 16)
            local brightest = math.max(r, g, b)
            local boost = (255 - brightest) * 0.25
            local function Stronger(channel)
                return math.floor(math.max(0, brightest + boost - (brightest - channel) * 1.25) + 0.5)
            end

            strongerClassColors[code:lower()] = string.format("%s%02x%02x%02x", code:sub(1, 2), Stronger(r), Stronger(g), Stronger(b))
        end
    end

    local function StrengthenClassColors(msg)
        if not CHUT["STRONGCLASSCOLORS"] then return msg end
        return (msg:gsub("(|H([^:|]+):[^|]*|h)(.-)(|h)", function(prefix, linkType, display, suffix)
            if not allowedTyp[linkType] and linkType ~= "BNplayer" and linkType ~= "BNplayerCommunity" then return end
            display = display:gsub("^(%[?)|c(%x%x%x%x%x%x%x%x)", function(bracket, code)
                local stronger = strongerClassColors[code:lower()]
                if stronger then return bracket .. "|c" .. stronger end
            end)
            return prefix .. display .. suffix
        end))
    end

    local function IsChatRestricted()
        local _, it = GetInstanceInfo()
        if it == "arena" or it == "pvp" then return true end
        if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return true end
        return false
    end

    local function FormatAddMessage(message, author)
        local msg = "" .. (message or "")
        local clean = SafeGsub(msg, "|", "")
        clean = SafeGsub(clean, "h%[", ":")
        clean = SafeGsub(clean, "%]h", ":")
        clean = SafeGsub(clean, "^[:%d%d]+[%s][AP]M[%s]*", "")
        local timestamp
        local ts
        if GetChatTimestampFormat and GetChatTimestampFormat() then
            ts = (BetterDate or date)(GetChatTimestampFormat(), time())
            ts = string.sub(ts, 1, #ts - 1)
            timestamp = "[" .. ts .. "] "
        end

        local parts = SafeSplit(clean, ":")
        local channel = parts[2]
        local channelName = parts[4]
        local chanIndex = parts[5]
        local chanName
        if channel and channel == "channel" and channelName then
            local s1, s2 = channelName:find("%[(.-)%]")
            if s1 and s2 then
                chanName = channelName:sub(s1 + 1, s2 - 1)
            else
                chanName = channelName
            end
        end

        if channel then
            local chanReplaced = nil
            if channel == "INSTANCE_CHAT" then
                chanReplaced = chanReplaced or ReplaceLeader(msg, INSTANCE_CHAT_LEADER)
            elseif channel == "PARTY" then
                chanReplaced = chanReplaced or ReplaceLeader(msg, CHAT_MSG_PARTY_LEADER)
            elseif channel == "BATTLEGROUND" then
                if CHAT_MSG_BATTLEGROUND_LEADER then chanReplaced = chanReplaced or ReplaceHeader(msg, CHAT_MSG_BATTLEGROUND_LEADER) end
                chanReplaced = chanReplaced or ReplaceHeader(msg, RAID_LEADER)
            elseif channel == "RAID" then
                if CHAT_MSG_BATTLEGROUND_LEADER then chanReplaced = chanReplaced or ReplaceHeader(msg, CHAT_MSG_BATTLEGROUND_LEADER) end
                chanReplaced = chanReplaced or ReplaceHeader(msg, RAID_LEADER)
            end

            chanName = chanName or _G["CHAT_MSG_" .. channel]
            local chanFormat = _G["CHAT_" .. channel .. "_GET"] or (channelName and _G["CHAT_" .. channelName .. "_GET"]) or (chanIndex and _G["CHAT_" .. chanIndex .. "_GET"])
            if chanFormat then
                chanFormat = SafeGsub(chanFormat, "%s", "")
                if channelName == "EMOTE" then
                    msg = SafeGsub(msg, chanFormat, " ", 1)
                else
                    msg = SafeGsub(msg, chanFormat, ":", 1)
                end
            end

            if CHUT and CHUT["USESMALLCHANNELNAMES"] and (chanReplaced or chanName) then
                local ok, replaced = pcall(function()
                    return msg:gsub("(|Hchannel:[^|]*|h)(.-)(|h)", function(prefix, label, suffix)
                        local name = chanReplaced or chanName
                        local first, last = label:find(name, 1, true)
                        if first then label = label:sub(1, first - 1) .. ChatUtils:ChatOnlyBig(chanName) .. label:sub(last + 1) end
                        return prefix .. label .. suffix
                    end, 1)
                end)
                if ok and replaced then msg = replaced end
            end

            local ok, newMsg, newAuthor = pcall(LOCALChatAddPlayerIcons, msg, author, 1)
            if ok then
                msg = newMsg or msg
                author = newAuthor or author
            end
        end

        if timestamp then
            msg = SafeGsub(msg, ts, "")
            msg = timestamp .. msg
        end

        msg = StrengthenClassColors(msg)
        msg = ShortenLinkRealms(msg)
        return msg, author
    end

    local function ClearLastRewritten()
        ChatUtils.lastRewrittenFrame = nil
        ChatUtils.lastRewrittenOrig = nil
        ChatUtils.lastRewrittenMsg = nil
        ChatUtils.lastRewrittenTick = nil
    end

    local function OnRewriteAddMessage(sel, message, r, g, b, id, accessID, typeID, event, eventArgs)
        ClearLastRewritten()
        if ChatUtils.isRestoringHistory then return end
        if not ChatUtils:NeedsChatRewrite() or IsChatRestricted() then return end
        if not CanTouchValue(message) or type(message) ~= "string" then return end
        local msg = FormatAddMessage(message, r)
        if msg == message then return end
        local targetEventArgs = CanAccessFast(eventArgs) and type(eventArgs) == "table" and eventArgs or nil
        local hasR = CanAccessFast(r)
        local hasG = CanAccessFast(g)
        local hasB = CanAccessFast(b)
        local hasID = CanAccessFast(id)
        local matched = false
        local function MatchMessage(m, er, eg, eb, eid, _, _, _, eArgs)
            if matched then return false end
            if targetEventArgs ~= nil then
                if eArgs == nil or not CanAccessFast(eArgs) or eArgs ~= targetEventArgs then return false end
                if not CanAccessFast(m) or m ~= message then return false end
                matched = true
                return true
            end

            if not CanAccessFast(m) or m ~= message then return false end
            if hasR and (not CanAccessFast(er) or er ~= r) then return false end
            if hasG and (not CanAccessFast(eg) or eg ~= g) then return false end
            if hasB and (not CanAccessFast(eb) or eb ~= b) then return false end
            if hasID and (not CanAccessFast(eid) or eid ~= id) then return false end
            matched = true
            return true
        end

        local function ReplaceMessage(_, ...)
            return msg, ...
        end

        sel:TransformMessages(MatchMessage, ReplaceMessage)
        if matched then
            ChatUtils.lastRewrittenFrame = sel
            ChatUtils.lastRewrittenOrig = message
            ChatUtils.lastRewrittenMsg = msg
            ChatUtils.lastRewrittenTick = GetTime()
        end
    end

    local function AddMessage(sel, message, author, ...)
        ClearLastRewritten()
        if ChatUtils.isRestoringHistory or IsChatRestricted() then return hooks[sel](sel, message, author, ...) end
        if not message then return hooks[sel](sel, message, author, ...) end
        if type(message) ~= "string" then return hooks[sel](sel, message, author, ...) end
        if not CanTouchValue(message) then return hooks[sel](sel, message, author, ...) end
        local msg, newAuthor = FormatAddMessage(message, author)
        if msg ~= message then
            ChatUtils.lastRewrittenFrame = sel
            ChatUtils.lastRewrittenOrig = message
            ChatUtils.lastRewrittenMsg = msg
            ChatUtils.lastRewrittenTick = GetTime()
        end

        return hooks[sel](sel, msg, newAuthor, ...)
    end

    local hookedRewrite = {}
    local function HookChatFrame(frame, off)
        if not frame then return end
        if frame.TransformMessages then
            if not hookedRewrite[frame] and frame.AddMessage then
                hookedRewrite[frame] = true
                hooksecurefunc(frame, "AddMessage", OnRewriteAddMessage)
            end

            return
        end

        if not hooks[frame] then hooks[frame] = frame.AddMessage end
        if off then
            if frame.AddMessage == AddMessage then frame.AddMessage = hooks[frame] end
        elseif frame.AddMessage ~= AddMessage then
            frame.AddMessage = AddMessage
        end
    end

    local function UpdateHooks()
        local off = IsChatRestricted() or not ChatUtils:NeedsChatRewrite()
        for i = 1, NUM_CHAT_WINDOWS do
            if i ~= 2 then HookChatFrame(_G["ChatFrame" .. i], off) end
        end
    end

    UpdateHooks()
    ChatUtils.UpdateChatHooks = UpdateHooks
    if ChatUtils.HookChatHistory then ChatUtils:HookChatHistory() end
    if ChatUtils.RestoreChatHistory then ChatUtils:RestoreChatHistory(hooks) end
    local function LOCALIconsFilter(sel, typ, msg, author, ...)
        local guid = select(10, ...)
        if author and guid and CanTouchAll(author, guid) then PLYCache[author] = guid end
        return false, LOCALChatAddItemIcons(msg), author, ...
    end

    for i, typ in pairs(chatTypes) do
        ChatFrame_AddMessageEventFilter(typ, LOCALIconsFilter)
    end

    UpdatePlayerLevel()
    local delay = 0.6
    local lf = CreateFrame("Frame", "IALevelFrame")
    lf:RegisterEvent("GROUP_ROSTER_UPDATE")
    lf:RegisterEvent("CHAT_MSG_RAID")
    lf:RegisterEvent("CHAT_MSG_INSTANCE_CHAT")
    lf:RegisterEvent("CHAT_MSG_GUILD")
    lf:RegisterEvent("CHAT_MSG_OFFICER")
    lf:RegisterEvent("FRIENDLIST_UPDATE")
    lf:RegisterEvent("GUILD_ROSTER_UPDATE")
    lf:RegisterEvent("RAID_ROSTER_UPDATE")
    lf:RegisterEvent("WHO_LIST_UPDATE")
    lf:RegisterEvent("CHAT_MSG_SYSTEM")
    lf:RegisterEvent("UNIT_LEVEL")
    lf:RegisterEvent("PLAYER_LEVEL_UP")
    lf:RegisterEvent("PLAYER_ENTERING_WORLD")
    lf:SetScript("OnEvent", function(sel, event, ...)
        if event == "PLAYER_ENTERING_WORLD" then
            UpdateHooks()
        elseif event == "GUILD_ROSTER_UPDATE" or event == "CHAT_MSG_GUILD" or event == "CHAT_MSG_OFFICER" then
            C_Timer.After(delay, ChatUtils.GuildScan)
        elseif event == "PLAYER_LEVEL_UP" then
            C_Timer.After(delay, UpdatePlayerLevel)
        elseif event == "WHO_LIST_UPDATE" then
            C_Timer.After(delay, ChatUtils.WhoScan)
        elseif event == "CHAT_MSG_SYSTEM" then
            if not ChatUtils.whoScanPending then
                ChatUtils.whoScanPending = true
                C_Timer.After(delay, function()
                    ChatUtils.whoScanPending = false
                    ChatUtils:WhoScan()
                end)
            end
        elseif event == "UNIT_LEVEL" then
            C_Timer.After(delay, ChatUtils.PartyScan)
            C_Timer.After(delay, ChatUtils.RaidScan)
        elseif event == "FRIENDLIST_UPDATE" then
            C_Timer.After(delay, ChatUtils.FriendScan)
        elseif event == "RAID_ROSTER_UPDATE" or event == "CHAT_MSG_RAID" or event == "CHAT_MSG_INSTANCE_CHAT" then
            C_Timer.After(delay, ChatUtils.RaidScan)
        elseif event == "GROUP_ROSTER_UPDATE" then
            C_Timer.After(delay, ChatUtils.PartyScan)
            C_Timer.After(delay, ChatUtils.RaidScan)
        else
            ChatUtils:MSG("Missing Event: " .. event)
        end
    end)

    ChatUtils:WhoScan()
    ChatUtils:FriendScan()
    ChatUtils:PartyScan()
    ChatUtils:RaidScan()
    ChatUtils:GuildScan()
    if SetChatColorNameByClass then
        for _, v in ipairs({"SAY", "EMOTE", "YELL", "WHISPER", "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING", "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER", "GUILD", "OFFICER"}) do
            SetChatColorNameByClass(v, true)
        end

        for i = 1, 20 do
            SetChatColorNameByClass("CHANNEL" .. i, true)
        end
    end
end
