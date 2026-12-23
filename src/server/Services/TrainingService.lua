--!strict
-- Ten-stage server-authoritative AI training progression.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))
local TrainingService = {}
local names = {"Basic Neural Core","Adaptive Neural Network","Deep Learning Matrix","Computer Vision Engine","Conversational Intelligence","Autonomous Agent Core","Multi-Agent Swarm","Quantum-Inspired Processor","Superintelligence Matrix","Ultimate AI Core"}
local busy: {[Player]: boolean} = {}
local function updateProduction(player: Player)
    local level = player:GetAttribute("UpgradeLevel") or 0
    local workers = player:GetAttribute("WorkerCount") or 0
    local gen = player:GetAttribute("AIGeneration") or 1
    local shopBonus = player:GetAttribute("ShopProductionBonus") or 0
    local base = Config.StartingProduction + level * Config.UpgradeBonus + workers * Config.WorkerProductionBonus + shopBonus
    local dc = player:GetAttribute("DataCenterUnlocked") == true and Config.DataCenterProductionMultiplier or 1
    player:SetAttribute("Production", math.floor(base * (1 + (gen - 1) * Config.GenerationProductionBonus) * dc))
end
function TrainingService.BindPlayer(player: Player, plot)
    if player:GetAttribute("AIGeneration") == nil then player:SetAttribute("AIGeneration", 1) end
    player:SetAttribute("AITraining", false)
    local prompt = plot.TrainingPrompt
    local function refresh()
        local gen = player:GetAttribute("AIGeneration") or 1
        if gen >= Config.MaxAIGeneration then
            prompt.ActionText = "GEN 10 COMPLETE"; prompt.ObjectText = "Ultimate AI achieved"
        elseif busy[player] then
            prompt.ActionText = "TRAINING IN PROGRESS"
        else
            prompt.ActionText = "Train Gen " .. tostring(gen + 1)
            prompt.ObjectText = names[gen + 1] .. " | " .. tostring(Config.TrainingDuration) .. "s"
        end
    end
    refresh()
    prompt.Triggered:Connect(function(who)
        if who ~= player or not AntiCheatService.ValidatePrompt(player, prompt, "AITraining", 1) or busy[player] then return end
        local gen = player:GetAttribute("AIGeneration") or 1
        if gen >= Config.MaxAIGeneration then return end
        if player:GetAttribute("CablesConnected") ~= true or player:GetAttribute("CoolingOnline") ~= true then return end
        if player:GetAttribute("PowerTripped") == true or player:GetAttribute("Overheated") == true or player:GetAttribute("ServerFault") == true then return end
        if (player:GetAttribute("PowerEfficiency") or 0) < Config.MinimumTrainingPowerEfficiency then return end
        if (player:GetAttribute("PowerCapacity") or 0) < (player:GetAttribute("PowerDemand") or math.huge) then return end
        if player:GetAttribute("HardwareReady") ~= true or (player:GetAttribute("CableLinks") or 0) < 4 then return end
        local datasetSize = player:GetAttribute("DatasetSize") or Config.DatasetStartingSize
        if datasetSize < 10 then return end
        local modules = player:GetAttribute("ComputeModules") or 0
        if modules < 1 then return end
        local cash = EconomyService.GetCash(player)
        local cost = math.floor(Config.TrainingBaseCost * (Config.TrainingCostMultiplier ^ (gen - 1)))
        if not cash or cash.Value < cost then return end
        cash.Value -= cost
        player:SetAttribute("ComputeModules", modules - 1)
        busy[player] = true
        player:SetAttribute("AITraining", true)
        player:SetAttribute("DatasetSize", math.max(0, (player:GetAttribute("DatasetSize") or Config.DatasetStartingSize) - 10))
        player:SetAttribute("AITrainingProgress", 0)
        player:SetAttribute("TrainingPausedReason", "")
        refresh()
        local workedSeconds = 0
        local lastTick = os.clock()
        task.spawn(function()
            while player.Parent and busy[player] and workedSeconds < Config.TrainingDuration do
                task.wait(1)
                local now = os.clock()
                local delta = math.max(0, now - lastTick)
                lastTick = now

                local tripped = player:GetAttribute("PowerTripped") == true
                local overheated = player:GetAttribute("Overheated") == true
                local efficiency = player:GetAttribute("PowerEfficiency") or 0
                local capacity = player:GetAttribute("PowerCapacity") or 0
                local demand = player:GetAttribute("PowerDemand") or math.huge
                local reason = nil

                if tripped then
                    reason = "POWER BREAKER TRIPPED"
                elseif overheated then
                    reason = "PAUSED • SYSTEM OVERHEATED"
                elseif capacity < demand then
                    reason = "PAUSED • INSUFFICIENT POWER"
                elseif efficiency < Config.MinimumTrainingPowerEfficiency then
                    reason = "PAUSED • LOW POWER EFFICIENCY"
                elseif player:GetAttribute("CoolingOnline") ~= true then
                    reason = "PAUSED • COOLING OFFLINE"
                elseif (player:GetAttribute("DatasetSize") or 0) < 1 then
                    reason = "PAUSED • DATASET EMPTY"
                elseif player:GetAttribute("ServerFault") == true then
                    reason = "PAUSED • SERVER MAINTENANCE REQUIRED"
                elseif player:GetAttribute("HardwareReady") ~= true or (player:GetAttribute("CableLinks") or 0) < 4 then
                    reason = "PAUSED • HARDWARE / CABLE FAULT"
                end

                player:SetAttribute("TrainingPausedReason", reason or "")
                if not reason then
                    workedSeconds += delta * math.clamp(efficiency, 0, 1)
                end
                player:SetAttribute("AITrainingProgress", math.clamp(math.floor((workedSeconds / Config.TrainingDuration) * 100), 0, 99))
            end

            if player.Parent and busy[player] then
                local nextGeneration = math.min(Config.MaxAIGeneration, gen + 1)
                local hardwareScore = player:GetAttribute("HardwarePerformance") or 0
                local datasetQuality = player:GetAttribute("DatasetQuality") or Config.DatasetQualityBase
                local researcherBonus = player:GetAttribute("ResearcherEfficiency") or 0
                local qualityGain = math.clamp(3 + hardwareScore * 0.08 + datasetQuality * 0.035 + researcherBonus, 3, 18)
                player:SetAttribute("ModelQuality", math.clamp((player:GetAttribute("ModelQuality") or 0) + qualityGain, 0, 100))
                player:SetAttribute("AIGeneration", nextGeneration)
                player:SetAttribute("AITraining", false)
                player:SetAttribute("AITrainingProgress", 100)
                player:SetAttribute("TrainingPausedReason", "")
                updateProduction(player)
                if gen + 1 == Config.MaxAIGeneration and (player:GetAttribute("UpgradeLevel") or 0) >= Config.MaxUpgradeLevel then
                    player:SetAttribute("DataCenterUnlocked", true)
                    if plot.DataCenter then
                        plot.DataCenter:SetAttribute("Unlocked", true)
                        for _, item in ipairs(plot.DataCenter:GetDescendants()) do
                            if item:IsA("BasePart") then item.Transparency = 0 end
                        end
                    end
                end
            end
            busy[player] = nil
            if player.Parent then refresh() end
        end)
    end)
end
return TrainingService
