--!strict
-- Build an AI: Ultimate | Server entry point

local Players = game:GetService("Players")
local EconomyService = require(script.Parent.Services:WaitForChild("EconomyService"))
local PlotService = require(script.Parent.Services:WaitForChild("PlotService"))
local UpgradeService = require(script.Parent.Services:WaitForChild("UpgradeService"))
local WorkerService = require(script.Parent.Services:WaitForChild("WorkerService"))
local InfrastructureService = require(script.Parent.Services:WaitForChild("InfrastructureService"))
local TrainingService = require(script.Parent.Services:WaitForChild("TrainingService"))
local ShopService = require(script.Parent.Services:WaitForChild("ShopService"))
local RedeemCodeService = require(script.Parent.Services:WaitForChild("RedeemCodeService"))
local PlayerDataService = require(script.Parent.Services:WaitForChild("PlayerDataService"))
local EnergyService = require(script.Parent.Services:WaitForChild("EnergyService"))
local AntiCheatService = require(script.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))
local GameplayExpansionService = require(script.Parent.Services:WaitForChild("GameplayExpansionService"))
local DataCenterService = require(script.Parent.Services:WaitForChild("DataCenterService"))
local Version5Service = require(script.Parent.Services:WaitForChild("Version5Service"))

AntiCheatService.Init()
PlotService.Init()
ShopService.Init()
RedeemCodeService.Init()
PlayerDataService.Start()
EnergyService.Start()
EconomyService.StartProduction()

local function setupPlayer(player: Player)
    if player:GetAttribute("AIUltimateInitialized") then return end
    player:SetAttribute("AIUltimateInitialized", true)
    player:SetAttribute("AIUltimateReady", false)
    local savedData = PlayerDataService.LoadPlayer(player)
    if not player.Parent then
        PlayerDataService.ReleasePlayer(player)
        return
    end
    EconomyService.SetupPlayer(player, savedData)
    local plot = PlotService.Claim(player)
    if not plot then
        warn("No free AI laboratory available for " .. player.Name)
        return
    end
    UpgradeService.BindPlayer(player, plot)
    WorkerService.BindPlayer(player, plot)
    InfrastructureService.BindPlayer(player, plot)
    EnergyService.BindPlayer(player, plot)
    TrainingService.BindPlayer(player, plot)
    GameplayExpansionService.BindPlayer(player, plot)
    DataCenterService.BindPlayer(player, plot)
    Version5Service.BindPlayer(player, plot)
    ShopService.BindPlayer(player, plot)
    player:SetAttribute("AIUltimateReady", true)
    player.CharacterAdded:Connect(function(character)
        PlotService.TeleportToPlot(player, character)
    end)
    if player.Character then
        task.spawn(PlotService.TeleportToPlot, player, player.Character)
    end
    print(player.Name .. " joined Build an AI: Ultimate")
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
    GameplayExpansionService.Release(player)
    DataCenterService.Release(player)
    Version5Service.Release(player)
    WorkerService.Release(player)
    ShopService.Release(player)
    PlotService.Release(player)
end)
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer, player)
end
print("Build an AI: Ultimate server initialized.")
