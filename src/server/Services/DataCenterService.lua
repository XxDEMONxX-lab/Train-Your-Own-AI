--!strict
-- Stage 5: physical multi-floor AI data center and server-compute telemetry.
-- AI training remains a digital, server-authoritative simulation; this service
-- builds the computer infrastructure and exposes its live operating metrics.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local DataCenterService = {}
local bound: {[Player]: boolean} = {}

local function makePart(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material?)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Material = material or Enum.Material.Metal
    part.Color = color
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function addLabel(part: BasePart, textValue: string)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(190, 30)
    gui.StudsOffset = Vector3.new(0, 2.6, 0)
    gui.MaxDistance = 100
    gui.Parent = part
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Config.Colors.Background
    label.BackgroundTransparency = 0.12
    label.Text = textValue
    label.TextColor3 = Config.Colors.Cyan
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui
end

local function setFacilityVisible(folder: Instance, visible: boolean)
    for _, item in ipairs(folder:GetDescendants()) do
        if item:IsA("BasePart") then
            item.Transparency = visible and (item:GetAttribute("GlowPanel") and 0.08 or 0) or 1
            item.CanCollide = visible and item:GetAttribute("WalkSurface") == true
        elseif item:IsA("BillboardGui") or item:IsA("SurfaceGui") then
            item.Enabled = visible
        end
    end
end

local function buildFacility(plot)
    local model = Instance.new("Model")
    model.Name = "UltimateAIDatacenterInterior"
    model.Parent = plot.Model
    model:SetAttribute("RequiresFinalUnlock", true)

    -- Fits inside the enlarged Stage 5 shell at the back-left of the player's plot.
    local center = plot.Origin + Vector3.new(-13, 0, -16)
    local dark = Color3.fromRGB(9, 18, 34)
    local steel = Color3.fromRGB(24, 43, 66)
    local cyan = Config.Colors.Cyan

    -- Three walkable server levels.
    local floorY = {2.2, 13.2, 24.2}
    for level, y in ipairs(floorY) do
        if level > 1 then
            local deck = makePart(model, "ServerFloor_" .. level, Vector3.new(43, 0.65, 39), center + Vector3.new(0, y, 0), dark, Enum.Material.Metal)
            deck:SetAttribute("WalkSurface", true)
        end
        local rail = makePart(model, "CoolingManifold_" .. level, Vector3.new(39, 0.35, 0.45), center + Vector3.new(0, y + 8.1, -17), cyan, Enum.Material.Neon)
        rail:SetAttribute("GlowPanel", true)
        for row = 1, 2 do
            local z = row == 1 and -10 or 5
            for rack = 1, 5 do
                local x = -17 + (rack - 1) * 8.5
                local rackModel = Instance.new("Model")
                rackModel.Name = string.format("ServerRack_L%d_%02d", level, (row - 1) * 5 + rack)
                rackModel.Parent = model
                local rackBase = center + Vector3.new(x, y + 4.1, z)
                local chassis = makePart(rackModel, "RackChassis", Vector3.new(3.5, 7.8, 4.2), rackBase, steel, Enum.Material.Metal)
                chassis:SetAttribute("ServerRack", true)
                for shelf = 1, 5 do
                    local panel = makePart(rackModel, "GPUStatusPanel", Vector3.new(2.75, 0.24, 0.12),
                        rackBase + Vector3.new(0, -3.0 + shelf * 1.15, -2.16), cyan, Enum.Material.Neon)
                    panel:SetAttribute("GlowPanel", true)
                end
                local rackLabel = makePart(rackModel, "RackNumber", Vector3.new(2.8, 0.3, 0.12),
                    rackBase + Vector3.new(0, 4.1, -2.18), Color3.fromRGB(65, 120, 160), Enum.Material.Neon)
                rackLabel:SetAttribute("GlowPanel", true)
            end
        end
    end

    -- Vertical access between floors.
    for level = 1, 2 do
        local ladder = Instance.new("TrussPart")
        ladder.Name = "ServerLevelAccess_" .. level
        ladder.Size = Vector3.new(2, 10.5, 1)
        ladder.Position = center + Vector3.new(-20, 7.5 + (level - 1) * 11, 15)
        ladder.Anchored = true
        ladder.Color = Color3.fromRGB(55, 90, 115)
        ladder.Parent = model
    end

    -- Cooling plant and chilled-water distribution.
    for unit = 1, 4 do
        local x = unit <= 2 and -21 or 21
        local z = unit % 2 == 0 and 8 or -12
        local cooler = makePart(model, "LiquidCoolingPlant_" .. unit, Vector3.new(4, 6, 5),
            center + Vector3.new(x, 5.2, z), Color3.fromRGB(25, 105, 135), Enum.Material.Metal)
        addLabel(cooler, "LIQUID COOLING")
        local status = makePart(model, "CoolingStatus_" .. unit, Vector3.new(2.8, 0.25, 0.18),
            cooler.Position + Vector3.new(0, 1.2, -2.6), cyan, Enum.Material.Neon)
        status:SetAttribute("GlowPanel", true)
    end

    -- Power distribution and network core.
    local power = makePart(model, "DataCenterPowerDistribution", Vector3.new(7, 7, 5),
        center + Vector3.new(19, 5.8, 15), Color3.fromRGB(75, 60, 35), Enum.Material.Metal)
    addLabel(power, "HV POWER DISTRIBUTION")
    local network = makePart(model, "DataCenterNetworkCore", Vector3.new(7, 7, 5),
        center + Vector3.new(10, 5.8, 15), Color3.fromRGB(30, 55, 100), Enum.Material.Metal)
    addLabel(network, "80-PORT NETWORK CORE")

    -- Operations control room and large monitoring display.
    local controlDesk = makePart(model, "AIControlDesk", Vector3.new(12, 2, 4),
        center + Vector3.new(-5, 3.2, 17), Color3.fromRGB(25, 35, 55), Enum.Material.Metal)
    addLabel(controlDesk, "AI OPERATIONS CONTROL")
    local screen = makePart(model, "TrainingMonitorWall", Vector3.new(15, 7, 0.6),
        center + Vector3.new(-5, 8, 20), Color3.fromRGB(10, 35, 60), Enum.Material.Neon)
    addLabel(screen, "GPU CLUSTER • MODEL TRAINING • STORAGE")
    local monitor = Instance.new("SurfaceGui")
    monitor.Name = "DataCenterMonitor"
    monitor.Face = Enum.NormalId.Back
    monitor.CanvasSize = Vector2.new(900, 420)
    monitor.Parent = screen
    local monitorText = Instance.new("TextLabel")
    monitorText.Name = "LiveTelemetry"
    monitorText.Size = UDim2.fromScale(1, 1)
    monitorText.BackgroundColor3 = Color3.fromRGB(5, 18, 32)
    monitorText.BackgroundTransparency = 0.08
    monitorText.TextColor3 = Config.Colors.Cyan
    monitorText.TextSize = 30
    monitorText.Font = Enum.Font.GothamBold
    monitorText.TextWrapped = true
    monitorText.Text = "ULTIMATE AI COMPUTE\nSYSTEM INITIALIZING"
    monitorText.Parent = monitor
    local screenLight = Instance.new("PointLight")
    screenLight.Color = cyan
    screenLight.Range = 18
    screenLight.Brightness = 1.4
    screenLight.Parent = screen

    -- Large facility sign.
    local sign = makePart(model, "UltimateDataCenterSign", Vector3.new(22, 2.2, 0.5),
        center + Vector3.new(0, 31, -21), Config.Colors.Purple, Enum.Material.Neon)
    addLabel(sign, "ULTIMATE AI DATA CENTER")
    setFacilityVisible(model, false)
    return model, monitorText
end

local function updateTelemetry(player: Player)
    local stageActive = (player:GetAttribute("NetworkStage") or 1) >= 5
    local generation = player:GetAttribute("AIGeneration") or 1
    local training = player:GetAttribute("AITraining") == true
    local racks = stageActive and Config.DataCenterServerRacks or 0
    local clusters = stageActive and Config.DataCenterGPUClusters or 0
    local storage = stageActive and math.min(Config.DataCenterStorageCapacityTB, generation * 120) or 0
    local load = stageActive and (training and math.min(100, 72 + generation * 2) or 18 + generation * 2) or 0
    local throughput = stageActive and (clusters * (generation * 125)) or 0

    player:SetAttribute("DataCenterServerRacksOnline", racks)
    player:SetAttribute("DataCenterGPUClustersOnline", clusters)
    player:SetAttribute("DataCenterStorageUsedTB", storage)
    player:SetAttribute("DataCenterComputeLoad", load)
    player:SetAttribute("DataCenterThroughputTFLOPS", throughput)
end

function DataCenterService.BindPlayer(player: Player, plot)
    if bound[player] then return end
    bound[player] = true
    local facility, monitorText = buildFacility(plot)
    local function refresh()
        local stageActive = (player:GetAttribute("NetworkStage") or 1) >= 5
        local finalCoreUnlocked = player:GetAttribute("DataCenterUnlocked") == true
        setFacilityVisible(facility, stageActive)
        updateTelemetry(player)
        local generation = player:GetAttribute("AIGeneration") or 1
        local training = player:GetAttribute("AITraining") == true
        local progress = player:GetAttribute("AITrainingProgress") or 0
        local load = player:GetAttribute("DataCenterComputeLoad") or 0
        local throughput = player:GetAttribute("DataCenterThroughputTFLOPS") or 0
        monitorText.Text = stageActive and string.format("ULTIMATE AI DATA CENTER\nGENERATION %d / 10\nGPU CLUSTERS: %d\nCOMPUTE LOAD: %d%%\nTHROUGHPUT: %d TFLOPS\n%s\n%s", generation, Config.DataCenterGPUClusters, load, throughput, training and ("AI MODEL TRAINING: " .. tostring(progress) .. "%") or "TRAINING SYSTEM: STANDBY", finalCoreUnlocked and "ULTIMATE AI CORE: ONLINE" or "ULTIMATE AI CORE: GEN 10 + RESEARCH 10") or "ULTIMATE AI DATA CENTER\nLOCKED • REACH GENERATION 9"
    end
    for _, attribute in ipairs({"DataCenterUnlocked", "AIGeneration", "NetworkStage", "AITraining", "AITrainingProgress"}) do
        player:GetAttributeChangedSignal(attribute):Connect(refresh)
    end
    refresh()
    task.spawn(function()
        while player.Parent and bound[player] do
            task.wait(1)
            refresh()
        end
    end)
end

function DataCenterService.Release(player: Player)
    bound[player] = nil
end

return DataCenterService
