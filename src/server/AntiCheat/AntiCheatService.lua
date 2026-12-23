--!strict
-- Central server-side anti-cheat. Detection is conservative to reduce false positives.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local AntiCheatService = {}
local started = false
local remoteWindows: {[Player]: {[string]: {startedAt: number, count: number}}} = {}
local strikes: {[Player]: {points: number, lastDecay: number, movementHits: number, noclipHits: number, airborneSince: number?, kicked: boolean}} = {}
local lastPositions: {[Player]: {position: Vector3, time: number, graceUntil: number}} = {}
local exempt: {[number]: boolean} = {}
local cashSnapshots: {[Player]: {cash: number, time: number, production: number}} = {}
local legitimateCashCredits: {[Player]: number} = {}

local function isExempt(player: Player): boolean
    return exempt[player.UserId] == true
end

local function stateFor(player: Player)
    local state = strikes[player]
    if not state then
        state = {points = 0, lastDecay = os.clock(), movementHits = 0, noclipHits = 0, airborneSince = nil, kicked = false}
        strikes[player] = state
    end
    return state
end

function AntiCheatService.Flag(player: Player, reason: string, points: number?)
    if not player.Parent or isExempt(player) then return end
    local state = stateFor(player)
    if state.kicked then return end

    state.points += points or 1
    state.kicked = true
    warn(string.format("[AntiCheat] Kicking %s (%d): %s | risk=%d", player.Name, player.UserId, reason, state.points))
    player:SetAttribute("AntiCheatRisk", state.points)
    player:Kick("Don't ever cheat in my game again.")
end

-- Token-bucket-style window limiter for client-triggered remotes.
local promptViolations: {[Player]: number} = {}
local promptCooldowns: {[Player]: {[string]: number}} = {}

function AntiCheatService.ValidatePrompt(player: Player, prompt: ProximityPrompt, actionKey: string, cooldown: number?): boolean
    if isExempt(player) then return true end
    if not player.Parent or typeof(actionKey) ~= "string" or #actionKey > 48
        or not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Enabled then
        return false
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local target = prompt.Parent
    local targetPosition: Vector3? = nil
    if target and target:IsA("BasePart") then
        targetPosition = target.Position
    elseif target and target:IsA("Attachment") then
        targetPosition = target.WorldPosition
    elseif target and target:IsA("Model") then
        targetPosition = target:GetPivot().Position
    end
    if not root or not root:IsA("BasePart") or not targetPosition then
        return false
    end

    local allowedDistance = prompt.MaxActivationDistance + 7
    if (root.Position - targetPosition).Magnitude > allowedDistance then
        local count = (promptViolations[player] or 0) + 1
        promptViolations[player] = count
        if count >= 3 then
            AntiCheatService.Flag(player, "Repeated out-of-range proximity interaction: " .. actionKey, 2)
        end
        return false
    end

    promptViolations[player] = math.max(0, (promptViolations[player] or 0) - 1)
    local now = os.clock()
    promptCooldowns[player] = promptCooldowns[player] or {}
    local previous = promptCooldowns[player][actionKey] or 0
    local required = cooldown or 0.35
    if now - previous < required then
        return false
    end
    promptCooldowns[player][actionKey] = now
    return true
end

function AntiCheatService.RegisterCashReward(player: Player, amount: number)
    if not player.Parent or typeof(amount) ~= "number" or amount ~= amount or amount <= 0 or amount > 2000000000 then return end
    legitimateCashCredits[player] = (legitimateCashCredits[player] or 0) + amount
end

function AntiCheatService.AllowRemote(player: Player, key: string, limit: number, windowSeconds: number): boolean
    if isExempt(player) then return true end
    if typeof(key) ~= "string" or #key > 48 then
        AntiCheatService.Flag(player, "Malformed remote action key", 2)
        return false
    end
    local now = os.clock()
    remoteWindows[player] = remoteWindows[player] or {}
    local window = remoteWindows[player][key]
    if not window or now - window.startedAt >= windowSeconds then
        remoteWindows[player][key] = {startedAt = now, count = 1}
        return true
    end
    window.count += 1
    if window.count > limit then
        AntiCheatService.Flag(player, "Remote rate limit exceeded: " .. key, 1)
        return false
    end
    return true
end

local function isFiniteNumber(value: any): boolean
    return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function validatePlayerState(player: Player)
    -- DataStore loading and service binding can take time; do not audit partial state.
    if not player.Parent or isExempt(player) or player:GetAttribute("AIUltimateReady") ~= true then return end

    local cash = player:FindFirstChild("leaderstats")
    cash = cash and cash:FindFirstChild("Cash")
    if not cash or not cash:IsA("IntValue") then
        AntiCheatService.Flag(player, "Missing or invalid server cash value", 3)
        return
    end
    if cash.Value < 0 or cash.Value > 2000000000 then
        AntiCheatService.Flag(player, "Cash value outside permitted bounds", 3)
        return
    end

    -- Detect impossible positive cash gains using the server's production rate.
    -- Spending is always accepted and becomes the next trusted baseline.
    local now = os.clock()
    local productionValue = player:GetAttribute("Production")
    if not isFiniteNumber(productionValue) or productionValue < 0 then
        AntiCheatService.Flag(player, "Invalid production rate during economy audit", 3)
        return
    end
    local snapshot = cashSnapshots[player]
    if not snapshot then
        cashSnapshots[player] = {cash = cash.Value, time = now, production = productionValue}
        legitimateCashCredits[player] = nil
    else
        local elapsed = math.max(now - snapshot.time, 0)
        local gained = cash.Value - snapshot.cash
        local credited = legitimateCashCredits[player] or 0
        local allowedGain = math.max(snapshot.production, productionValue) * elapsed + 30 + credited
        legitimateCashCredits[player] = nil
        if gained > allowedGain then
            AntiCheatService.Flag(player, string.format(
                "Impossible cash gain: +%d in %.2fs (allowed %.1f)",
                gained, elapsed, allowedGain
            ), 3)
            return
        end
        cashSnapshots[player] = {cash = cash.Value, time = now, production = productionValue}
    end

    local generation = player:GetAttribute("AIGeneration")
    local upgrades = player:GetAttribute("UpgradeLevel")
    local workers = player:GetAttribute("WorkerCount")
    local production = player:GetAttribute("Production")
    local shopBonus = player:GetAttribute("ShopProductionBonus") or 0

    if not isFiniteNumber(generation) or generation % 1 ~= 0
        or generation < 1 or generation > Config.MaxAIGeneration then
        AntiCheatService.Flag(player, "Invalid AI generation state", 3)
        return
    end
    if not isFiniteNumber(upgrades) or upgrades % 1 ~= 0
        or upgrades < 0 or upgrades > Config.MaxUpgradeLevel then
        AntiCheatService.Flag(player, "Invalid research upgrade state", 3)
        return
    end
    if not isFiniteNumber(workers) or workers % 1 ~= 0
        or workers < 0 or workers > Config.MaxWorkers then
        AntiCheatService.Flag(player, "Invalid workforce state", 3)
        return
    end
    if not isFiniteNumber(shopBonus) or shopBonus < 0 or shopBonus > 10000 then
        AntiCheatService.Flag(player, "Invalid facility production bonus", 3)
        return
    end

    local expectedBase = Config.StartingProduction
        + upgrades * Config.UpgradeBonus
        + workers * Config.WorkerProductionBonus
        + shopBonus
    local generationMultiplier = 1 + (generation - 1) * Config.GenerationProductionBonus
    local dataCenterMultiplier = player:GetAttribute("DataCenterUnlocked") == true
        and Config.DataCenterProductionMultiplier or 1
    local expectedProduction = math.floor(expectedBase * generationMultiplier * dataCenterMultiplier)
    if not isFiniteNumber(production) or production ~= expectedProduction then
        AntiCheatService.Flag(player, "Server progression and production values do not match", 3)
        return
    end

    for _, attributeName in ipairs({"ComputeModules", "CableSpools", "CoolingUnits"}) do
        local amount = player:GetAttribute(attributeName)
        if amount ~= nil and (not isFiniteNumber(amount) or amount % 1 ~= 0 or amount < 0 or amount > 100000) then
            AntiCheatService.Flag(player, "Invalid inventory amount: " .. attributeName, 3)
            return
        end
    end

    for _, attributeName in ipairs({"CablesConnected", "CoolingOnline", "AITraining", "DataCenterUnlocked"}) do
        local value = player:GetAttribute(attributeName)
        if value ~= nil and typeof(value) ~= "boolean" then
            AntiCheatService.Flag(player, "Invalid boolean progression flag: " .. attributeName, 3)
            return
        end
    end
end

local function watchCharacter(player: Player, character: Model)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not root or not root:IsA("BasePart") or not humanoid or not humanoid:IsA("Humanoid") then return end
    lastPositions[player] = {
        position = root.Position,
        time = os.clock(),
        graceUntil = os.clock() + 8,
    }
    humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if humanoid.WalkSpeed > 32 then
            AntiCheatService.Flag(player, "Abnormally high WalkSpeed", 2)
            humanoid.WalkSpeed = 16
        end
    end)
    humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
        if humanoid.UseJumpPower and humanoid.JumpPower > 100 then
            AntiCheatService.Flag(player, "Abnormally high JumpPower", 2)
            humanoid.JumpPower = 50
        end
    end)
    humanoid:GetPropertyChangedSignal("HipHeight"):Connect(function()
        if humanoid.HipHeight > 8 then
            AntiCheatService.Flag(player, "Abnormally high HipHeight", 2)
        end
    end)
end

local function watchPlayer(player: Player)
    stateFor(player)
    player.CharacterAdded:Connect(function(character)
        task.spawn(watchCharacter, player, character)
    end)
    if player.Character then task.spawn(watchCharacter, player, player.Character) end
end

function AntiCheatService.Init()
    if started then return end
    started = true
    for _, userId in ipairs(Config.AntiCheatExemptUserIds or {}) do
        if typeof(userId) == "number" then exempt[userId] = true end
    end

    -- Honeypot: no legitimate client script should ever fire this event.
    local replicatedStorage = game:GetService("ReplicatedStorage")
    local remoteFolder = replicatedStorage:FindFirstChild("AIUltimateRemotes")
    if not remoteFolder then
        remoteFolder = Instance.new("Folder")
        remoteFolder.Name = "AIUltimateRemotes"
        remoteFolder.Parent = replicatedStorage
    end
    local honeypot = remoteFolder:FindFirstChild("ClaimPremiumReward")
    if not honeypot then
        honeypot = Instance.new("RemoteEvent")
        honeypot.Name = "ClaimPremiumReward"
        honeypot.Parent = remoteFolder
    end
    if honeypot:IsA("RemoteEvent") then
        honeypot.OnServerEvent:Connect(function(player)
            AntiCheatService.Flag(player, "Triggered unused security honeypot remote", 5)
        end)
    end

    Players.PlayerAdded:Connect(watchPlayer)
    Players.PlayerRemoving:Connect(function(player)
        remoteWindows[player] = nil
        promptViolations[player] = nil
        promptCooldowns[player] = nil
        cashSnapshots[player] = nil
        legitimateCashCredits[player] = nil
        strikes[player] = nil
        lastPositions[player] = nil
    end)
    for _, player in ipairs(Players:GetPlayers()) do watchPlayer(player) end

    local accumulator = 0
    local integrityAccumulator = 0
    RunService.Heartbeat:Connect(function(deltaTime)
        accumulator += deltaTime
        integrityAccumulator += deltaTime
        if integrityAccumulator >= 2 then
            integrityAccumulator = 0
            for _, player in ipairs(Players:GetPlayers()) do
                validatePlayerState(player)
            end
        end
        if accumulator < 0.5 then return end
        accumulator = 0
        local now = os.clock()
        for player, sample in pairs(lastPositions) do
            if player.Parent and not isExempt(player) then
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
                    local elapsed = math.max(now - sample.time, 0.05)
                    local movement = root.Position - sample.position
                    local speed = movement.Magnitude / elapsed
                    local state = stateFor(player)

                    if now > sample.graceUntil then
                        -- Repeated high-speed movement is treated as teleport/speed exploitation.
                        if speed > 90 then
                            state.movementHits += 1
                            if state.movementHits >= 3 then
                                AntiCheatService.Flag(player, "Repeated impossible character movement", 2)
                                state.movementHits = 0
                            end
                        else
                            state.movementHits = math.max(0, state.movementHits - 1)
                        end

                        -- Detect repeated movement through solid geometry. Character parts are
                        -- excluded so the ray only tests the world between consecutive samples.
                        if movement.Magnitude > 3 then
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Exclude
                            params.FilterDescendantsInstances = {character}
                            params.IgnoreWater = true
                            local hit = workspace:Raycast(sample.position, movement, params)
                            if hit and hit.Instance:IsA("BasePart") and hit.Instance.CanCollide then
                                state.noclipHits += 1
                            else
                                state.noclipHits = math.max(0, state.noclipHits - 1)
                            end
                            if state.noclipHits >= 2 then
                                AntiCheatService.Flag(player, "Repeated movement through solid geometry (noclip)", 2)
                            end
                        end

                        -- A normal jump is short. Sustained unsupported airtime is suspicious;
                        -- seated, climbing and swimming states are excluded.
                        local humanoidState = humanoid:GetState()
                        local excludedState = humanoid.SeatPart ~= nil
                            or humanoidState == Enum.HumanoidStateType.Climbing
                            or humanoidState == Enum.HumanoidStateType.Swimming
                            or humanoidState == Enum.HumanoidStateType.Seated
                        if humanoid.FloorMaterial == Enum.Material.Air and not excludedState then
                            state.airborneSince = state.airborneSince or now
                            if now - state.airborneSince > 7 then
                                local downParams = RaycastParams.new()
                                downParams.FilterType = Enum.RaycastFilterType.Exclude
                                downParams.FilterDescendantsInstances = {character}
                                local ground = workspace:Raycast(root.Position, Vector3.new(0, -14, 0), downParams)
                                if not ground then
                                    AntiCheatService.Flag(player, "Sustained unsupported airborne movement (possible fly exploit)", 2)
                                end
                                state.airborneSince = now
                            end
                        else
                            state.airborneSince = nil
                        end
                    end

                    sample.position = root.Position
                    sample.time = now
                end
            end
        end
    end)
    print("[AntiCheat] Server protection initialized.")
end

return AntiCheatService
