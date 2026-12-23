--!strict
-- Server-authoritative redeem codes. Rewards and code definitions never come from the client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))

local RedeemCodeService = {}
local remote: RemoteEvent
local initialized = false
local redeemedThisSession: {[Player]: {[string]: boolean}} = {}

-- Change rewards here to add, update or retire codes.
local CODES = {
    BUILD2026 = {Cash = 2500},
    AIULTIMATE = {Cash = 5000, ComputeModules = 5, CableSpools = 3, CoolingUnits = 3},
    DATACENTER = {Cash = 10000, ComputeModules = 10},
    NEURALBOOST = {Cash = 3500, ComputeModules = 2},
    POWERUP = {Cash = 4000, CoolingUnits = 4},
    WORKFORCE = {Cash = 6000, ComputeModules = 5, CableSpools = 2},
    SERVERSTACK = {Cash = 8000, ComputeModules = 8, CableSpools = 4, CoolingUnits = 4},
    ULTIMATE2026 = {Cash = 15000, ComputeModules = 12, CableSpools = 8, CoolingUnits = 8},
}

local function send(player: Player, message: string, success: boolean)
    if remote and player.Parent then remote:FireClient(player, "Result", message, success) end
end

local function redeem(player: Player, rawCode: any)
    if player:GetAttribute("AIUltimateReady") ~= true then
        send(player, "Your profile is still loading. Try again shortly.", false)
        return
    end
    if not PlayerDataService.IsPersistenceAvailable(player) then
        send(player, "Redeem codes are temporarily unavailable because your save could not load safely.", false)
        return
    end
    if not AntiCheatService.AllowRemote(player, "RedeemCode", 4, 10) then return end
    if typeof(rawCode) ~= "string" or #rawCode < 1 or #rawCode > 32 then
        send(player, "Enter a valid code.", false)
        return
    end

    local code = string.upper(string.gsub(rawCode, "%s+", ""))
    local reward = CODES[code]
    if not reward then
        send(player, "Invalid or expired redeem code.", false)
        return
    end

    local redeemed = redeemedThisSession[player]
    if not redeemed then
        redeemed = {}
        for _, usedCode in ipairs(PlayerDataService.GetRedeemedCodes(player)) do
            redeemed[usedCode] = true
        end
        redeemedThisSession[player] = redeemed
    end
    if redeemed[code] then
        send(player, "You have already redeemed this code.", false)
        return
    end

    local cash = EconomyService.GetCash(player)
    if not cash then
        send(player, "Your cash account is unavailable. Try again.", false)
        return
    end

    for _, key in ipairs({"ComputeModules", "CableSpools", "CoolingUnits"}) do
        local amount = reward[key] or 0
        local current = player:GetAttribute(key) or 0
        if amount < 0 or current + amount > 100000 then
            send(player, "Your inventory is full. Make room before redeeming.", false)
            return
        end
    end
    local cashReward = reward.Cash or 0
    if cashReward < 0 or cash.Value + cashReward > 2000000000 then
        send(player, "Your cash balance is too high to receive this reward.", false)
        return
    end

    -- Tell the economy auditor this cash increase was granted by trusted server code.
    if cashReward > 0 then AntiCheatService.RegisterCashReward(player, cashReward) end
    cash.Value += cashReward
    for _, key in ipairs({"ComputeModules", "CableSpools", "CoolingUnits"}) do
        local amount = reward[key] or 0
        if amount > 0 then player:SetAttribute(key, (player:GetAttribute(key) or 0) + amount) end
    end

    redeemed[code] = true
    local history = PlayerDataService.GetRedeemedCodes(player)
    table.insert(history, code)
    PlayerDataService.SetRedeemedCodes(player, history)

    local parts = {}
    if cashReward > 0 then table.insert(parts, "$" .. tostring(cashReward)) end
    for _, key in ipairs({"ComputeModules", "CableSpools", "CoolingUnits"}) do
        local amount = reward[key] or 0
        if amount > 0 then table.insert(parts, tostring(amount) .. " " .. key) end
    end
    send(player, "Code redeemed! Reward: " .. table.concat(parts, ", ") .. ".", true)
end

function RedeemCodeService.Init()
    if initialized then return end
    initialized = true
    local folder = ReplicatedStorage:FindFirstChild("AIUltimateRemotes")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "AIUltimateRemotes"
        folder.Parent = ReplicatedStorage
    end
    local existing = folder:FindFirstChild("RedeemCode")
    if existing and existing:IsA("RemoteEvent") then
        remote = existing
    else
        remote = Instance.new("RemoteEvent")
        remote.Name = "RedeemCode"
        remote.Parent = folder
    end
    remote.OnServerEvent:Connect(redeem)
    Players.PlayerRemoving:Connect(function(player) redeemedThisSession[player] = nil end)
end

return RedeemCodeService
