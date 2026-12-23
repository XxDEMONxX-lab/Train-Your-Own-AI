--!strict
-- Generates premium laboratory plots and their interaction stations.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local PlotService = {}
local plotsFolder: Folder
local plots = {}
local playerPlots: {[Player]: number} = {}
local occupied: {[number]: number} = {}

local function makePart(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material?): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function addLabel(part: BasePart, text: string)
    local gui = Instance.new("BillboardGui")
    gui.Name = "WorldLabel"
    gui.Size = UDim2.fromOffset(190, 38)
    gui.StudsOffset = Vector3.new(0, 3.2, 0)
    gui.MaxDistance = 85
    gui.AlwaysOnTop = false
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Config.Colors.Background
    label.BackgroundTransparency = 0.08
    label.Text = text
    label.TextColor3 = Config.Colors.Cyan
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 9)
    corner.Parent = label
    return label
end

local function createPrompt(parent: BasePart, action: string, object: string): ProximityPrompt
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = action
    prompt.ObjectText = object
    prompt.MaxActivationDistance = 12
    prompt.HoldDuration = 0.35
    prompt.RequiresLineOfSight = false
    prompt.Parent = parent
    return prompt
end

local function createPlot(index: number)
    local model = Instance.new("Model")
    model.Name = string.format("AI_Lab_%02d", index)
    model.Parent = plotsFolder

    local origin = Vector3.new((index - 1) * Config.PlotSpacing, 0, 0)
    local dark = Color3.fromRGB(10, 20, 37)
    local wall = Color3.fromRGB(17, 43, 69)

    makePart(model, "Foundation", Vector3.new(76, 2, 76), origin, dark, Enum.Material.Metal)
    makePart(model, "BackWall", Vector3.new(76, 18, 2), origin + Vector3.new(0, 9, -38), wall, Enum.Material.Metal)
    makePart(model, "LeftWall", Vector3.new(2, 18, 76), origin + Vector3.new(-38, 9, 0), wall, Enum.Material.Metal)
    makePart(model, "RightWall", Vector3.new(2, 18, 76), origin + Vector3.new(38, 9, 0), wall, Enum.Material.Metal)

    -- V2.0 startup-campus dressing: illuminated floor grid, structural ribs and entry plaza.
    for gridX = -30, 30, 10 do
        local line = makePart(model, "FloorGridX", Vector3.new(0.12, 0.08, 68), origin + Vector3.new(gridX, 1.08, 0), Color3.fromRGB(20, 76, 105), Enum.Material.Neon)
        line.Transparency = 0.48
    end
    for gridZ = -30, 30, 10 do
        local line = makePart(model, "FloorGridZ", Vector3.new(68, 0.08, 0.12), origin + Vector3.new(0, 1.08, gridZ), Color3.fromRGB(20, 76, 105), Enum.Material.Neon)
        line.Transparency = 0.48
    end
    for _, x in ipairs({-34, -17, 0, 17, 34}) do
        makePart(model, "StructuralPillar", Vector3.new(1.1, 17, 1.1), origin + Vector3.new(x, 9.5, -36), Color3.fromRGB(28, 58, 82), Enum.Material.Metal)
        makePart(model, "PillarLight", Vector3.new(0.18, 14, 0.18), origin + Vector3.new(x + 0.7, 9.5, -36), Config.Colors.Cyan, Enum.Material.Neon)
    end
    makePart(model, "EntranceApron", Vector3.new(30, 0.35, 9), origin + Vector3.new(0, 1.2, 42), Color3.fromRGB(17, 36, 55), Enum.Material.Metal)
    makePart(model, "EntranceHeader", Vector3.new(30, 1.2, 2), origin + Vector3.new(0, 17, 37), Color3.fromRGB(15, 48, 73), Enum.Material.Metal)
    local entrySign = makePart(model, "StartupCampusSign", Vector3.new(20, 2.4, 0.5), origin + Vector3.new(0, 15.1, 35.8), Config.Colors.Blue, Enum.Material.Neon)
    addLabel(entrySign, "NEXUS AI / STARTUP CAMPUS")
    for _, x in ipairs({-29, 29}) do
        local lamp = makePart(model, "CampusLight", Vector3.new(1.2, 0.5, 1.2), origin + Vector3.new(x, 16, 28), Config.Colors.Cyan, Enum.Material.Neon)
        local light = Instance.new("PointLight")
        light.Color = Config.Colors.Cyan
        light.Range = 22
        light.Brightness = 1.1
        light.Parent = lamp
    end
    for _, z in ipairs({-28, 28}) do
        makePart(model, "CyanFloorStrip", Vector3.new(68, 0.2, 0.4), origin + Vector3.new(0, 1.12, z), Config.Colors.Cyan, Enum.Material.Neon)
    end

    -- Five physically modeled facility tiers. Only the player's current tier is visible.
    local stageBuildings = {}
    local stageFolder = Instance.new("Folder")
    stageFolder.Name = "StageBuildings"
    stageFolder.Parent = model
    local stageSpecs = {
        {Name="Stage1_Garage", Label="STARTUP GARAGE", Color=Color3.fromRGB(48,65,78), Width=22, Height=10, Depth=14},
        {Name="Stage2_AI_Office", Label="CITY LOFT", Color=Color3.fromRGB(25,88,115), Width=25, Height=13, Depth=16},
        {Name="Stage3_Research_Lab", Label="BRICK WAREHOUSE", Color=Color3.fromRGB(48,48,112), Width=28, Height=16, Depth=18},
        {Name="Stage4_Network_Campus", Label="NETWORK CAMPUS", Color=Color3.fromRGB(35,75,112), Width=31, Height=20, Depth=20},
        {Name="Stage5_Ultimate_Data_Center", Label="ULTIMATE AI DATA CENTER", Color=Color3.fromRGB(65,43,112), Width=48, Height=36, Depth=44},
    }
    for stageIndex, spec in ipairs(stageSpecs) do
        local stageModel = Instance.new("Model")
        stageModel.Name = spec.Name
        stageModel.Parent = stageFolder
        -- All tiers occupy the back-left campus corner so existing gameplay stations stay accessible.
        local centerOffset = stageIndex == 5 and Vector3.new(-13, 1 + spec.Height / 2, -16) or Vector3.new(-20, 1 + spec.Height / 2, -27)
        local center = origin + centerOffset
        local floor = makePart(stageModel, "MainBuilding", Vector3.new(spec.Width, 0.8, spec.Depth), center - Vector3.new(0, spec.Height / 2 - 0.4, 0), Color3.fromRGB(18,30,48), Enum.Material.Metal)
        floor.Transparency = 1
        local wallHeight = spec.Height - 1
        local back = makePart(stageModel, "BackWall", Vector3.new(spec.Width, wallHeight, 0.8), center + Vector3.new(0, 0, -spec.Depth / 2), spec.Color, Enum.Material.Metal)
        local left = makePart(stageModel, "SideWall", Vector3.new(0.8, wallHeight, spec.Depth), center + Vector3.new(-spec.Width / 2, 0, 0), spec.Color, Enum.Material.Metal)
        local right = makePart(stageModel, "SideWall", Vector3.new(0.8, wallHeight, spec.Depth), center + Vector3.new(spec.Width / 2, 0, 0), spec.Color, Enum.Material.Metal)
        local frontLeft = makePart(stageModel, "FrontWing", Vector3.new((spec.Width - 5) / 2, wallHeight, 0.8), center + Vector3.new(-(spec.Width + 5) / 4, 0, spec.Depth / 2), spec.Color, Enum.Material.Metal)
        local frontRight = makePart(stageModel, "FrontWing", Vector3.new((spec.Width - 5) / 2, wallHeight, 0.8), center + Vector3.new((spec.Width + 5) / 4, 0, spec.Depth / 2), spec.Color, Enum.Material.Metal)
        local roof = makePart(stageModel, "Roof", Vector3.new(spec.Width + 1, 0.8, spec.Depth + 1), center + Vector3.new(0, spec.Height / 2, 0), Color3.fromRGB(15,25,45), Enum.Material.Metal)
        for _, panel in ipairs({back,left,right,frontLeft,frontRight,roof}) do panel.Transparency = 1 end
        for _, side in ipairs({-1, 1}) do
            local glass = makePart(stageModel, "GlazedFacade", Vector3.new((spec.Width - 5) / 2, wallHeight - 2, 0.25),
                center + Vector3.new(side * (spec.Width + 5) / 4, 0, spec.Depth / 2 + 0.42), Config.Colors.Cyan, Enum.Material.Glass)
            glass.Transparency = 1
            glass.CanCollide = false
        end
        local signPart = makePart(stageModel, "BuildingSign", Vector3.new(math.min(spec.Width - 4, 26), 2, 0.5), center + Vector3.new(0, spec.Height / 2 - 2, spec.Depth / 2 + 0.55), Config.Colors.Blue, Enum.Material.Neon)
        signPart.Transparency = 1
        addLabel(signPart, spec.Label)
        stageModel:SetAttribute("Stage", stageIndex)
        stageModel:SetAttribute("Visible", false)
        stageBuildings[stageIndex] = stageModel
    end

    -- Main AI fabrication machine.
    makePart(model, "GeneratorBase", Vector3.new(16, 1.2, 16), origin + Vector3.new(-17, 2.6, -8), Color3.fromRGB(20, 43, 68), Enum.Material.Metal)
    local generator = makePart(model, "AIGenerator", Vector3.new(7, 9, 7), origin + Vector3.new(-17, 7.7, -8), Config.Colors.Blue, Enum.Material.Neon)
    addLabel(generator, "AI FABRICATOR")
    local generatorPrompt = createPrompt(generator, "Operate", "AI Fabricator")

    -- Upgrade console.
    makePart(model, "UpgradeBase", Vector3.new(14, 1.2, 12), origin + Vector3.new(17, 2.6, -8), Color3.fromRGB(35, 30, 65), Enum.Material.Metal)
    local upgrade = makePart(model, "UpgradeConsole", Vector3.new(7, 5, 6), origin + Vector3.new(17, 5.7, -8), Config.Colors.Purple, Enum.Material.Neon)
    addLabel(upgrade, "RESEARCH")
    local upgradePrompt = createPrompt(upgrade, "Upgrade", "Production Research")

    -- Workforce hiring station.
    makePart(model, "WorkerBase", Vector3.new(14, 1.2, 12), origin + Vector3.new(0, 2.6, 19), Color3.fromRGB(25, 50, 62), Enum.Material.Metal)
    local workerStation = makePart(model, "WorkerStation", Vector3.new(6, 5, 5), origin + Vector3.new(0, 5.7, 19), Config.Colors.Cyan, Enum.Material.Neon)
    addLabel(workerStation, "WORKFORCE")
    local workerPrompt = createPrompt(workerStation, "Hire Worker", "Automation Team")

    local supply = makePart(model, "SupplyTerminal", Vector3.new(5, 5, 4), origin + Vector3.new(-27, 5.7, 18), Color3.fromRGB(50, 75, 100), Enum.Material.Metal)
    addLabel(supply, "SUPPLY ORDERS")
    local supplyPrompt = createPrompt(supply, "Order crate", "Industrial Supplies")
    local portA = makePart(model, "CablePort_A", Vector3.new(2, 2, 2), origin + Vector3.new(-25, 3, -8), Config.Colors.Blue, Enum.Material.Metal)
    local portB = makePart(model, "CablePort_B", Vector3.new(2, 2, 2), origin + Vector3.new(-8, 3, -8), Config.Colors.Cyan, Enum.Material.Metal)
    addLabel(portA, "POWER PORT A"); addLabel(portB, "DATA PORT B")
    local attA = Instance.new("Attachment"); attA.Parent = portA
    local attB = Instance.new("Attachment"); attB.Parent = portB
    local cableBeam = Instance.new("Beam")
    cableBeam.Attachment0 = attA; cableBeam.Attachment1 = attB
    cableBeam.Width0 = 0.28; cableBeam.Width1 = 0.28
    cableBeam.Color = ColorSequence.new(Config.Colors.Cyan)
    cableBeam.LightEmission = 0.8; cableBeam.Enabled = false; cableBeam.Parent = portA
    local cablePrompt = createPrompt(portA, "Connect cable", "Power + Data Link")
    local cooler = makePart(model, "LiquidCoolingUnit", Vector3.new(6, 4, 5), origin + Vector3.new(26, 4.5, 18), Color3.fromRGB(35, 90, 115), Enum.Material.Metal)
    addLabel(cooler, "LIQUID COOLING")
    local coolingPrompt = createPrompt(cooler, "Install cooling unit", "Cooling System")
    local powerGenerator = makePart(model, "PowerGenerator", Vector3.new(7, 7, 6), origin + Vector3.new(26, 6, -8), Color3.fromRGB(80, 65, 35), Enum.Material.Metal)
    addLabel(powerGenerator, "MODULAR POWER GRID")
    local powerPrompt = createPrompt(powerGenerator, "Upgrade power ($900)", "Power Generator")
    local training = makePart(model, "TrainingConsole", Vector3.new(7, 5, 5), origin + Vector3.new(0, 5.7, -28), Config.Colors.Purple, Enum.Material.Neon)
    addLabel(training, "AI TRAINING")
    local trainingPrompt = createPrompt(training, "Train next generation", "AI Research Console")

    -- Network rack: one 10-port main router through Stages 1-3.
    -- Stages 4-5 reveal additional routers as the player's AI generation advances.
    local routerUnits = {}
    local routerFolder = Instance.new("Folder")
    routerFolder.Name = "NetworkRouters"
    routerFolder.Parent = model
    for routerIndex = 1, 8 do
        local routerModel = Instance.new("Model")
        routerModel.Name = routerIndex == 1 and "MainRouter" or ("ExpansionRouter_" .. routerIndex)
        routerModel.Parent = routerFolder
        local column = (routerIndex - 1) % 2
        local row = math.floor((routerIndex - 1) / 2)
        local routerOrigin = origin + Vector3.new(25 + column * 5, 4 + row * 3.2, -24)
        local chassis = makePart(routerModel, "RouterChassis", Vector3.new(4.4, 2.4, 4.8), routerOrigin, Color3.fromRGB(20, 34, 55), Enum.Material.Metal)
        addLabel(chassis, routerIndex == 1 and "MAIN ROUTER" or ("ROUTER " .. routerIndex))
        for portIndex = 1, Config.NetworkPortsPerRouter do
            local portColumn = (portIndex - 1) % 5
            local portRow = math.floor((portIndex - 1) / 5)
            local port = makePart(routerModel, "Port_" .. portIndex, Vector3.new(0.42, 0.28, 0.22),
                routerOrigin + Vector3.new(-1.65 + portColumn * 0.82, -0.45 + portRow * 0.72, -2.52),
                Config.Colors.Cyan, Enum.Material.Neon)
            port:SetAttribute("PortNumber", portIndex)
            port:SetAttribute("Connected", false)
        end
        for _, item in ipairs(routerModel:GetDescendants()) do
            if item:IsA("BasePart") then
                item.Transparency = routerIndex == 1 and 0 or 1
            elseif item:IsA("BillboardGui") then
                item.Enabled = routerIndex == 1
            end
        end
        routerModel:SetAttribute("Active", routerIndex == 1)
        routerUnits[routerIndex] = routerModel
    end

    -- Final-tier data center is built when the player reaches the required research level.
    local dataCenter = Instance.new("Model")
    dataCenter.Name = "AIDataCenter"
    dataCenter.Parent = model
    dataCenter:SetAttribute("Unlocked", false)
    local centerBase = makePart(dataCenter, "DataCenterFoundation", Vector3.new(30, 1.5, 20), origin + Vector3.new(0, 2.8, -24), Color3.fromRGB(23, 32, 55), Enum.Material.Metal)
    centerBase.Transparency = 1
    for rack = 1, 4 do
        local x = -11 + (rack - 1) * 7.3
        local server = makePart(dataCenter, "ServerRack_" .. rack, Vector3.new(4, 10, 7), origin + Vector3.new(x, 8.5, -24), Color3.fromRGB(20, 35, 58), Enum.Material.Metal)
        server.Transparency = 1
        for shelf = 1, 4 do
            local light = makePart(dataCenter, "RackLight", Vector3.new(3.2, 0.25, 0.2), origin + Vector3.new(x, 5 + shelf * 1.7, -20.35), Config.Colors.Cyan, Enum.Material.Neon)
            light.Transparency = 1
        end
    end
    local centerLabelPart = makePart(dataCenter, "DataCenterSign", Vector3.new(20, 2, 1), origin + Vector3.new(0, 14, -31), Config.Colors.Blue, Enum.Material.Neon)
    centerLabelPart.Transparency = 1
    addLabel(centerLabelPart, "ULTIMATE AI DATA CENTER")

    local sign = makePart(model, "PlotSign", Vector3.new(18, 5, 1), origin + Vector3.new(0, 5, 36), Color3.fromRGB(10, 65, 95), Enum.Material.Metal)
    local signLabel = addLabel(sign, "AVAILABLE LAB")

    plots[index] = {
        Model = model, Origin = origin, SignLabel = signLabel,
        UpgradePrompt = upgradePrompt, GeneratorPrompt = generatorPrompt,
        WorkerPrompt = workerPrompt, DataCenter = dataCenter,
        SupplyPrompt = supplyPrompt, CablePrompt = cablePrompt, CableBeam = cableBeam,
        CoolingPrompt = coolingPrompt, TrainingPrompt = trainingPrompt, PowerPrompt = powerPrompt, PowerGenerator = powerGenerator,
        RouterUnits = routerUnits, StageBuildings = stageBuildings,
    }
end

function PlotService.Init()
    local existing = Workspace:FindFirstChild("AIUltimatePlots")
    if existing then existing:Destroy() end
    plotsFolder = Instance.new("Folder")
    plotsFolder.Name = "AIUltimatePlots"
    plotsFolder.Parent = Workspace
    table.clear(plots)
    table.clear(occupied)
    table.clear(playerPlots)
    for index = 1, Config.PlotCount do createPlot(index) end
end

function PlotService.Claim(player: Player)
    for index, plot in ipairs(plots) do
        if not occupied[index] then
            occupied[index] = player.UserId
            playerPlots[player] = index
            plot.SignLabel.Text = player.DisplayName .. "'s LAB"
            return plot
        end
    end
    return nil
end

function PlotService.GetPlayerPlot(player: Player)
    local index = playerPlots[player]
    return index and plots[index] or nil
end

function PlotService.UnlockDataCenter(player: Player)
    local plot = PlotService.GetPlayerPlot(player)
    if not plot or plot.DataCenter:GetAttribute("Unlocked") then return end
    plot.DataCenter:SetAttribute("Unlocked", true)
    for _, item in ipairs(plot.DataCenter:GetDescendants()) do
        if item:IsA("BasePart") then item.Transparency = 0 end
    end
end

function PlotService.Release(player: Player)
    local index = playerPlots[player]
    if not index then return end
    occupied[index] = nil
    playerPlots[player] = nil
    local plot = plots[index]
    if plot then plot.SignLabel.Text = "AVAILABLE LAB" end
end

function PlotService.TeleportToPlot(player: Player, character: Model)
    local plot = PlotService.GetPlayerPlot(player)
    if not plot then return end
    local root = character:WaitForChild("HumanoidRootPart", 10)
    if root and root:IsA("BasePart") then
        root.CFrame = CFrame.new(plot.Origin + Vector3.new(0, 5, 20))
    end
end

return PlotService
