--!strict
-- Validates upgrade purchases on the server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local EconomyService = require(script.Parent:WaitForChild("EconomyService"))

local UpgradeService = {}

local function upgradeCost(level: number): number
    return math.floor(Config.FirstUpgradeCost * (Config.UpgradeCostMultiplier ^ level))
end

function UpgradeService.BindPlayer(player: Player, plot)
    local prompt: ProximityPrompt = plot.UpgradePrompt
    prompt.ActionText = "Upgrade ($" .. upgradeCost(0) .. ")"

    prompt.Triggered:Connect(function(triggeringPlayer)
        if triggeringPlayer ~= player then
            return
        end

        local cash = EconomyService.GetCash(player)
        if not cash then
            return
        end

        local level = player:GetAttribute("UpgradeLevel")
        if typeof(level) ~= "number" then
            level = 0
        end

        local cost = upgradeCost(level)
        if cash.Value < cost then
            return
        end

        cash.Value -= cost
        level += 1

        player:SetAttribute("UpgradeLevel", level)
        player:SetAttribute("Production", Config.StartingProduction + level * Config.UpgradeBonus)

        prompt.ActionText = "Upgrade ($" .. upgradeCost(level) .. ")"
    end)

    plot.GeneratorPrompt.Triggered:Connect(function(triggeringPlayer)
        if triggeringPlayer ~= player then
            return
        end

        -- The client HUD displays the current production rate.
        -- Future AI inventory/collection logic will be connected here.
    end)
end

return UpgradeService
