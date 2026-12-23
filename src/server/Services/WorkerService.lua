--!strict
-- Workforce hiring and automated production contribution.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))

local WorkerService = {}

local function workerCost(count: number): number
    return math.floor(Config.WorkerBaseCost * (Config.WorkerCostMultiplier ^ count))
end

local function refreshProduction(player: Player)
    local level = player:GetAttribute("UpgradeLevel") or 0
    local workers = player:GetAttribute("WorkerCount") or 0
    local dataCenter = player:GetAttribute("DataCenterUnlocked") == true
    local generation = player:GetAttribute("AIGeneration") or 1
    local shopBonus = player:GetAttribute("ShopProductionBonus") or 0
    local base = Config.StartingProduction + level * Config.UpgradeBonus + workers * Config.WorkerProductionBonus + shopBonus
    local total = base * (1 + (generation - 1) * Config.GenerationProductionBonus)
    if dataCenter then total *= Config.DataCenterProductionMultiplier end
    player:SetAttribute("Production", math.floor(total))
end

local function createWorkerVisual(plot, workerIndex: number)
    local origin = plot.Origin
    local folder = plot.Model:FindFirstChild("HiredWorkers")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "HiredWorkers"
        folder.Parent = plot.Model
    end

    local x = -24 + ((workerIndex - 1) % 6) * 9
    local z = 7 + math.floor((workerIndex - 1) / 6) * 9
    local model = Instance.new("Model")
    model.Name = "Worker_" .. workerIndex
    model.Parent = folder

    local body = Instance.new("Part")
    body.Name = "WorkerBody"
    body.Size = Vector3.new(2.2, 3.2, 1.3)
    body.Position = origin + Vector3.new(x, 3.1, z)
    body.Anchored = true
    body.Material = Enum.Material.Metal
    body.Color = Color3.fromRGB(35, 75, 105)
    body.Parent = model

    local head = Instance.new("Part")
    head.Name = "WorkerHead"
    head.Shape = Enum.PartType.Ball
    head.Size = Vector3.new(1.6, 1.6, 1.6)
    head.Position = body.Position + Vector3.new(0, 2.25, 0)
    head.Anchored = true
    head.Material = Enum.Material.Neon
    head.Color = Config.Colors.Cyan
    head.Parent = model

    local light = Instance.new("PointLight")
    light.Color = Config.Colors.Cyan
    light.Range = 8
    light.Brightness = 0.6
    light.Parent = head
end

function WorkerService.BindPlayer(player: Player, plot)
    local prompt: ProximityPrompt = plot.WorkerPrompt
    local function refreshPrompt()
        local count = player:GetAttribute("WorkerCount") or 0
        if count >= Config.MaxWorkers then
            prompt.ActionText = "WORKFORCE FULL"
        else
            prompt.ActionText = "Hire ($" .. workerCost(count) .. ")"
        end
    end
    refreshPrompt()
    -- Rebuild worker display models from the saved authoritative worker count.
    for workerIndex = 1, math.min(player:GetAttribute("WorkerCount") or 0, Config.MaxWorkers) do
        createWorkerVisual(plot, workerIndex)
    end

    prompt.Triggered:Connect(function(triggeringPlayer)
        if triggeringPlayer ~= player or not AntiCheatService.ValidatePrompt(player, prompt, "HireWorker", 0.5) then return end
        local count = player:GetAttribute("WorkerCount") or 0
        if count >= Config.MaxWorkers then return end
        local cash = EconomyService.GetCash(player)
        if not cash then return end
        local cost = workerCost(count)
        if cash.Value < cost then return end

        cash.Value -= cost
        count += 1
        player:SetAttribute("WorkerCount", count)
        createWorkerVisual(plot, count)

        local level = player:GetAttribute("UpgradeLevel") or 0
        local generation = player:GetAttribute("AIGeneration") or 1
        local shopBonus = player:GetAttribute("ShopProductionBonus") or 0
        local base = Config.StartingProduction + level * Config.UpgradeBonus + count * Config.WorkerProductionBonus + shopBonus
        local total = base * (1 + (generation - 1) * Config.GenerationProductionBonus)
        if player:GetAttribute("DataCenterUnlocked") == true then total *= Config.DataCenterProductionMultiplier end
        player:SetAttribute("Production", math.floor(total))
        refreshPrompt()
    end)
end

return WorkerService
