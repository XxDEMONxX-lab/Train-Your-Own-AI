--!strict
-- Premium mobile-friendly simulator HUD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local gui = Instance.new("ScreenGui")
gui.Name = "AIUltimateHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent: Instance, radius: number)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
end

local function label(parent: Instance, name: string, text: string, pos: UDim2, size: UDim2, fontSize: number, color: Color3, bold: boolean?)
    local item = Instance.new("TextLabel")
    item.Name = name
    item.BackgroundTransparency = 1
    item.Position = pos
    item.Size = size
    item.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    item.Text = text
    item.TextColor3 = color
    item.TextSize = fontSize
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    return item
end

local panel = Instance.new("Frame")
panel.Name = "Dashboard"
panel.Position = UDim2.fromOffset(14, 14)
panel.Size = UDim2.fromOffset(244, 132)
panel.BackgroundColor3 = Config.Colors.Panel
panel.BackgroundTransparency = 0.06
panel.BorderSizePixel = 0
panel.Parent = gui
corner(panel, 16)
local outline = Instance.new("UIStroke")
outline.Color = Config.Colors.Cyan
outline.Transparency = 0.35
outline.Thickness = 1.4
outline.Parent = panel

label(panel, "Brand", "NEXUS  /  AI INDUSTRIES", UDim2.fromOffset(14, 9), UDim2.new(1, -28, 0, 18), 11, Config.Colors.Cyan, true)
local cashLabel = label(panel, "Cash", "$500", UDim2.fromOffset(14, 31), UDim2.new(1, -28, 0, 34), 27, Config.Colors.White, true)
local productionLabel = label(panel, "Production", "OUTPUT  +5 / SEC", UDim2.fromOffset(14, 69), UDim2.new(1, -28, 0, 18), 12, Config.Colors.Muted, true)
local workerLabel = label(panel, "Workers", "WORKERS  0 / 12", UDim2.fromOffset(14, 91), UDim2.new(1, -28, 0, 17), 11, Config.Colors.Cyan, true)
local tierLabel = label(panel, "Tier", "FACILITY  /  LABORATORY", UDim2.fromOffset(14, 110), UDim2.new(1, -28, 0, 16), 10, Config.Colors.Gold, true)

local function updateCash()
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash and cash:IsA("IntValue") then cashLabel.Text = "$" .. tostring(cash.Value) end
end

local function updateStats()
    local production = player:GetAttribute("Production") or Config.StartingProduction
    local workers = player:GetAttribute("WorkerCount") or 0
    local level = player:GetAttribute("UpgradeLevel") or 0
    local dataCenter = player:GetAttribute("DataCenterUnlocked") == true
    productionLabel.Text = "OUTPUT  +" .. tostring(production) .. " / SEC"
    workerLabel.Text = "WORKERS  " .. tostring(workers) .. " / " .. tostring(Config.MaxWorkers)
    tierLabel.Text = dataCenter and "FACILITY  /  AI DATA CENTER" or ("FACILITY  /  RESEARCH TIER " .. tostring(level))
    tierLabel.TextColor3 = dataCenter and Config.Colors.Gold or Config.Colors.Muted
end

local function bindCash()
    local stats = player:WaitForChild("leaderstats", 20)
    if not stats then return end
    local cash = stats:WaitForChild("Cash", 20)
    if cash and cash:IsA("IntValue") then
        updateCash()
        cash:GetPropertyChangedSignal("Value"):Connect(updateCash)
    end
end

task.spawn(bindCash)
for _, attribute in ipairs({"Production", "WorkerCount", "UpgradeLevel", "DataCenterUnlocked"}) do
    player:GetAttributeChangedSignal(attribute):Connect(updateStats)
end
updateStats()
print("Build an AI: Ultimate premium HUD loaded.")
