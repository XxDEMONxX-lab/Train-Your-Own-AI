--!strict
-- Central server-side anti-cheat. Detection is conservative to reduce false positives.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local AntiCheatService = {}
local started = false
local remoteWindows: {[Player]: {[string]: {startedAt: number, count: number}}} = {}
local strikes: {[Player]: {points: number, lastDecay: number, movementHits: number}} = {}
local lastPositions: {[Player]: {position: Vector3, time: number, graceUntil: number}} = {}
local exempt: {[number]: boolean} = {}

local function isExempt(player: Player): boolean
    return exempt[player.UserId] == true
end

local function stateFor(player: Player)
    local state = strikes[player]
    if not state then
        state = {points = 0, lastDecay = os.clock(), movementHits = 0}
        strikes[player] = state
    end
    return state
end

function AntiCheatService.Flag(player: Player, reason: string, points: number?)
    if not player.Parent or isExempt(player) then return end
    local state = stateFor(player)
    local now = os.clock()
    local decay = math.floor((now - state.lastDecay) / 30)
    if decay > 0 then
        state.points = math.max(0, state.points - decay)
        state.lastDecay = now
    end
    local weight = points or 1
    state.points += weight
    warn(string.format("[AntiCheat] %s (%d): %s | risk=%d", player.Name, player.UserId, reason, state.points))
    player:SetAttribute("AntiCheatRisk", state.points)
    if state.points >= 10 then
        warn("[AntiCheat] Removing player after repeated high-confidence detections: " .. player.Name)
        player:Kick("Repeated suspicious activity was detected. If this was a mistake, contact the game developer.")
    end
end

-- Token-bucket-style window limiter for client-triggered remotes.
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
    Players.PlayerAdded:Connect(watchPlayer)
    Players.PlayerRemoving:Connect(function(player)
        remoteWindows[player] = nil
        strikes[player] = nil
        lastPositions[player] = nil
    end)
    for _, player in ipairs(Players:GetPlayers()) do watchPlayer(player) end

    local accumulator = 0
    RunService.Heartbeat:Connect(function(deltaTime)
        accumulator += deltaTime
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
                    local displacement = (root.Position - sample.position).Magnitude
                    local speed = displacement / elapsed
                    if now > sample.graceUntil and speed > 90 then
                        local state = stateFor(player)
                        state.movementHits += 1
                        if state.movementHits >= 3 then
                            AntiCheatService.Flag(player, "Repeated impossible character movement", 2)
                            state.movementHits = 0
                            sample.graceUntil = now + 3
                        end
                    else
                        local state = stateFor(player)
                        state.movementHits = math.max(0, state.movementHits - 1)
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
