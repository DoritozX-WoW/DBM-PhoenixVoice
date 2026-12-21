-- No files or saved variables are injected into the official addon.
local _, ns = ...
local raid = "DBM-Raids-Forever"
local slot = "DBMFOREVERPOSITION"
local listener = CreateFrame("Frame")
local installed, handler = false, nil
local function info(text) print("|cff6ae5d0DBM 凤凰之翼|r  " .. text) end
local function dispatch(msg)
    if not installed then
        if InCombatLockdown() then
            info("无限团本模块尚未载入，脱战后再试。")
            return
        end
        -- Manual test in town. Go through DBM to load the user's profile and GUI.
        if DBM.LoadModByName and not C_AddOns.IsAddOnLoaded(raid) then
            DBM:LoadModByName(raid, true)
        end
    end
    if handler then return handler(msg or "") end
    if installed then
        info("当前客户端缺少点名语音接口，已跳过点名注册。")
    else
        info("请检查 DBM 团队副本（无限）是否安装并启用。")
    end
end

local function attach()
    if installed then return end
    installed = true
    listener:UnregisterEvent("ADDON_LOADED")
    -- A legacy copy embedded in the raid addon owns the same command.
    local legacy = SlashCmdList[slot]
    if legacy and legacy ~= dispatch then
        handler = legacy
        return
    end
    local um = DBM:GetModByName("Umbrinoth")
    -- If this addon loaded after DBM initialized the profile, preserve existing overrides.
    local saved = {}
    if um and um.Options then
        for key, value in pairs(um.Options) do saved[key] = value end
    end
    ns.attachOpeners(um)
    if um and um.Options then
        for key, value in pairs(saved) do um.Options[key] = value end
    end
    if C_UnitAuras and C_UnitAuras.AddAuraSound and C_UnitAuras.RemoveAuraSound
        and Enum and Enum.UnitAuraSoundTrigger then
        handler = ns.attachCalls(um)
    end
end

if not SlashCmdList[slot] then
    SLASH_DBMFOREVERPOSITION1 = "/dbmpos"
    SlashCmdList[slot] = dispatch
end
-- Synchronous ADDON_LOADED runs after all encounter definitions and before
-- DBM:LoadModOptions, including when opening the encounter settings manually.
listener:SetScript("OnEvent", function(_, _, name)
    if name == raid then attach() end
end)
listener:RegisterEvent("ADDON_LOADED")
if C_AddOns.IsAddOnLoaded(raid) then attach() end
