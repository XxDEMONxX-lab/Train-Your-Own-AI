--!strict
-- Mobile dashboard for cash, AI generation, workforce and infrastructure.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local gui = Instance.new("ScreenGui")
gui.Name = "AIUltimateHUD"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.Parent = player:WaitForChild("PlayerGui")
local function corner(parent: Instance, radius: number)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius); c.Parent = parent
end
local function label(parent: Instance, name: string, value: string, y: number, height: number, size: number, color: Color3)
    local item = Instance.new("TextLabel")
    item.Name = name; item.BackgroundTransparency = 1; item.Position = UDim2.fromOffset(13, y)
    item.Size = UDim2.new(1, -26, 0, height); item.Font = Enum.Font.GothamBold
    item.Text = value; item.TextColor3 = color; item.TextSize = size
    item.TextXAlignment = Enum.TextXAlignment.Left; item.Parent = parent
    return item
end
local panel = Instance.new("Frame")
panel.Name = "Dashboard"; panel.Position = UDim2.fromOffset(12, 12); panel.Size = UDim2.fromOffset(270, 208)
panel.BackgroundColor3 = Config.Colors.Panel; panel.BackgroundTransparency = 0.05; panel.BorderSizePixel = 0; panel.Parent = gui
corner(panel, 15)
local stroke = Instance.new("UIStroke"); stroke.Color = Config.Colors.Cyan; stroke.Transparency = 0.3; stroke.Parent = panel
label(panel,"Brand","NEXUS  /  AI INDUSTRIES",8,17,11,Config.Colors.Cyan)
local cashLabel = label(panel,"Cash","$500",27,31,25,Config.Colors.White)
local outputLabel = label(panel,"Output","OUTPUT  +5 / SEC",61,17,11,Config.Colors.Muted)
local genLabel = label(panel,"Generation","AI GENERATION  1 / 10",81,18,12,Config.Colors.Gold)
local workerLabel = label(panel,"Workers","WORKERS  0 / 12",102,17,11,Config.Colors.Cyan)
local suppliesLabel = label(panel,"Supplies","COMPUTE 0 | CABLE 0 | COOL 0",122,17,9,Config.Colors.Muted)
local linkLabel = label(panel,"Link","INFRASTRUCTURE / OFFLINE",142,17,10,Config.Colors.Muted)
local trainingLabel = label(panel,"Training","TRAINING / STANDBY",162,17,10,Config.Colors.Purple)
local facilityLabel = label(panel,"Facility","FACILITY / LABORATORY",182,17,10,Config.Colors.Gold)
local function updateCash()
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash and cash:IsA("IntValue") then cashLabel.Text = "$" .. tostring(cash.Value) end
end
local function updateStats()
    local production = player:GetAttribute("Production") or Config.StartingProduction
    local gen = player:GetAttribute("AIGeneration") or 1
    local workers = player:GetAttribute("WorkerCount") or 0
    local compute = player:GetAttribute("ComputeModules") or 0
    local cables = player:GetAttribute("CableSpools") or 0
    local cooling = player:GetAttribute("CoolingUnits") or 0
    local linked = player:GetAttribute("CablesConnected") == true
    local cooled = player:GetAttribute("CoolingOnline") == true
    local busy = player:GetAttribute("AITraining") == true
    local dc = player:GetAttribute("DataCenterUnlocked") == true
    outputLabel.Text = "OUTPUT  +" .. tostring(production) .. " / SEC"
    genLabel.Text = "AI GENERATION  " .. tostring(gen) .. " / 10"
    workerLabel.Text = "WORKERS  " .. tostring(workers) .. " / " .. tostring(Config.MaxWorkers)
    suppliesLabel.Text = "COMPUTE " .. compute .. " | CABLE " .. cables .. " | COOL " .. cooling
    linkLabel.Text = linked and (cooled and "POWER + DATA / COOLING ONLINE" or "CABLE LINK / ONLINE") or "INFRASTRUCTURE / OFFLINE"
    linkLabel.TextColor3 = linked and Config.Colors.Cyan or Config.Colors.Muted
    trainingLabel.Text = busy and "AI TRAINING / RUNNING" or "AI TRAINING / STANDBY"
    facilityLabel.Text = dc and "ULTIMATE AI DATA CENTER" or "FACILITY / RESEARCH LAB"
end
task.spawn(function()
    local stats = player:WaitForChild("leaderstats",20)
    if not stats then return end
    local cash = stats:WaitForChild("Cash",20)
    if cash and cash:IsA("IntValue") then updateCash(); cash:GetPropertyChangedSignal("Value"):Connect(updateCash) end
end)
for _, key in ipairs({"Production","AIGeneration","WorkerCount","ComputeModules","CableSpools","CoolingUnits","CablesConnected","CoolingOnline","AITraining","DataCenterUnlocked"}) do
    player:GetAttributeChangedSignal(key):Connect(updateStats)
end
updateStats()
print("Build an AI: Ultimate generation HUD loaded.")
