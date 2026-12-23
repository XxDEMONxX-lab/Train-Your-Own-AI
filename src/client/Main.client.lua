--!strict
-- Build an AI: Ultimate | Client HUD
-- Cash is read from server-created leaderstats; clients do not set currency.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local gui = Instance.new("ScreenGui")
gui.Name = "AIUltimateHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local function makeCorner(parent: Instance, radius: number)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
end

local panel = Instance.new("Frame")
panel.Name = "StatusPanel"
panel.AnchorPoint = Vector2.new(0, 0)
panel.Position = UDim2.new(0, 16, 0, 16)
panel.Size = UDim2.fromOffset(220, 94)
panel.BackgroundColor3 = Config.Colors.Panel
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui
makeCorner(panel, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Config.Colors.Cyan
stroke.Transparency = 0.45
stroke.Thickness = 1.2
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 7)
title.Size = UDim2.new(1, -28, 0, 20)
title.Font = Enum.Font.GothamBold
title.Text = "AI LAB  /  STATUS"
title.TextColor3 = Config.Colors.Cyan
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local cashLabel = Instance.new("TextLabel")
cashLabel.Name = "Cash"
cashLabel.BackgroundTransparency = 1
cashLabel.Position = UDim2.fromOffset(14, 29)
cashLabel.Size = UDim2.new(1, -28, 0, 28)
cashLabel.Font = Enum.Font.GothamBold
cashLabel.Text = "$0"
cashLabel.TextColor3 = Config.Colors.White
cashLabel.TextSize = 23
cashLabel.TextXAlignment = Enum.TextXAlignment.Left
cashLabel.Parent = panel

local productionLabel = Instance.new("TextLabel")
productionLabel.Name = "Production"
productionLabel.BackgroundTransparency = 1
productionLabel.Position = UDim2.fromOffset(14, 61)
productionLabel.Size = UDim2.new(1, -28, 0, 20)
productionLabel.Font = Enum.Font.GothamMedium
productionLabel.Text = "PRODUCTION  +0 / SEC"
productionLabel.TextColor3 = Config.Colors.Muted
productionLabel.TextSize = 11
productionLabel.TextXAlignment = Enum.TextXAlignment.Left
productionLabel.Parent = panel

local function updateCash()
    local leaderstats = player:FindFirstChild("leaderstats")
    local cash = leaderstats and leaderstats:FindFirstChild("Cash")
    if cash and cash:IsA("IntValue") then
        cashLabel.Text = "$" .. tostring(cash.Value)
    end
end

local function updateProduction()
    local production = player:GetAttribute("Production")
    if typeof(production) == "number" then
        productionLabel.Text = "PRODUCTION  +" .. tostring(production) .. " / SEC"
    end
end

local function bindLeaderstats()
    local leaderstats = player:WaitForChild("leaderstats", 20)
    if not leaderstats then
        return
    end

    local cash = leaderstats:WaitForChild("Cash", 20)
    if cash and cash:IsA("IntValue") then
        updateCash()
        cash:GetPropertyChangedSignal("Value"):Connect(updateCash)
    end
end

task.spawn(bindLeaderstats)
player:GetAttributeChangedSignal("Production"):Connect(updateProduction)
updateProduction()

print("Build an AI: Ultimate HUD loaded.")
