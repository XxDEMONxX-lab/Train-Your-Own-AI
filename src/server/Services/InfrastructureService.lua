--!strict
-- Supplies, physical cable connection, cooling and compute infrastructure.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))
local InfrastructureService = {}
local function refreshProduction(player: Player)
    local level = player:GetAttribute("UpgradeLevel") or 0
    local workers = player:GetAttribute("WorkerCount") or 0
    local generation = player:GetAttribute("AIGeneration") or 1
    local shopBonus = player:GetAttribute("ShopProductionBonus") or 0
    local base = Config.StartingProduction + level * Config.UpgradeBonus + workers * Config.WorkerProductionBonus + shopBonus
    local multiplier = 1 + (generation - 1) * Config.GenerationProductionBonus
    local finalMultiplier = player:GetAttribute("DataCenterUnlocked") == true and Config.DataCenterProductionMultiplier or 1
    player:SetAttribute("Production", math.floor(base * multiplier * finalMultiplier))
end
function InfrastructureService.BindPlayer(player: Player, plot)
    -- Preserve values restored by PlayerDataService; initialize only missing attributes.
    if player:GetAttribute("ComputeModules") == nil then player:SetAttribute("ComputeModules", 0) end
    if player:GetAttribute("CableSpools") == nil then player:SetAttribute("CableSpools", 0) end
    if player:GetAttribute("CoolingUnits") == nil then player:SetAttribute("CoolingUnits", 0) end
    if player:GetAttribute("CablesConnected") == nil then player:SetAttribute("CablesConnected", false) end
    if player:GetAttribute("CoolingOnline") == nil then player:SetAttribute("CoolingOnline", false) end
    local shop = plot.SupplyPrompt
    shop.ActionText = "Order supply crate ($" .. Config.SupplyCrateCost .. ")"
    shop.Triggered:Connect(function(who)
        if who ~= player or not AntiCheatService.ValidatePrompt(player, shop, "SupplyCrate", 0.5) then return end
        local cash = EconomyService.GetCash(player)
        if not cash or cash.Value < Config.SupplyCrateCost then return end
        cash.Value -= Config.SupplyCrateCost
        player:SetAttribute("ComputeModules", (player:GetAttribute("ComputeModules") or 0) + Config.CrateComputeModules)
        player:SetAttribute("CableSpools", (player:GetAttribute("CableSpools") or 0) + Config.CrateCableSpools)
        player:SetAttribute("CoolingUnits", (player:GetAttribute("CoolingUnits") or 0) + Config.CrateCoolingUnits)
        player:SetAttribute("HardwareParts", (player:GetAttribute("HardwareParts") or 0) + Config.CrateHardwareParts)
        player:SetAttribute("PatchCables", (player:GetAttribute("PatchCables") or 0) + Config.CratePatchCables)
    end)
    local cable = plot.CablePrompt
    cable.Triggered:Connect(function(who)
        if who ~= player or not AntiCheatService.ValidatePrompt(player, cable, "ConnectCable", 0.5) or player:GetAttribute("CablesConnected") == true then return end
        local count = player:GetAttribute("CableSpools") or 0
        if count < 1 then return end
        player:SetAttribute("CableSpools", count - 1)
        player:SetAttribute("CablesConnected", true)
        if plot.CableBeam then plot.CableBeam.Enabled = true end
        cable.ActionText = "CONNECTED"
        cable.ObjectText = "Power + Data Link Online"
    end)
    local cooling = plot.CoolingPrompt
    -- Reapply saved infrastructure visuals after the plot is claimed.
    if player:GetAttribute("CablesConnected") == true then
        if plot.CableBeam then plot.CableBeam.Enabled = true end
        cable.ActionText = "CONNECTED"
        cable.ObjectText = "Power + Data Link Online"
    end
    if player:GetAttribute("CoolingOnline") == true then
        cooling.ActionText = "COOLING ONLINE"
    end
    cooling.Triggered:Connect(function(who)
        if who ~= player or not AntiCheatService.ValidatePrompt(player, cooling, "InstallCooling", 0.5) then return end
        local count = player:GetAttribute("CoolingUnits") or 0
        if count < 1 then return end
        player:SetAttribute("CoolingUnits", count - 1)
        player:SetAttribute("CoolingOnline", true)
        cooling.ActionText = "COOLING ONLINE"
    end)
    local function update()
        refreshProduction(player)

        -- Derive one of five network stages from AI generation.
        local generation = player:GetAttribute("AIGeneration") or 1
        local networkStage = 1
        local routerCount = 1
        for stageIndex, stageInfo in ipairs(Config.NetworkStages) do
            if generation >= stageInfo.MinGeneration and generation <= stageInfo.MaxGeneration then
                networkStage = stageIndex
                routerCount = stageInfo.RouterCount
                break
            end
        end
        if plot.StageBuildings then
            for stageIndex, stageModel in ipairs(plot.StageBuildings) do
                local visible = stageIndex == networkStage
                stageModel:SetAttribute("Visible", visible)
                for _, part in ipairs(stageModel:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.Transparency = visible and (part.Name == "GlazedFacade" and 0.35 or 0) or 1
                        part.CanCollide = visible and part.Name ~= "GlazedFacade" and part.Name ~= "BuildingSign"
                    elseif part:IsA("BillboardGui") then
                        part.Enabled = visible
                    end
                end
            end
        end
        player:SetAttribute("NetworkStage", networkStage)
        player:SetAttribute("RouterCount", routerCount)
        player:SetAttribute("RouterPortsPerRouter", Config.NetworkPortsPerRouter)
        player:SetAttribute("TotalRouterPorts", routerCount * Config.NetworkPortsPerRouter)
        if plot.RouterUnits then
            for routerIndex, routerModel in ipairs(plot.RouterUnits) do
                local active = routerIndex <= routerCount
                routerModel:SetAttribute("Active", active)
                for _, item in ipairs(routerModel:GetDescendants()) do
                    if item:IsA("BasePart") then item.Transparency = active and 0 or 1 end
                end
            end
        end

        if player:GetAttribute("AIGeneration") == Config.MaxAIGeneration
            and (player:GetAttribute("UpgradeLevel") or 0) >= Config.MaxUpgradeLevel then
            player:SetAttribute("DataCenterUnlocked", true)
            if plot.DataCenter then
                plot.DataCenter:SetAttribute("Unlocked", true)
                for _, item in ipairs(plot.DataCenter:GetDescendants()) do
                    if item:IsA("BasePart") then item.Transparency = 0 end
                end
            end
        end
    end
    for _, attribute in ipairs({"AIGeneration","UpgradeLevel","WorkerCount","DataCenterUnlocked","ShopProductionBonus"}) do
        player:GetAttributeChangedSignal(attribute):Connect(update)
    end
    update()
end
return InfrastructureService
