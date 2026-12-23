--!strict
-- Server-authoritative research upgrades and final data-center unlock.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))

local UpgradeService = {}
local manualCooldowns: {[Player]: number} = {}

local function upgradeCost(level: number): number
    return math.floor(Config.FirstUpgradeCost * (Config.UpgradeCostMultiplier ^ level))
end

function UpgradeService.BindPlayer(player: Player, plot)
    local prompt: ProximityPrompt = plot.UpgradePrompt
    local function refreshPrompt()
        local level = player:GetAttribute("UpgradeLevel") or 0
        if level >= Config.MaxUpgradeLevel then
            prompt.ActionText = "MAX RESEARCH"
            prompt.ObjectText = "Data Center Unlocked"
        else
            prompt.ActionText = "Upgrade ($" .. upgradeCost(level) .. ")"
        end
    end
    refreshPrompt()

    prompt.Triggered:Connect(function(triggeringPlayer)
        if triggeringPlayer ~= player or not AntiCheatService.ValidatePrompt(player, prompt, "ResearchUpgrade", 0.4) then return end
        local level = player:GetAttribute("UpgradeLevel")
        if typeof(level) ~= "number" then level = 0 end
        if level >= Config.MaxUpgradeLevel then return end
        local cash = EconomyService.GetCash(player)
        if not cash then return end
        local cost = upgradeCost(level)
        if cash.Value < cost then return end

        cash.Value -= cost
        level += 1
        player:SetAttribute("UpgradeLevel", level)
        if level >= Config.DataCenterUnlockLevel and (player:GetAttribute("AIGeneration") or 1) >= Config.MaxAIGeneration then
            player:SetAttribute("DataCenterUnlocked", true)
            PlotService.UnlockDataCenter(player)
        end

        local workers = player:GetAttribute("WorkerCount") or 0
        local generation = player:GetAttribute("AIGeneration") or 1
        local shopBonus = player:GetAttribute("ShopProductionBonus") or 0
        local baseProduction = Config.StartingProduction + level * Config.UpgradeBonus + workers * Config.WorkerProductionBonus + shopBonus
        local multiplier = (1 + (generation - 1) * Config.GenerationProductionBonus) * (player:GetAttribute("DataCenterUnlocked") and Config.DataCenterProductionMultiplier or 1)
        player:SetAttribute("Production", math.floor(baseProduction * multiplier))
        refreshPrompt()
    end)

    plot.GeneratorPrompt.Triggered:Connect(function(triggeringPlayer)
        if triggeringPlayer ~= player or not AntiCheatService.ValidatePrompt(player, plot.GeneratorPrompt, "ManualGenerator", 0.2) then return end
        player:SetAttribute("ManualOperations", (player:GetAttribute("ManualOperations") or 0) + 1)
    end)
end

return UpgradeService
