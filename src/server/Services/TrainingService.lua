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
        if player:GetAttribute("HardwareReady") ~= true or (player:GetAttribute("CableLinks") or 0) < 4 then return end
        local modules = player:GetAttribute("ComputeModules") or 0
        if modules < 1 then return end
        local cash = EconomyService.GetCash(player)
        local cost = math.floor(Config.TrainingBaseCost * (Config.TrainingCostMultiplier ^ (gen - 1)))
        if not cash or cash.Value < cost then return end
        cash.Value -= cost
        player:SetAttribute("ComputeModules", modules - 1)
        busy[player] = true
        player:SetAttribute("AITraining", true)
        player:SetAttribute("AITrainingProgress", 0)
        refresh()
        local trainingStarted = os.clock()
        task.spawn(function()
            while player.Parent and busy[player] do
                local elapsed = os.clock() - trainingStarted
                player:SetAttribute("AITrainingProgress", math.clamp(math.floor((elapsed / Config.TrainingDuration) * 100), 0, 99))
                if elapsed >= Config.TrainingDuration then break end
                task.wait(1)
            end
        end)
        task.delay(Config.TrainingDuration, function()
            if player.Parent then
                player:SetAttribute("AIGeneration", math.min(Config.MaxAIGeneration, gen + 1))
                player:SetAttribute("AITraining", false)
                player:SetAttribute("AITrainingProgress", 100)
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
