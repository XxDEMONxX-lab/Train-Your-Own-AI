--!strict
-- Generates laboratory plots and assigns one to each player.

local Players = game:GetService("Players")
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
    gui.Size = UDim2.fromOffset(160, 34)
    gui.StudsOffset = Vector3.new(0, 2.5, 0)
    gui.MaxDistance = 65
    gui.AlwaysOnTop = false
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Config.Colors.Background
    label.BackgroundTransparency = 0.12
    label.Text = text
    label.TextColor3 = Config.Colors.Cyan
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label

    return label
end

local function createPlot(index: number)
    local model = Instance.new("Model")
    model.Name = string.format("AI_Lab_%02d", index)
    model.Parent = plotsFolder

    local origin = Vector3.new((index - 1) * Config.PlotSpacing, 0, 0)
    local dark = Color3.fromRGB(12, 24, 43)
    local wall = Color3.fromRGB(18, 49, 76)

    makePart(model, "Foundation", Vector3.new(76, 2, 76), origin, dark, Enum.Material.Metal)
    makePart(model, "BackWall", Vector3.new(76, 18, 2), origin + Vector3.new(0, 9, -38), wall, Enum.Material.Metal)
    makePart(model, "LeftWall", Vector3.new(2, 18, 76), origin + Vector3.new(-38, 9, 0), wall, Enum.Material.Metal)
    makePart(model, "RightWall", Vector3.new(2, 18, 76), origin + Vector3.new(38, 9, 0), wall, Enum.Material.Metal)

    -- Cyan architectural strips.
    for _, z in {-28, 28} do
        makePart(model, "CyanFloorStrip", Vector3.new(68, 0.18, 0.35), origin + Vector3.new(0, 1.12, z), Config.Colors.Cyan, Enum.Material.Neon)
    end

    -- Central AI generator with a layered base and glowing core.
    makePart(model, "GeneratorBase", Vector3.new(15, 1.2, 15), origin + Vector3.new(-17, 2.6, -8), Color3.fromRGB(20, 43, 68), Enum.Material.Metal)
    local generator = makePart(model, "AIGenerator", Vector3.new(8, 8, 8), origin + Vector3.new(-17, 7.2, -8), Config.Colors.Blue, Enum.Material.Neon)
    addLabel(generator, "AI GENERATOR")

    local generatorPrompt = Instance.new("ProximityPrompt")
    generatorPrompt.ActionText = "Inspect"
    generatorPrompt.ObjectText = "AI Generator"
    generatorPrompt.MaxActivationDistance = 11
    generatorPrompt.RequiresLineOfSight = false
    generatorPrompt.Parent = generator

    -- Upgrade console.
    makePart(model, "UpgradeBase", Vector3.new(15, 1.2, 12), origin + Vector3.new(17, 2.6, -8), Color3.fromRGB(35, 30, 65), Enum.Material.Metal)
    local upgrade = makePart(model, "UpgradeConsole", Vector3.new(8, 5, 6), origin + Vector3.new(17, 5.7, -8), Config.Colors.Purple, Enum.Material.Neon)
    addLabel(upgrade, "UPGRADE")

    local upgradePrompt = Instance.new("ProximityPrompt")
    upgradePrompt.ActionText = "Upgrade"
    upgradePrompt.ObjectText = "Production"
    upgradePrompt.MaxActivationDistance = 11
    upgradePrompt.RequiresLineOfSight = false
    upgradePrompt.Parent = upgrade

    -- Plot ownership sign.
    local sign = makePart(model, "PlotSign", Vector3.new(18, 5, 1), origin + Vector3.new(0, 5, 36), Color3.fromRGB(10, 65, 95), Enum.Material.Metal)
    local signLabel = addLabel(sign, "AVAILABLE LAB")

    plots[index] = {
        Model = model,
        Origin = origin,
        SignLabel = signLabel,
        UpgradePrompt = upgradePrompt,
        GeneratorPrompt = generatorPrompt,
    }
end

function PlotService.Init()
    local existing = Workspace:FindFirstChild("AIUltimatePlots")
    if existing then
        existing:Destroy()
    end

    plotsFolder = Instance.new("Folder")
    plotsFolder.Name = "AIUltimatePlots"
    plotsFolder.Parent = Workspace

    table.clear(plots)
    for index = 1, Config.PlotCount do
        createPlot(index)
    end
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

function PlotService.Release(player: Player)
    local index = playerPlots[player]
    if not index then
        return
    end

    occupied[index] = nil
    playerPlots[player] = nil

    local plot = plots[index]
    if plot then
        plot.SignLabel.Text = "AVAILABLE LAB"
        plot.UpgradePrompt.ActionText = "Upgrade"
    end
end

function PlotService.TeleportToPlot(player: Player, character: Model)
    local plot = PlotService.GetPlayerPlot(player)
    if not plot then
        return
    end

    local root = character:WaitForChild("HumanoidRootPart", 10)
    if root and root:IsA("BasePart") then
        root.CFrame = CFrame.new(plot.Origin + Vector3.new(0, 5, 20))
    end
end

return PlotService
