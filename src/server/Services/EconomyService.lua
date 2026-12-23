--!strict
-- Server-authoritative cash and passive production.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local EconomyService = {}

function EconomyService.SetupPlayer(player: Player)
    if player:FindFirstChild("leaderstats") then return end
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    local cash = Instance.new("IntValue")
    cash.Name = "Cash"
    cash.Value = Config.StartingCash
    cash.Parent = leaderstats
    player:SetAttribute("Production", Config.StartingProduction)
    player:SetAttribute("UpgradeLevel", 0)
    player:SetAttribute("WorkerCount", 0)
    player:SetAttribute("DataCenterUnlocked", false)
    player:SetAttribute("ManualOperations", 0)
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
                    cash.Value += math.max(0, math.floor(production))
                end
            end
        end
    end)
end

return EconomyService
