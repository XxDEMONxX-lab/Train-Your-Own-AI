--!strict
-- Server-authoritative electricity capacity, demand, thermal load and cooling.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))
local EnergyService = {}
local bound: {[Player]: boolean} = {}
local playerPlots: {[Player]: any} = {}

local function refresh(player: Player, advanceThermal: boolean?)
    local level = player:GetAttribute("PowerLevel") or 0
    local generation = player:GetAttribute("AIGeneration") or 1
    local workers = player:GetAttribute("WorkerCount") or 0
    local stage = player:GetAttribute("NetworkStage") or 1
    local shopCount = player:GetAttribute("ShopPurchasedCount") or 0
    local capacity = Config.BasePowerCapacity + level * Config.PowerCapacityPerLevel + (stage - 1) * 12
    local training = player:GetAttribute("AITraining") == true
    local demand = 8 + generation * 5 + workers * 2 + shopCount * 4
    if training then demand += Config.TrainingPowerDemand end
    local efficiency = math.clamp(capacity / math.max(demand, 1), 0.25, 1)
    if player:GetAttribute("PowerTripped") == true then efficiency = 0.1 end
    local heat = player:GetAttribute("Heat") or Config.BaseHeat
    if advanceThermal == true then
        if demand > capacity then
            heat += ((demand - capacity) / math.max(capacity, 1)) * Config.HeatPerPowerDeficit
        else
            heat += generation * 0.12
        end
        if training then heat += Config.TrainingHeatPerTick end
        if player:GetAttribute("CoolingOnline") == true then
            heat -= Config.CoolingHeatReduction
        else
            heat -= 1.5
        end
        heat = math.clamp(heat, 0, 120)
    end
    local overheated = player:GetAttribute("Overheated") == true
    if heat >= Config.OverheatThreshold then overheated = true end
    if heat <= Config.OverheatThreshold - 25 then overheated = false end
    if overheated then efficiency = math.min(efficiency, 0.35) end
    if player:GetAttribute("PowerTripped") == true then efficiency = 0.1 end
    player:SetAttribute("PowerCapacity", capacity)
    player:SetAttribute("PowerDemand", demand)
    player:SetAttribute("PowerEfficiency", efficiency)
    player:SetAttribute("Heat", heat)
    player:SetAttribute("Overheated", overheated)
    local plot = playerPlots[player]
    if plot and plot.PowerGenerator then
        plot.PowerGenerator.Color = overheated and Color3.fromRGB(210, 45, 55) or (demand > capacity and Color3.fromRGB(220, 145, 45) or Color3.fromRGB(55, 145, 105))
        local indicator = plot.PowerGenerator:FindFirstChild("GridIndicator") :: PointLight?
        if not indicator then
            indicator = Instance.new("PointLight")
            indicator.Name = "GridIndicator"
            indicator.Range = 13
            indicator.Brightness = 1.2
            indicator.Parent = plot.PowerGenerator
        end
        indicator.Color = overheated and Color3.fromRGB(255, 45, 55) or (demand > capacity and Color3.fromRGB(255, 175, 55) or Color3.fromRGB(70, 255, 165))
    end
    if plot and plot.CoolingPrompt then
        local cooler = plot.CoolingPrompt.Parent
        if cooler and cooler:IsA("BasePart") then
            cooler.Color = player:GetAttribute("CoolingOnline") == true and Color3.fromRGB(35, 155, 190) or Color3.fromRGB(85, 90, 105)
        end
    end
end

function EnergyService.BindPlayer(player: Player, plot)
    if bound[player] then return end
    bound[player] = true
    playerPlots[player] = plot
    if player:GetAttribute("PowerLevel") == nil then player:SetAttribute("PowerLevel", 0) end
    local prompt: ProximityPrompt = plot.PowerPrompt
    local function updatePrompt()
        local level = player:GetAttribute("PowerLevel") or 0
        prompt.ActionText = level >= Config.MaxPowerLevel and "POWER GRID MAX" or ("Upgrade ($" .. math.floor(Config.PowerUpgradeBaseCost * Config.PowerUpgradeCostMultiplier ^ level) .. ")")
    end
    updatePrompt()
    prompt.Triggered:Connect(function(who)
        if who ~= player or not AntiCheatService.ValidatePrompt(player, prompt, "PowerUpgrade", 1) then return end
        local level = player:GetAttribute("PowerLevel") or 0
        if level >= Config.MaxPowerLevel then return end
        local cost = math.floor(Config.PowerUpgradeBaseCost * Config.PowerUpgradeCostMultiplier ^ level)
        local cash = EconomyService.GetCash(player)
        if not cash or cash.Value < cost then return end
        cash.Value -= cost
        player:SetAttribute("PowerLevel", level + 1)
        updatePrompt()
        refresh(player)
    end)
    for _, key in ipairs({"PowerLevel","AIGeneration","WorkerCount","NetworkStage","ShopPurchasedCount","CoolingOnline","AITraining","PowerTripped"}) do
        player:GetAttributeChangedSignal(key):Connect(function() refresh(player) end)
    end
    refresh(player)
end

function EnergyService.Start()
    task.spawn(function()
        while true do
            task.wait(Config.HeatTickSeconds)
            for _, player in ipairs(Players:GetPlayers()) do
                if bound[player] and player:GetAttribute("AIUltimateReady") == true then refresh(player, true) end
            end
        end
    end)
    Players.PlayerRemoving:Connect(function(player) bound[player] = nil; playerPlots[player] = nil end)
end
return EnergyService
