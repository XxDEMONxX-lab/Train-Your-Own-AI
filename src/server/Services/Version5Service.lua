--!strict
-- Version 5.0: one persistent AI model, dataset simulation, worker effects,
-- AI client contracts, and server maintenance. Rewards remain server-authoritative.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))
local Service = {}
local bound: {[Player]: boolean} = {}
local lastContract: {[Player]: number} = {}
local remoteConnections: {[Player]: RBXScriptConnection} = {}

local function remoteEvent(): RemoteEvent
    local folder = ReplicatedStorage:FindFirstChild("AIUltimateRemotes")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "AIUltimateRemotes"
        folder.Parent = ReplicatedStorage
    end
    local remote = folder:FindFirstChild("ModelSetup") :: RemoteEvent?
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = "ModelSetup"
        remote.Parent = folder
    end
    return remote
end

local function validateName(value: any): string?
    if typeof(value) ~= "string" then return nil end
    local name = string.gsub(value, "^%s*(.-)%s*$", "%1")
    if #name < Config.ModelNameMinLength or #name > Config.ModelNameMaxLength then return nil end
    if not string.match(name, "^[%w _%-]+$") then return nil end
    return name
end

local function countRole(workers: number, role: string): number
    local count = 0
    for index = 1, workers do
        if Config.WorkerRoles[((index - 1) % #Config.WorkerRoles) + 1] == role then count += 1 end
    end
    return count
end

local function updateMetrics(player: Player)
    local hardware = 0
    local weights = {Hardware_CPU=25, Hardware_RAM=20, Hardware_GPU=35, Hardware_PSU=10, Hardware_FAN=10}
    for key, weight in pairs(weights) do
        if player:GetAttribute(key) == true then hardware += weight end
    end
    local workers = player:GetAttribute("WorkerCount") or 0
    local researchers = countRole(workers, "Researcher")
    local engineers = countRole(workers, "Engineer")
    local technicians = countRole(workers, "Technician")
    local managers = countRole(workers, "Manager")
    local size = player:GetAttribute("DatasetSize") or Config.DatasetStartingSize
    local capacity = math.max(100, 1000 + (player:GetAttribute("AIGeneration") or 1) * 500)
    local datasetFactor = 0.7 + math.min(size, capacity) / math.max(capacity, 1) * 0.3
    local health = player:GetAttribute("ServerHealth") or Config.ServerHealthMax
    local workerBonus = math.min(20, researchers * 2 + engineers + managers)
    player:SetAttribute("HardwarePerformance", math.clamp(math.floor(hardware * datasetFactor), 0, 100))
    player:SetAttribute("ResearcherEfficiency", workerBonus)
    player:SetAttribute("TechnicianCount", technicians)
    player:SetAttribute("DatasetCapacity", capacity)
    player:SetAttribute("DatasetQuality", math.clamp(math.floor(Config.DatasetQualityBase + researchers * 2 + technicians + managers * 0.5), 0, 100))
    player:SetAttribute("ServerFault", health < 30)
    player:SetAttribute("ReliabilityMultiplier", health < 30 and 0.5 or 1)
end

local function createTerminal(parent: Instance, name: string, position: Vector3, color: Color3, action: string, object: string)
    local terminal = Instance.new("Part")
    terminal.Name = name
    terminal.Size = Vector3.new(5, 4, 4)
    terminal.Position = position
    terminal.Anchored = true
    terminal.Material = Enum.Material.Neon
    terminal.Color = color
    terminal.Parent = parent
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = action
    prompt.ObjectText = object
    prompt.MaxActivationDistance = 10
    prompt.HoldDuration = 0.5
    prompt.RequiresLineOfSight = false
    prompt.Parent = terminal
    return prompt
end

function Service.BindPlayer(player: Player, plot)
    if bound[player] then return end
    bound[player] = true
    local remote = remoteEvent()
    if player:GetAttribute("ModelName") == nil then player:SetAttribute("ModelName", Config.DefaultAIModelName) end
    if player:GetAttribute("ModelNameConfirmed") ~= true then
        remote:FireClient(player, "SetupRequired", Config.DefaultAIModelName)
    else
        remote:FireClient(player, "Saved", player:GetAttribute("ModelName"))
    end

    if remoteConnections[player] then remoteConnections[player]:Disconnect() end
    remoteConnections[player] = remote.OnServerEvent:Connect(function(who, rawName)
        if who ~= player or not bound[player] then return end
        if player:GetAttribute("ModelNameConfirmed") == true then
            remote:FireClient(player, "Error", "Your model name has already been created.")
            return
        end
        local name = validateName(rawName)
        if not name then
            remote:FireClient(player, "Error", "Use 3–20 letters, numbers, spaces, _ or -.")
            return
        end
        player:SetAttribute("ModelName", name)
        player:SetAttribute("ModelNameConfirmed", true)
        remote:FireClient(player, "Saved", name)
    end)

    local folder = Instance.new("Folder")
    folder.Name = "Version5Systems"
    folder.Parent = plot.Model
    local origin = plot.Origin
    local contractPrompt = createTerminal(folder, "AIContractTerminal", origin + Vector3.new(27, 3, 20), Color3.fromRGB(35, 130, 180), "Review contract", "AI CLIENT CONTRACT")
    local repairPrompt = createTerminal(folder, "ServerMaintenanceTerminal", origin + Vector3.new(27, 3, 29), Color3.fromRGB(190, 110, 35), "Repair servers", "SERVER MAINTENANCE")

    local function refreshPrompts()
        local health = player:GetAttribute("ServerHealth") or 100
        local repairCost = math.floor(Config.ServerRepairBaseCost * (100 - health) / 10)
        repairPrompt.ActionText = health >= 100 and "SYSTEM HEALTHY" or ("REPAIR • $" .. tostring(repairCost))
        contractPrompt.ActionText = player:GetAttribute("ActiveContract") == true and "CONTRACT ACTIVE" or "Accept AI contract"
    end

    contractPrompt.Triggered:Connect(function(who)
        if who ~= player or not AntiCheatService.ValidatePrompt(player, contractPrompt, "AIContract", 3) then return end
        if player:GetAttribute("ActiveContract") == true then return end
        local now = os.clock()
        if now - (lastContract[player] or 0) < Config.ContractCooldownSeconds then return end
        local generation = player:GetAttribute("AIGeneration") or 1
        local quality = player:GetAttribute("ModelQuality") or 0
        local hardware = player:GetAttribute("HardwarePerformance") or 0
        if generation < 2 or quality < 5 or hardware < 35 or player:GetAttribute("ServerFault") == true then return end
        lastContract[player] = now
        player:SetAttribute("ActiveContract", true)
        player:SetAttribute("ContractProgress", 0)
        refreshPrompts()
        task.spawn(function()
            local startedAt = os.clock()
            while player.Parent and bound[player] and player:GetAttribute("ActiveContract") == true do
                local progress = math.clamp(math.floor(((os.clock() - startedAt) / Config.ContractDurationSeconds) * 100), 0, 99)
                player:SetAttribute("ContractProgress", progress)
                if progress >= 99 then break end
                task.wait(1)
            end
        end)
        task.delay(Config.ContractDurationSeconds, function()
            if not player.Parent or not bound[player] then return end
            player:SetAttribute("ActiveContract", false)
            player:SetAttribute("ContractProgress", 100)
            if player:GetAttribute("ServerHealth") and player:GetAttribute("ServerHealth") >= 30 then
                local payout = math.floor(350 + generation * 240 + quality * 18 + hardware * 12)
                local cash = EconomyService.GetCash(player)
                if cash then cash.Value += payout end
                player:SetAttribute("ContractsCompleted", (player:GetAttribute("ContractsCompleted") or 0) + 1)
                player:SetAttribute("LastContractPayout", payout)
            end
            refreshPrompts()
        end)
    end)

    repairPrompt.Triggered:Connect(function(who)
        if who ~= player or not AntiCheatService.ValidatePrompt(player, repairPrompt, "ServerRepair", 2) then return end
        local health = player:GetAttribute("ServerHealth") or 100
        if health >= 100 then return end
        local cost = math.floor(Config.ServerRepairBaseCost * (100 - health) / 10)
        local cash = EconomyService.GetCash(player)
        if not cash or cash.Value < cost then return end
        cash.Value -= cost
        player:SetAttribute("ServerHealth", Config.ServerHealthMax)
        updateMetrics(player)
        refreshPrompts()
    end)

    for _, key in ipairs({"Hardware_CPU","Hardware_RAM","Hardware_GPU","Hardware_PSU","Hardware_FAN","WorkerCount","DatasetSize","ServerHealth","AIGeneration"}) do
        player:GetAttributeChangedSignal(key):Connect(function()
            updateMetrics(player)
            refreshPrompts()
        end)
    end
    updateMetrics(player)
    refreshPrompts()

    task.spawn(function()
        while player.Parent and bound[player] do
            task.wait(Config.ServerHealthTickSeconds)
            if not player.Parent or not bound[player] then break end
            local workers = player:GetAttribute("WorkerCount") or 0
            local researchers = countRole(workers, "Researcher")
            local technicians = countRole(workers, "Technician")
            local capacity = player:GetAttribute("DatasetCapacity") or 1000
            local size = player:GetAttribute("DatasetSize") or Config.DatasetStartingSize
            local growth = Config.DatasetGrowthPerMinute * (1 + researchers * 0.25)
            player:SetAttribute("DatasetSize", math.min(capacity, size + math.floor(growth)))
            local health = player:GetAttribute("ServerHealth") or 100
            local heat = player:GetAttribute("Heat") or 0
            local decay = Config.ServerHealthDecay + (heat >= 75 and 2 or 0) - math.min(technicians, 2)
            player:SetAttribute("ServerHealth", math.clamp(health - math.max(0, decay), 0, 100))
            updateMetrics(player)
            refreshPrompts()
        end
    end)
end

function Service.Release(player: Player)
    bound[player] = nil
    lastContract[player] = nil
    if remoteConnections[player] then remoteConnections[player]:Disconnect(); remoteConnections[player] = nil end
end

return Service