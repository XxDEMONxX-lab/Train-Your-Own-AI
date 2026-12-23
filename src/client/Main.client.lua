--!strict
-- Mobile dashboard for cash, AI generation, workforce and infrastructure.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local gui = Instance.new("ScreenGui")
gui.Name = "AIUltimateHUD"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.Parent = player:WaitForChild("PlayerGui")
local uiScale = Instance.new("UIScale")
uiScale.Name = "ResponsiveScale"
uiScale.Parent = gui
local function updateResponsiveScale()
    local camera = workspace.CurrentCamera
    if camera then uiScale.Scale = math.clamp(camera.ViewportSize.X / 420, 0.82, 1.12) end
end
updateResponsiveScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
end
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
panel.Name = "Dashboard"; panel.Position = UDim2.fromOffset(12, 12); panel.Size = UDim2.fromOffset(286, 250)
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
local networkLabel = label(panel,"Network","NETWORK STAGE 1/5 | 1 ROUTER | 10 PORTS",202,17,9,Config.Colors.Cyan)
local powerLabel = label(panel,"Power","POWER 0/0 | HEAT 8%",220,17,9,Config.Colors.Gold)
-- Shop access button and scrollable mobile-friendly catalogue.
local shopButton = Instance.new("TextButton")
shopButton.Name = "ShopButton"
shopButton.Size = UDim2.fromOffset(112, 44)
shopButton.Position = UDim2.new(1, -124, 0, 250)
shopButton.BackgroundColor3 = Config.Colors.Purple
shopButton.Text = "SHOP  +"
shopButton.TextColor3 = Config.Colors.White
shopButton.TextSize = 16
shopButton.Font = Enum.Font.GothamBold
shopButton.Parent = gui
corner(shopButton, 12)

local shopFrame = Instance.new("Frame")
shopFrame.Name = "ShopPanel"
shopFrame.Size = UDim2.new(0.86, 0, 0.68, 0)
shopFrame.Position = UDim2.new(0.07, 0, 0.16, 0)
shopFrame.BackgroundColor3 = Config.Colors.Panel
shopFrame.BorderSizePixel = 0
shopFrame.Visible = false
shopFrame.Parent = gui
corner(shopFrame, 16)
local shopStroke = Instance.new("UIStroke")
shopStroke.Color = Config.Colors.Cyan
shopStroke.Transparency = 0.2
shopStroke.Parent = shopFrame

local shopTitle = Instance.new("TextLabel")
shopTitle.Size = UDim2.new(1, -58, 0, 42)
shopTitle.Position = UDim2.fromOffset(14, 8)
shopTitle.BackgroundTransparency = 1
shopTitle.Text = "FACILITY & EQUIPMENT SHOP"
shopTitle.TextColor3 = Config.Colors.Cyan
shopTitle.Font = Enum.Font.GothamBold
shopTitle.TextSize = 17
shopTitle.TextXAlignment = Enum.TextXAlignment.Left
shopTitle.Parent = shopFrame

local closeShop = Instance.new("TextButton")
closeShop.Size = UDim2.fromOffset(38, 36)
closeShop.Position = UDim2.new(1, -46, 0, 8)
closeShop.BackgroundColor3 = Color3.fromRGB(100, 45, 60)
closeShop.Text = "X"
closeShop.TextColor3 = Config.Colors.White
closeShop.Font = Enum.Font.GothamBold
closeShop.TextSize = 16
closeShop.Parent = shopFrame
corner(closeShop, 9)

local shopList = Instance.new("ScrollingFrame")
shopList.Name = "Items"
shopList.Position = UDim2.fromOffset(12, 56)
shopList.Size = UDim2.new(1, -24, 1, -104)
shopList.BackgroundTransparency = 1
shopList.BorderSizePixel = 0
shopList.ScrollBarThickness = 5
shopList.CanvasSize = UDim2.fromOffset(0, 0)
shopList.AutomaticCanvasSize = Enum.AutomaticSize.Y
shopList.Parent = shopFrame
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 9)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = shopList

local shopStatus = Instance.new("TextLabel")
shopStatus.Position = UDim2.new(0, 12, 1, -40)
shopStatus.Size = UDim2.new(1, -24, 0, 30)
shopStatus.BackgroundTransparency = 1
shopStatus.Text = "Choose a structure to view its requirements."
shopStatus.TextColor3 = Config.Colors.Muted
shopStatus.TextSize = 11
shopStatus.Font = Enum.Font.Gotham
shopStatus.TextWrapped = true
shopStatus.Parent = shopFrame

local shopRemote = ReplicatedStorage:WaitForChild("AIUltimateRemotes"):WaitForChild("ShopPurchase") :: RemoteEvent
for index, item in ipairs(Config.ShopItems) do
    local card = Instance.new("Frame")
    card.Name = item.Id
    card.Size = UDim2.new(1, -4, 0, 112)
    card.BackgroundColor3 = Color3.fromRGB(22, 42, 66)
    card.BorderSizePixel = 0
    card.LayoutOrder = index
    card.Parent = shopList
    corner(card, 11)

    local title = Instance.new("TextLabel")
    title.Position = UDim2.fromOffset(10, 7)
    title.Size = UDim2.new(1, -112, 0, 25)
    title.BackgroundTransparency = 1
    title.Text = item.Name
    title.TextColor3 = Config.Colors.White
    title.TextSize = 14
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = card

    local description = Instance.new("TextLabel")
    description.Position = UDim2.fromOffset(10, 34)
    description.Size = UDim2.new(1, -112, 0, 42)
    description.BackgroundTransparency = 1
    description.Text = item.Description .. "\nRequires Gen " .. item.MinGeneration .. " + Stage " .. item.MinStage
    description.TextColor3 = Config.Colors.Muted
    description.TextSize = 10
    description.TextWrapped = true
    description.Font = Enum.Font.Gotham
    description.TextXAlignment = Enum.TextXAlignment.Left
    description.TextYAlignment = Enum.TextYAlignment.Top
    description.Parent = card

    local price = Instance.new("TextLabel")
    price.Position = UDim2.fromOffset(10, 80)
    price.Size = UDim2.new(1, -112, 0, 22)
    price.BackgroundTransparency = 1
    price.Text = "$" .. tostring(item.Price) .. "  |  +" .. tostring(item.ProductionBonus) .. "/sec"
    price.TextColor3 = Config.Colors.Gold
    price.TextSize = 11
    price.Font = Enum.Font.GothamBold
    price.TextXAlignment = Enum.TextXAlignment.Left
    price.Parent = card

    local buy = Instance.new("TextButton")
    buy.Size = UDim2.fromOffset(88, 42)
    buy.Position = UDim2.new(1, -98, 0.5, -21)
    buy.BackgroundColor3 = Config.Colors.Blue
    buy.Text = "BUY"
    buy.TextColor3 = Config.Colors.White
    buy.TextSize = 13
    buy.Font = Enum.Font.GothamBold
    buy.Parent = card
    corner(buy, 9)
    buy.Activated:Connect(function()
        shopStatus.Text = "Checking requirements..."
        shopRemote:FireServer(item.Id)
    end)
end

shopButton.Activated:Connect(function()
    shopFrame.Visible = not shopFrame.Visible
end)
closeShop.Activated:Connect(function()
    shopFrame.Visible = false
end)
shopRemote.OnClientEvent:Connect(function(kind, message)
    if kind == "Result" and typeof(message) == "string" then
        shopStatus.Text = message
    end
end)

local function updateCash()
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash and cash:IsA("IntValue") then cashLabel.Text = "$" .. tostring(cash.Value) end
end
local function updateStats()
    local production = player:GetAttribute("Production") or Config.StartingProduction
    local efficiency = player:GetAttribute("PowerEfficiency") or 1
    local effectiveProduction = math.floor(production * efficiency)
    local gen = player:GetAttribute("AIGeneration") or 1
    local workers = player:GetAttribute("WorkerCount") or 0
    local compute = player:GetAttribute("ComputeModules") or 0
    local cables = player:GetAttribute("CableSpools") or 0
    local cooling = player:GetAttribute("CoolingUnits") or 0
    local linked = player:GetAttribute("CablesConnected") == true
    local cooled = player:GetAttribute("CoolingOnline") == true
    local busy = player:GetAttribute("AITraining") == true
    local dc = player:GetAttribute("DataCenterUnlocked") == true
    local stage = player:GetAttribute("NetworkStage") or 1
    local routers = player:GetAttribute("RouterCount") or 1
    local ports = player:GetAttribute("TotalRouterPorts") or 10
    local capacity = player:GetAttribute("PowerCapacity") or 0
    local demand = player:GetAttribute("PowerDemand") or 0
    local heat = math.floor(player:GetAttribute("Heat") or 0)
    local overheated = player:GetAttribute("Overheated") == true
    outputLabel.Text = "OUTPUT  +" .. tostring(effectiveProduction) .. " / SEC"
    genLabel.Text = "AI GENERATION  " .. tostring(gen) .. " / 10"
    workerLabel.Text = "WORKERS  " .. tostring(workers) .. " / " .. tostring(Config.MaxWorkers)
    suppliesLabel.Text = "COMPUTE " .. compute .. " | CABLE " .. cables .. " | COOL " .. cooling
    linkLabel.Text = linked and (cooled and "POWER + DATA / COOLING ONLINE" or "CABLE LINK / ONLINE") or "INFRASTRUCTURE / OFFLINE"
    linkLabel.TextColor3 = linked and Config.Colors.Cyan or Config.Colors.Muted
    trainingLabel.Text = busy and "AI TRAINING / RUNNING" or "AI TRAINING / STANDBY"
    facilityLabel.Text = dc and "ULTIMATE AI DATA CENTER" or "FACILITY / RESEARCH LAB"
    networkLabel.Text = "NETWORK STAGE " .. stage .. "/5 | " .. routers .. " ROUTERS | " .. ports .. " PORTS"
    powerLabel.Text = (overheated and "OVERHEATED  /  " or "POWER  ") .. demand .. "/" .. capacity .. " | HEAT " .. heat .. "%"
    powerLabel.TextColor3 = overheated and Color3.fromRGB(255, 75, 75) or (heat >= 75 and Config.Colors.Gold or Config.Colors.Cyan)
end
task.spawn(function()
    local stats = player:WaitForChild("leaderstats",20)
    if not stats then return end
    local cash = stats:WaitForChild("Cash",20)
    if cash and cash:IsA("IntValue") then updateCash(); cash:GetPropertyChangedSignal("Value"):Connect(updateCash) end
end)
for _, key in ipairs({"Production","AIGeneration","WorkerCount","ComputeModules","CableSpools","CoolingUnits","CablesConnected","CoolingOnline","AITraining","DataCenterUnlocked","NetworkStage","RouterCount","TotalRouterPorts","PowerCapacity","PowerDemand","Heat","Overheated","PowerEfficiency"}) do
    player:GetAttributeChangedSignal(key):Connect(updateStats)
end
updateStats()
print("Build an AI: Ultimate generation HUD loaded.")
