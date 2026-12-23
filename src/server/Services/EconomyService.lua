--!strict
-- Server-authoritative cash and passive production.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local EconomyService = {}

function EconomyService.SetupPlayer(player: Player, savedData)
    if player:FindFirstChild("leaderstats") then return end
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    local cash = Instance.new("IntValue")
    cash.Name = "Cash"
    cash.Value = savedData and savedData.Cash or Config.StartingCash
    cash.Parent = leaderstats
    local upgrades = savedData and savedData.UpgradeLevel or 0
    local workers = savedData and savedData.WorkerCount or 0
    local generation = savedData and savedData.AIGeneration or 1
    local powerLevel = savedData and savedData.PowerLevel or 0
    player:SetAttribute("UpgradeLevel", upgrades)
    player:SetAttribute("WorkerCount", workers)
    player:SetAttribute("AIGeneration", generation)
    player:SetAttribute("PowerLevel", powerLevel)
    for _, key in ipairs({"HardwareParts","PatchCables","BestModelScore","LastModelScore"}) do player:SetAttribute(key, savedData and savedData[key] or 0) end
    player:SetAttribute("LastModelGrade", savedData and savedData.LastModelGrade or "")
    player:SetAttribute("ModelName", savedData and savedData.ModelName or Config.DefaultAIModelName)
    player:SetAttribute("ModelNameConfirmed", savedData and savedData.ModelNameConfirmed == true or false)
    player:SetAttribute("ModelQuality", savedData and savedData.ModelQuality or 0)
    player:SetAttribute("DatasetSize", savedData and savedData.DatasetSize or Config.DatasetStartingSize)
    player:SetAttribute("DatasetQuality", savedData and savedData.DatasetQuality or Config.DatasetQualityBase)
    player:SetAttribute("ServerHealth", savedData and savedData.ServerHealth or Config.ServerHealthMax)
    player:SetAttribute("ActiveContract", false)
    player:SetAttribute("ContractCooldown", 0)
    player:SetAttribute("PowerEfficiency", 1)
    player:SetAttribute("Heat", Config.BaseHeat)
    player:SetAttribute("Overheated", false)
    player:SetAttribute("ComputeModules", savedData and savedData.ComputeModules or 0)
    player:SetAttribute("CableSpools", savedData and savedData.CableSpools or 0)
    player:SetAttribute("CoolingUnits", savedData and savedData.CoolingUnits or 0)
    player:SetAttribute("CablesConnected", savedData and savedData.CablesConnected == true or false)
    player:SetAttribute("CoolingOnline", savedData and savedData.CoolingOnline == true or false)
    player:SetAttribute("DataCenterUnlocked", savedData and savedData.DataCenterUnlocked == true or false)
    player:SetAttribute("ShopProductionBonus", 0)
    player:SetAttribute("ShopPurchasedCount", 0)
    player:SetAttribute("ManualOperations", 0)
    local base = Config.StartingProduction + upgrades * Config.UpgradeBonus + workers * Config.WorkerProductionBonus
    local multiplier = 1 + (generation - 1) * Config.GenerationProductionBonus
    local dcMultiplier = player:GetAttribute("DataCenterUnlocked") and Config.DataCenterProductionMultiplier or 1
    player:SetAttribute("Production", math.floor(base * multiplier * dcMultiplier))
end

function EconomyService.GetCash(player: Player): IntValue?
    local leaderstats = player:FindFirstChild("leaderstats")
    local cash = leaderstats and leaderstats:FindFirstChild("Cash")
    if cash and cash:IsA("IntValue") then return cash end
    return nil
end

function EconomyService.StartProduction()
    task.spawn(function()
        while true do
            task.wait(Config.ProductionTickSeconds)
            for _, player in ipairs(Players:GetPlayers()) do
                local cash = EconomyService.GetCash(player)
                local production = player:GetAttribute("Production")
                if cash and typeof(production) == "number" then
                    local efficiency = player:GetAttribute("PowerEfficiency") or 1
                    local reliability = player:GetAttribute("ReliabilityMultiplier") or 1
                    cash.Value += math.max(0, math.floor(production * math.clamp(efficiency, 0.1, 1) * math.clamp(reliability, 0.25, 1)))
                end
            end
        end
    end)
end

return EconomyService
