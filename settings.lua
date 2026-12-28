local _, ChatUtils = ...
local ICON = ChatUtils:GetAddonIcon()
local DEFAULT_WIDTH = 680
local DEFAULT_HEIGHT = 540
local cu_settings = nil
local function ShowMinimapButtonDefault()
    return ChatUtils:GetWoWBuild() ~= "RETAIL"
end

local function ApplyDefaults()
    CHUT = CHUT or {}
    if CHUT["BLOCKWORDS"] == nil and IATAB and IATAB["VALUES"] then CHUT["BLOCKWORDS"] = IATAB["VALUES"]["BLOCKWORDS"] end
    ChatUtils:SV(CHUT, "BLOCKWORDS", ChatUtils:GV(CHUT, "BLOCKWORDS", ""))
    ChatUtils:SV(CHUT, "SHOWMINIMAPBUTTON", ChatUtils:GV(CHUT, "SHOWMINIMAPBUTTON", ShowMinimapButtonDefault()))
    if UnitGroupRolesAssigned then ChatUtils:SV(CHUT, "SHOWROLEICON", ChatUtils:GV(CHUT, "SHOWROLEICON", true)) end
    ChatUtils:SV(CHUT, "SHOWCLASSICON", ChatUtils:GV(CHUT, "SHOWCLASSICON", false))
    ChatUtils:SV(CHUT, "STRONGCLASSCOLORS", ChatUtils:GV(CHUT, "STRONGCLASSCOLORS", false))
    ChatUtils:SV(CHUT, "SHOWRACEICON", ChatUtils:GV(CHUT, "SHOWRACEICON", false))
    ChatUtils:SV(CHUT, "SHOWITEMICON", ChatUtils:GV(CHUT, "SHOWITEMICON", true))
    ChatUtils:SV(CHUT, "SHOWGOLDICON", ChatUtils:GV(CHUT, "SHOWGOLDICON", true))
    ChatUtils:SV(CHUT, "SHOWSILVERICON", ChatUtils:GV(CHUT, "SHOWSILVERICON", false))
    ChatUtils:SV(CHUT, "SHOWCOPPERICON", ChatUtils:GV(CHUT, "SHOWCOPPERICON", false))
    ChatUtils:SV(CHUT, "SHOWPLAYERLEVEL", ChatUtils:GV(CHUT, "SHOWPLAYERLEVEL", true))
    ChatUtils:SV(CHUT, "SHOWREALMNAME", ChatUtils:GV(CHUT, "SHOWREALMNAME", true))
    ChatUtils:SV(CHUT, "USESMALLCHANNELNAMES", ChatUtils:GV(CHUT, "USESMALLCHANNELNAMES", true))
    ChatUtils:SV(CHUT, "SHOWGUILDINVITELINKS", ChatUtils:GV(CHUT, "SHOWGUILDINVITELINKS", true))
    ChatUtils:SV(CHUT, "SHOWGROUPINVITELINKS", ChatUtils:GV(CHUT, "SHOWGROUPINVITELINKS", true))
    ChatUtils:SV(CHUT, "BLOCKWORDSENABLED", ChatUtils:GV(CHUT, "BLOCKWORDSENABLED", true))
    ChatUtils:SV(CHUT, "AUTOGUILDINVITE", ChatUtils:GV(CHUT, "AUTOGUILDINVITE", false))
    ChatUtils:SV(CHUT, "GUILDINVITEWORD", ChatUtils:GV(CHUT, "GUILDINVITEWORD", ""))
    ChatUtils:SV(CHUT, "AUTORAIDINVITE", ChatUtils:GV(CHUT, "AUTORAIDINVITE", false))
    ChatUtils:SV(CHUT, "RAIDINVITEWORD", ChatUtils:GV(CHUT, "RAIDINVITEWORD", ""))
    ChatUtils:SV(CHUT, "CHATFADE", ChatUtils:GV(CHUT, "CHATFADE", false))
    ChatUtils:SV(CHUT, "CHATFADETIME", ChatUtils:GV(CHUT, "CHATFADETIME", 60))
    ChatUtils:SV(CHUT, "CHATHISTORY", ChatUtils:GV(CHUT, "CHATHISTORY", true))
    ChatUtils:SV(CHUT, "CHATHISTORYHOURS", ChatUtils:GV(CHUT, "CHATHISTORYHOURS", 24))
end

local function GetCollapsed(key)
    if key == nil then return nil end
    if type(CHUT) ~= "table" then return nil end
    if type(CHUT["COLLAPSED"]) ~= "table" then return nil end
    return CHUT["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
    if key == nil then return end
    if type(CHUT) ~= "table" then return end
    if type(CHUT["COLLAPSED"]) ~= "table" then CHUT["COLLAPSED"] = {} end
    if collapsed then
        CHUT["COLLAPSED"][key] = true
    else
        CHUT["COLLAPSED"][key] = nil
    end
end

local function AddHelpIcon(cb, title, help)
    if cb == nil or cb.Label == nil then return end
    local button = CreateFrame("Button", nil, cb.holder or cb)
    button:SetSize(22, 22)
    button:SetPoint("LEFT", cb.Label, "RIGHT", 6, 0)
    button:SetNormalTexture("Interface\\FriendsFrame\\InformationIcon")
    button:SetHighlightTexture("Interface\\FriendsFrame\\InformationIcon-Highlight", "ADD")
    button:GetHighlightTexture():SetAlpha(0.4)
    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(ChatUtils:Trans(title))
        GameTooltip:AddLine(ChatUtils:Trans(help), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:SetScript("OnHide", function(sel) if GameTooltip:IsOwned(sel) then GameTooltip:Hide() end end)
end

function ChatUtils:ToggleSettings()
    if cu_settings then cu_settings:Toggle() end
end

function ChatUtils:InitSettings()
    ApplyDefaults()
    local savedWidth = ChatUtils:GV(CHUT, "WINDOWWIDTH", DEFAULT_WIDTH)
    if savedWidth < 580 then savedWidth = DEFAULT_WIDTH end
    cu_settings = ChatUtils:CreateUIWindow({
        ["name"] = "ChatUtilsSettings",
        ["pTab"] = {"CENTER"},
        ["width"] = savedWidth,
        ["height"] = ChatUtils:GV(CHUT, "WINDOWHEIGHT", DEFAULT_HEIGHT),
        ["navigation"] = "pages",
        ["navWidth"] = 192,
        ["design"] = ChatUtils:GetDesign(),
        ["minWidth"] = 580,
        ["minHeight"] = 300,
        ["onResize"] = function(width, height)
            ChatUtils:SV(CHUT, "WINDOWWIDTH", width)
            ChatUtils:SV(CHUT, "WINDOWHEIGHT", height)
        end,
        ["getCollapsed"] = function(key) return GetCollapsed(key) end,
        ["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
        ["title"] = format("|T%d:16:16:0:0|t ChatUtils v%s", ICON, ChatUtils:GetVersion())
    })

    cu_settings:SuspendLayout()
    cu_settings:AddSearch()
    cu_settings:AddDiscordFooter("https://discord.gg/tbF4eq4sVf")

    cu_settings:AddCategory({
        ["label"] = "LID_CHATWINDOW",
        ["key"] = "CHATWINDOW",
        ["level"] = 1,
        ["navIcon"] = "Interface\\Icons\\INV_Letter_15",
        ["navSection"] = "LID_NAV_CHAT"
    })

    local chatFadeCb = cu_settings:AddCheckbox({
        ["label"] = "LID_CHATFADE",
        ["search"] = "CHATFADE",
        ["added"] = "2026-11-20",
        ["whatsNew"] = "LID_CHATFADE_DESC",
        ["value"] = ChatUtils:GV(CHUT, "CHATFADE", false),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "CHATFADE", value)
            ChatUtils:UpdateChatFading()
            cu_settings:UpdateDependencies()
        end
    })

    local chatFadeTime = cu_settings:AddSlider({
        ["label"] = "LID_CHATFADETIME",
        ["search"] = "CHATFADETIME",
        ["added"] = "2026-11-20",
        ["value"] = ChatUtils:GV(CHUT, "CHATFADETIME", 60),
        ["min"] = 5,
        ["max"] = 600,
        ["step"] = 5,
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "CHATFADETIME", value)
            ChatUtils:UpdateChatFading()
        end
    })
    cu_settings:AddDependency(chatFadeTime, function() return ChatUtils:GV(CHUT, "CHATFADE", false) end)
    cu_settings:AddRequirement(chatFadeTime, chatFadeCb)

    local chatHistoryCb = cu_settings:AddCheckbox({
        ["label"] = "LID_CHATHISTORY",
        ["search"] = "CHATHISTORY",
        ["added"] = "2026-12-12",
        ["tooltip"] = "LID_CHATHISTORY_DESC",
        ["whatsNew"] = "LID_CHATHISTORY_DESC",
        ["value"] = ChatUtils:GV(CHUT, "CHATHISTORY", true),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "CHATHISTORY", value)
            if ChatUtils.UpdateChatHistory then ChatUtils:UpdateChatHistory() end
            cu_settings:UpdateDependencies()
        end
    })

    local chatHistoryHours = cu_settings:AddSlider({
        ["label"] = "LID_CHATHISTORYHOURS",
        ["search"] = "CHATHISTORYHOURS",
        ["added"] = "2026-12-12",
        ["value"] = ChatUtils:GV(CHUT, "CHATHISTORYHOURS", 24),
        ["min"] = 1,
        ["max"] = 72,
        ["step"] = 1,
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "CHATHISTORYHOURS", value)
            if ChatUtils.PruneChatHistory then ChatUtils:PruneChatHistory() end
        end
    })
    cu_settings:AddDependency(chatHistoryHours, function() return ChatUtils:GV(CHUT, "CHATHISTORY", true) end)
    cu_settings:AddRequirement(chatHistoryHours, chatHistoryCb)

    cu_settings:AddCheckbox({
        ["label"] = "LID_USESMALLCHANNELNAMES",
        ["search"] = "USESMALLCHANNELNAMES",
        ["value"] = ChatUtils:GV(CHUT, "USESMALLCHANNELNAMES", true),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "USESMALLCHANNELNAMES", value)
            ChatUtils:RefreshChatHooks()
        end
    })

    cu_settings:AddCategory({
        ["label"] = "LID_CHARACTER",
        ["key"] = "CHARACTER",
        ["level"] = 1,
        ["navIcon"] = "Interface\\Icons\\Achievement_Character_Human_Male",
        ["navSection"] = "LID_NAV_CHAT"
    })

    if UnitGroupRolesAssigned then
        cu_settings:AddCheckbox({
            ["label"] = "LID_SHOWROLEICON",
            ["search"] = "SHOWROLEICON",
            ["value"] = ChatUtils:GV(CHUT, "SHOWROLEICON", true),
            ["func"] = function(value)
                ChatUtils:SV(CHUT, "SHOWROLEICON", value)
                ChatUtils:RefreshChatHooks()
            end
        })
    end

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWCLASSICON",
        ["search"] = "SHOWCLASSICON",
        ["value"] = ChatUtils:GV(CHUT, "SHOWCLASSICON", false),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "SHOWCLASSICON", value)
            ChatUtils:RefreshChatHooks()
        end
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_STRONGCLASSCOLORS",
        ["search"] = "STRONGCLASSCOLORS",
        ["value"] = ChatUtils:GV(CHUT, "STRONGCLASSCOLORS", false),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "STRONGCLASSCOLORS", value)
            ChatUtils:RefreshChatHooks()
        end
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWRACEICON",
        ["search"] = "SHOWRACEICON",
        ["value"] = ChatUtils:GV(CHUT, "SHOWRACEICON", false),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "SHOWRACEICON", value)
            ChatUtils:RefreshChatHooks()
        end
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWPLAYERLEVEL",
        ["search"] = "SHOWPLAYERLEVEL",
        ["value"] = ChatUtils:GV(CHUT, "SHOWPLAYERLEVEL", true),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "SHOWPLAYERLEVEL", value)
            ChatUtils:RefreshChatHooks()
        end
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWREALMNAME",
        ["search"] = "SHOWREALMNAME",
        ["value"] = ChatUtils:GV(CHUT, "SHOWREALMNAME", true),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "SHOWREALMNAME", value)
            ChatUtils:RefreshChatHooks()
        end
    })

    cu_settings:AddCategory({
        ["label"] = "LID_ITEMMONEY",
        ["key"] = "ITEMMONEY",
        ["level"] = 1,
        ["navIcon"] = "Interface\\Icons\\INV_Misc_Coin_01",
        ["navSection"] = "LID_NAV_DISPLAY"
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWITEMICON",
        ["search"] = "SHOWITEMICON",
        ["value"] = ChatUtils:GV(CHUT, "SHOWITEMICON", true),
        ["func"] = function(value) ChatUtils:SV(CHUT, "SHOWITEMICON", value) end
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWGOLDICON",
        ["search"] = "SHOWGOLDICON",
        ["value"] = ChatUtils:GV(CHUT, "SHOWGOLDICON", true),
        ["func"] = function(value) ChatUtils:SV(CHUT, "SHOWGOLDICON", value) end
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWSILVERICON",
        ["search"] = "SHOWSILVERICON",
        ["value"] = ChatUtils:GV(CHUT, "SHOWSILVERICON", false),
        ["func"] = function(value) ChatUtils:SV(CHUT, "SHOWSILVERICON", value) end
    })

    cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWCOPPERICON",
        ["search"] = "SHOWCOPPERICON",
        ["value"] = ChatUtils:GV(CHUT, "SHOWCOPPERICON", false),
        ["func"] = function(value) ChatUtils:SV(CHUT, "SHOWCOPPERICON", value) end
    })

    cu_settings:AddCategory({
        ["label"] = "LID_FILTER",
        ["key"] = "FILTER",
        ["level"] = 1,
        ["navIcon"] = "Interface\\Icons\\Ability_EyeOfTheOwl",
        ["navSection"] = "LID_NAV_FILTERS"
    })

    local blockwordsEnabledCb = cu_settings:AddCheckbox({
        ["label"] = "LID_BLOCKWORDSENABLED",
        ["search"] = "BLOCKWORDSENABLED",
        ["value"] = ChatUtils:GV(CHUT, "BLOCKWORDSENABLED", true),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "BLOCKWORDSENABLED", value)
            cu_settings:UpdateDependencies()
        end
    })

    local blockwords = CreateFrame("Frame", nil, cu_settings.content)
    blockwords:SetSize(300, 58)
    blockwords.words = {}
    blockwords.rows = {}
    local savedWords = ChatUtils:GV(CHUT, "BLOCKWORDS", "")
    if type(savedWords) == "table" then
        for _, word in ipairs(savedWords) do
            if type(word) == "string" then table.insert(blockwords.words, word) end
        end
    elseif type(savedWords) == "string" then
        for word in string.gmatch(savedWords, "[^,]+") do
            table.insert(blockwords.words, word)
        end
    end

    blockwords.Label = blockwords:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    blockwords.Label:SetPoint("TOPLEFT", 0, 0)
    local buttonTemplate = GameMenuFrame and GameMenuFrame.buttonTemplate or "GameMenuButtonTemplate"
    blockwords.help = CreateFrame("Button", nil, blockwords)
    blockwords.help:SetSize(22, 22)
    blockwords.help:SetPoint("LEFT", blockwords.Label, "RIGHT", 6, 0)
    blockwords.help:SetNormalTexture("Interface\\FriendsFrame\\InformationIcon")
    blockwords.help:SetHighlightTexture("Interface\\FriendsFrame\\InformationIcon-Highlight", "ADD")
    blockwords.help:GetHighlightTexture():SetAlpha(0.4)
    blockwords.help:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText(ChatUtils:Trans("LID_BLOCKWORDS"))
        GameTooltip:AddLine(ChatUtils:Trans("LID_BLOCKWORDS_HELP"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    blockwords.help:SetScript("OnLeave", function() GameTooltip:Hide() end)
    blockwords.help:SetScript("OnHide", function(button) if GameTooltip:IsOwned(button) then GameTooltip:Hide() end end)
    blockwords.add = CreateFrame("Button", nil, blockwords, buttonTemplate)
    blockwords.add:SetSize(120, 22)
    blockwords.add:SetPoint("TOPRIGHT", 0, -20)
    blockwords.add:SetText(ChatUtils:Trans("LID_BLOCKWORDS_ADD"))
    if cu_settings.SkinButton then cu_settings:SkinButton(blockwords.add) end
    blockwords.hint = blockwords:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    blockwords.hint:SetPoint("TOPLEFT", 0, -25)
    blockwords.hint:SetPoint("RIGHT", blockwords.add, "LEFT", -8, 0)
    blockwords.hint:SetJustifyH("LEFT")
    blockwords.hint:SetText(ChatUtils:Trans("LID_BLOCKWORDS_HINT"))
    function blockwords:Save()
        local words = {}
        for _, word in ipairs(self.words) do
            table.insert(words, word)
        end

        ChatUtils:SV(CHUT, "BLOCKWORDS", words)
    end

    function blockwords:ApplyTheme(p)
        p = p or ChatUtils.UI:GetPalette(cu_settings)
        if p == nil then return end
        if self.Label then self.Label:SetTextColor(unpack(p.labelText or p.text)) end
        if self.hint then self.hint:SetTextColor(unpack(p.muted or p.text)) end
        for _, row in ipairs(self.rows) do
            if row.number then row.number:SetTextColor(unpack(p.muted or p.text)) end
        end
    end

    function blockwords:UpdateLabel()
        self.Label:SetText(ChatUtils:Trans("LID_BLOCKWORDS") .. " (" .. #self.words .. "/100)")
        self.add:SetText(ChatUtils:Trans("LID_BLOCKWORDS_ADD"))
        self.hint:SetText(ChatUtils:Trans("LID_BLOCKWORDS_HINT"))
        for _, row in ipairs(self.rows) do
            if row.delete then row.delete:SetText(ChatUtils:Trans("LID_BLOCKWORDS_DELETE")) end
        end
        if self.uiElement then ChatUtils.UI:SetLabel(self.uiElement, ChatUtils:Trans("LID_BLOCKWORDS")) end
    end

    function blockwords:SetEnabled(enabled)
        self.add:SetEnabled(enabled and #self.words < 100)
        for _, row in ipairs(self.rows) do
            if row.delete then row.delete:SetEnabled(enabled) end
            if row.box then
                if enabled then
                    row.box:Enable()
                else
                    row.box:Disable()
                end
            end
        end
    end

    function blockwords:Refresh()
        self.Label:SetText(ChatUtils:Trans("LID_BLOCKWORDS") .. " (" .. #self.words .. "/100)")
        local enabled = ChatUtils:GV(CHUT, "BLOCKWORDSENABLED", true)
        self.add:SetEnabled(enabled and #self.words < 100)
        local p = ChatUtils.UI:GetPalette(cu_settings)
        for index, word in ipairs(self.words) do
            local row = self.rows[index]
            if not row then
                row = CreateFrame("Frame", nil, self)
                row:SetHeight(28)
                row:SetPoint("LEFT", self, "LEFT", 0, 0)
                row:SetPoint("RIGHT", self, "RIGHT", 0, 0)
                row.number = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                row.number:SetPoint("LEFT", 0, 0)
                row.number:SetWidth(28)
                row.number:SetText(index .. ".")
                if p and p.muted then row.number:SetTextColor(unpack(p.muted)) end
                row.delete = CreateFrame("Button", nil, row, buttonTemplate)
                row.delete:SetSize(90, 22)
                row.delete:SetPoint("RIGHT", 0, 0)
                row.delete:SetText(ChatUtils:Trans("LID_BLOCKWORDS_DELETE"))
                if cu_settings.SkinButton then cu_settings:SkinButton(row.delete) end
                row.box = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
                row.box:SetHeight(22)
                row.box:SetPoint("LEFT", 34, 0)
                row.box:SetPoint("RIGHT", row.delete, "LEFT", -12, 0)
                row.box:SetAutoFocus(false)
                if cu_settings.SkinEditBox then cu_settings:SkinEditBox(row.box) end
                row.box:SetScript("OnTextChanged", function(box)
                    if self.refreshing then return end
                    self.words[index] = box:GetText()
                    self:Save()
                end)

                row.box:SetScript("OnEscapePressed", function(box) box:ClearFocus() end)
                row.box:SetScript("OnEnterPressed", function(box) box:ClearFocus() end)
                row.delete:SetScript("OnClick", function()
                    for _, entry in ipairs(self.rows) do
                        entry.box:ClearFocus()
                    end

                    table.remove(self.words, index)
                    self:Save()
                    self:Refresh()
                end)

                self.rows[index] = row
            end

            row:SetPoint("TOP", self, "TOP", 0, -50 - (index - 1) * 28)
            self.refreshing = true
            row.box:SetText(word)
            self.refreshing = false
            row.delete:SetEnabled(enabled)
            if enabled then
                row.box:Enable()
            else
                row.box:Disable()
            end
            row:Show()
        end

        for index = #self.words + 1, #self.rows do
            self.rows[index].box:ClearFocus()
            self.rows[index]:Hide()
        end

        local height = 50 + #self.words * 28
        self:SetHeight(height)
        if self.uiElement then
            self.uiElement.height = height
            cu_settings:Layout()
        end
    end

    blockwords.add:SetScript("OnClick", function()
        if #blockwords.words >= 100 then return end
        table.insert(blockwords.words, "")
        blockwords:Save()
        blockwords:Refresh()
        blockwords.rows[#blockwords.words].box:SetFocus()
    end)

    blockwords:Refresh()
    ChatUtils.UI:Add(cu_settings, blockwords, blockwords:GetHeight(), ChatUtils:Trans("LID_BLOCKWORDS"), true, "BLOCKWORDS")
    cu_settings:AddDependency(blockwords, function() return ChatUtils:GV(CHUT, "BLOCKWORDSENABLED", true) end, 1)
    cu_settings:AddRequirement(blockwords, blockwordsEnabledCb)

    cu_settings:AddCategory({
        ["label"] = "LID_INVITE",
        ["key"] = "INVITE",
        ["level"] = 1,
        ["navIcon"] = "Interface\\Icons\\INV_Misc_GroupNeedMore",
        ["navSection"] = "LID_NAV_SOCIAL"
    })

    cu_settings:AddCategory({
        ["label"] = "LID_INVITELINKS",
        ["key"] = "INVITELINKS",
        ["level"] = 2
    })

    local guildOwner = ChatUtils.GetGuildInviteOwner and ChatUtils:GetGuildInviteOwner()
    local ownsGuildInvite = guildOwner == nil or guildOwner == "ChatUtils"
    if ownsGuildInvite then
        local guildLinks = cu_settings:AddCheckbox({
            ["label"] = "LID_SHOWGUILDINVITELINKS",
            ["search"] = "SHOWGUILDINVITELINKS",
            ["value"] = ChatUtils:GV(CHUT, "SHOWGUILDINVITELINKS", true),
            ["func"] = function(value) ChatUtils:SV(CHUT, "SHOWGUILDINVITELINKS", value) end
        })

        AddHelpIcon(guildLinks, "LID_SHOWGUILDINVITELINKS", "LID_SHOWGUILDINVITELINKS_HELP")
    end

    local groupLinks = cu_settings:AddCheckbox({
        ["label"] = "LID_SHOWGROUPINVITELINKS",
        ["search"] = "SHOWGROUPINVITELINKS",
        ["value"] = ChatUtils:GV(CHUT, "SHOWGROUPINVITELINKS", true),
        ["func"] = function(value) ChatUtils:SV(CHUT, "SHOWGROUPINVITELINKS", value) end
    })

    AddHelpIcon(groupLinks, "LID_SHOWGROUPINVITELINKS", "LID_SHOWGROUPINVITELINKS_HELP")
    cu_settings:AddCategory({
        ["label"] = "LID_KEYWORDINVITE",
        ["key"] = "KEYWORDINVITE",
        ["level"] = 2
    })

    if ownsGuildInvite then
        local guildInvite = cu_settings:AddCheckbox({
            ["label"] = "LID_AUTOGUILDINVITE",
            ["search"] = "AUTOGUILDINVITE",
            ["value"] = ChatUtils:GV(CHUT, "AUTOGUILDINVITE", false),
            ["func"] = function(value)
                ChatUtils:SV(CHUT, "AUTOGUILDINVITE", value)
                cu_settings:UpdateDependencies()
            end
        })

        AddHelpIcon(guildInvite, "LID_AUTOGUILDINVITE", "LID_AUTOGUILDINVITE_HELP")
        local guildWord = cu_settings:AddEditbox({
            ["label"] = "LID_GUILDINVITEWORD",
            ["search"] = "GUILDINVITEWORD",
            ["value"] = ChatUtils:GV(CHUT, "GUILDINVITEWORD", ""),
            ["func"] = function(value) ChatUtils:SV(CHUT, "GUILDINVITEWORD", value) end
        })
        cu_settings:AddDependency(guildWord, function() return ChatUtils:GV(CHUT, "AUTOGUILDINVITE", false) end)
        cu_settings:AddRequirement(guildWord, guildInvite)
    end

    local raidInvite = cu_settings:AddCheckbox({
        ["label"] = "LID_AUTORAIDINVITE",
        ["search"] = "AUTORAIDINVITE",
        ["value"] = ChatUtils:GV(CHUT, "AUTORAIDINVITE", false),
        ["func"] = function(value)
            ChatUtils:SV(CHUT, "AUTORAIDINVITE", value)
            cu_settings:UpdateDependencies()
        end
    })

    AddHelpIcon(raidInvite, "LID_AUTORAIDINVITE", "LID_AUTORAIDINVITE_HELP")

    local raidWord = cu_settings:AddEditbox({
        ["label"] = "LID_RAIDINVITEWORD",
        ["search"] = "RAIDINVITEWORD",
        ["value"] = ChatUtils:GV(CHUT, "RAIDINVITEWORD", ""),
        ["func"] = function(value) ChatUtils:SV(CHUT, "RAIDINVITEWORD", value) end
    })
    cu_settings:AddDependency(raidWord, function() return ChatUtils:GV(CHUT, "AUTORAIDINVITE", false) end)
    cu_settings:AddRequirement(raidWord, raidInvite)

    cu_settings:AddCategory({
        ["label"] = "LID_GENERAL",
        ["key"] = "GENERAL",
        ["level"] = 1,
        ["navIcon"] = "Interface\\Icons\\Trade_Engineering",
        ["navSection"] = "LID_NAV_ADDON"
    })

    cu_settings:AddAddonGeneralSettings({
        ["getDB"] = function() return CHUT end,
        ["mmBtnName"] = "ChatUtils",
        ["mmBtnKey"] = "SHOWMINIMAPBUTTON",
        ["mmBtnDefault"] = ShowMinimapButtonDefault(),
        ["compKey"] = "ADDONCOMPARTMENT",
        ["designAdded"] = "2026-12-28",
        ["compAdded"] = "2026-12-28",
        ["whatsNew"] = ChatUtils.WhatsNew,
        ["whatsNewAdded"] = "2026-11-20"
    })

    cu_settings:UpdateDependencies()
    cu_settings:ResumeLayout()
end

local chutSetup = CreateFrame("FRAME", "chutSetup")
ChatUtils:RegisterEvent(chutSetup, "PLAYER_LOGIN")
chutSetup:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        CHUT = CHUT or {}
        ChatUtils:SetVersion()
        ChatUtils:AddSlash("chut", ChatUtils.ToggleSettings)
        ChatUtils:AddSlash("chatutils", ChatUtils.ToggleSettings)
        ChatUtils:SetAddonOutput()
        ChatUtils:InitLanguage({
            ["getDB"] = function() return CHUT end,
            ["key"] = "LANGUAGE"
        })
        ChatUtils:InitAddonDesign({
            ["getDB"] = function() return CHUT end,
            ["key"] = "DESIGN",
            ["default"] = "modern"
        })
        ChatUtils:CreateMinimapButton({
            ["name"] = "ChatUtils",
            ["icon"] = ICON,
            ["dbtab"] = CHUT,
            ["dbkey"] = "SHOWMINIMAPBUTTON",
            ["addoncompEnabled"] = ChatUtils:GV(CHUT, "ADDONCOMPARTMENT", true),
            ["vTT"] = {{format("|T%d:16:16:0:0|t ChatUtils", ICON), "v" .. ChatUtils:GetVersion()}, {ChatUtils:Trans("LID_LEFTCLICK"), ChatUtils:Trans("LID_OPENSETTINGS")}, {ChatUtils:Trans("LID_RIGHTCLICK"), ChatUtils:Trans("LID_OPENSETTINGS")}, {ChatUtils:Trans("LID_SHIFTRIGHTCLICK"), ChatUtils:Trans("LID_HIDEMINIMAPBUTTON")}},
            ["funcL"] = function() ChatUtils:ToggleSettings() end,
            ["funcR"] = function() ChatUtils:ToggleSettings() end,
            ["funcSR"] = function()
                ChatUtils:SV(CHUT, "SHOWMINIMAPBUTTON", false)
                ChatUtils:HideMMBtn("ChatUtils")
                if cu_settings then cu_settings:SyncMMBtn("ChatUtils", false) end
                ChatUtils:MSG("Minimap Button is now hidden.")
            end
        })

        CHUT["WHATSNEW"] = CHUT["WHATSNEW"] or {}
        ChatUtils.WhatsNew = ChatUtils:CreateUIWhatsNew({
            ["name"] = "ChatUtilsWhatsNew",
            ["title"] = format("|T%d:16:16:0:0|t ChatUtils v%s", ICON, ChatUtils:GetVersion()),
            ["db"] = CHUT["WHATSNEW"],
            ["since"] = "2026-11-20",
            ["getSettings"] = function() return cu_settings end
        })

        ChatUtils:InitSettings()
        ChatUtils:Init()
        C_Timer.After(2, function()
            if not InCombatLockdown() and ChatUtils.WhatsNew then ChatUtils.WhatsNew:ShowIfNew() end
        end)
    end
end)
