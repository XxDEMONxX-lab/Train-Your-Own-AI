--!strict
-- Train Your Own AI | UX Version 8.0
-- Mobile-first management interface. Gameplay remains server-authoritative.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local remotes = ReplicatedStorage:WaitForChild("AIUltimateRemotes")
local shopRemote = remotes:WaitForChild("ShopPurchase") :: RemoteEvent
local redeemRemote = remotes:WaitForChild("RedeemCode") :: RemoteEvent
local modelSetupRemote = remotes:WaitForChild("ModelSetup") :: RemoteEvent

local COLORS = {
    Background = Color3.fromRGB(7, 13, 25),
    Surface = Color3.fromRGB(15, 27, 45),
    Surface2 = Color3.fromRGB(21, 38, 60),
    Surface3 = Color3.fromRGB(28, 48, 72),
    Cyan = Config.Colors.Cyan,
    Blue = Config.Colors.Blue,
    Purple = Config.Colors.Purple,
    Gold = Config.Colors.Gold,
    White = Config.Colors.White,
    Muted = Config.Colors.Muted,
    Green = Color3.fromRGB(70, 220, 155),
    Red = Color3.fromRGB(255, 92, 105),
}

local gui = Instance.new("ScreenGui")
gui.Name = "AIUltimateHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local scale = Instance.new("UIScale")
scale.Name = "ResponsiveScale"
scale.Parent = gui
local currentScale = 1
local animationsEnabled = true

local function updateScale()
    local camera = workspace.CurrentCamera
    if camera then
        local width = camera.ViewportSize.X
        scale.Scale = math.clamp(width / 430, 0.72, 1.08) * currentScale
    end
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local function round(parent: Instance, radius: number)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function outline(parent: Instance, color: Color3, transparency: number?)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = 1
    s.Transparency = transparency or 0.55
    s.Parent = parent
    return s
end

local function text(parent: Instance, value: string, size: number, color: Color3, bold: boolean?)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Text = value
    t.TextColor3 = color
    t.TextSize = size
    t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    t.TextWrapped = true
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = parent
    return t
end

local function button(parent: Instance, value: string, color: Color3, height: number?)
    local b = Instance.new("TextButton")
    b.AutoButtonColor = false
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.Text = value
    b.TextColor3 = COLORS.White
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Size = UDim2.new(1, 0, 0, height or 42)
    b.Parent = parent
    round(b, 11)
    b.Activated:Connect(function()
        if animationsEnabled then
            TweenService:Create(b, TweenInfo.new(0.08), {BackgroundTransparency = 0.22}):Play()
            task.delay(0.1, function()
                if b.Parent then TweenService:Create(b, TweenInfo.new(0.12), {BackgroundTransparency = 0}):Play() end
            end)
        end
    end)
    return b
end

local function makeCard(parent: Instance, height: number?)
    local f = Instance.new("Frame")
    f.BackgroundColor3 = COLORS.Surface2
    f.BorderSizePixel = 0
    f.Size = UDim2.new(1, 0, 0, height or 76)
    f.Parent = parent
    round(f, 13)
    return f
end

local function addPadding(parent: Instance, amount: number)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, amount)
    p.PaddingBottom = UDim.new(0, amount)
    p.PaddingLeft = UDim.new(0, amount)
    p.PaddingRight = UDim.new(0, amount)
    p.Parent = parent
end

-- Compact top status strip
local top = Instance.new("Frame")
top.Name = "TopStatus"
top.AnchorPoint = Vector2.new(0.5, 0)
top.Position = UDim2.new(0.5, 0, 0, 8)
top.Size = UDim2.new(1, -20, 0, 58)
top.BackgroundColor3 = COLORS.Surface
top.BorderSizePixel = 0
top.Parent = gui
round(top, 15)
outline(top, COLORS.Cyan, 0.72)

local brand = text(top, "TRAIN YOUR OWN AI", 13, COLORS.Cyan, true)
brand.Position = UDim2.fromOffset(13, 7)
brand.Size = UDim2.new(1, -26, 0, 18)
local cashLabel = text(top, "$500", 19, COLORS.White, true)
cashLabel.Position = UDim2.fromOffset(13, 27)
cashLabel.Size = UDim2.new(0.48, -10, 0, 24)
local incomeLabel = text(top, "+5 / SEC", 12, COLORS.Green, true)
incomeLabel.Position = UDim2.new(0.52, 0, 0, 31)
incomeLabel.Size = UDim2.new(0.44, -10, 0, 18)
incomeLabel.TextXAlignment = Enum.TextXAlignment.Right

-- Main content window
local main = Instance.new("Frame")
main.Name = "ManagementWindow"
main.AnchorPoint = Vector2.new(0.5, 0)
main.Position = UDim2.new(0.5, 0, 0, 76)
main.Size = UDim2.new(1, -20, 1, -145)
main.BackgroundColor3 = COLORS.Background
main.BorderSizePixel = 0
main.Parent = gui
round(main, 17)
outline(main, COLORS.Surface3, 0.35)

local pageHeading = text(main, "COMMAND CENTER", 16, COLORS.White, true)
pageHeading.Position = UDim2.fromOffset(15, 12)
pageHeading.Size = UDim2.new(1, -30, 0, 24)
local pageSubheading = text(main, "Your AI facility at a glance.", 11, COLORS.Muted, false)
pageSubheading.Position = UDim2.fromOffset(15, 36)
pageSubheading.Size = UDim2.new(1, -30, 0, 19)

local pages = Instance.new("Frame")
pages.Name = "Pages"
pages.Position = UDim2.fromOffset(10, 63)
pages.Size = UDim2.new(1, -20, 1, -73)
pages.BackgroundTransparency = 1
pages.Parent = main

local function makePage(name: string)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = COLORS.Cyan
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.fromOffset(0, 0)
    page.Visible = false
    page.Parent = pages
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 9)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    addPadding(page, 2)
    return page
end

local homePage = makePage("Home")
local buildPage = makePage("Build")
local researchPage = makePage("Research")
local workersPage = makePage("Workers")
local inventoryPage = makePage("Inventory")
local statsPage = makePage("Statistics")
local achievementsPage = makePage("Achievements")
local settingsPage = makePage("Settings")
local shopPage = makePage("Shop")
local dataCenterPage = makePage("DataCenter")

local function statCard(parent: Instance, titleText: string, valueText: string, accent: Color3)
    local card = makeCard(parent, 75)
    local title = text(card, titleText, 10, COLORS.Muted, true)
    title.Position = UDim2.fromOffset(11, 10)
    title.Size = UDim2.new(1, -22, 0, 16)
    local value = text(card, valueText, 19, accent, true)
    value.Position = UDim2.fromOffset(11, 31)
    value.Size = UDim2.new(1, -22, 0, 29)
    return value
end

local genValue = statCard(homePage, "AI GENERATION", "1 / 10", COLORS.Gold)
local workerValue = statCard(homePage, "WORKFORCE", "0 / 12", COLORS.Cyan)
local networkValue = statCard(homePage, "NETWORK", "STAGE 1  •  1 ROUTER", COLORS.Cyan)
local powerValue = statCard(homePage, "POWER LOAD", "0 / 0", COLORS.Green)
local heatValue = statCard(homePage, "THERMAL STATUS", "8%  •  NORMAL", COLORS.Green)
local suppliesValue = statCard(homePage, "INVENTORY", "COMPUTE 0  •  CABLE 0  •  COOL 0", COLORS.White)

-- Command-center model overview and live training progress.
local modelOverview = makeCard(homePage, 104)
local modelOverviewTitle = text(modelOverview, "YOUR AI MODEL", 10, COLORS.Cyan, true)
modelOverviewTitle.Position = UDim2.fromOffset(11, 8)
modelOverviewTitle.Size = UDim2.new(1, -22, 0, 16)
local modelOverviewName = text(modelOverview, "BestAI  •  GENERATION 1", 15, COLORS.White, true)
modelOverviewName.Position = UDim2.fromOffset(11, 27)
modelOverviewName.Size = UDim2.new(1, -22, 0, 22)
local modelOverviewMetrics = text(modelOverview, "QUALITY 0  •  DATASET 100  •  SERVER 100%", 10, COLORS.Muted, false)
modelOverviewMetrics.Position = UDim2.fromOffset(11, 52)
modelOverviewMetrics.Size = UDim2.new(1, -22, 0, 17)
local homeProgressBack = Instance.new("Frame")
homeProgressBack.Position = UDim2.fromOffset(11, 77)
homeProgressBack.Size = UDim2.new(1, -22, 0, 10)
homeProgressBack.BackgroundColor3 = COLORS.Surface3
homeProgressBack.BorderSizePixel = 0
homeProgressBack.Parent = modelOverview
round(homeProgressBack, 6)
local homeProgressFill = Instance.new("Frame")
homeProgressFill.Size = UDim2.fromScale(0, 1)
homeProgressFill.BackgroundColor3 = COLORS.Cyan
homeProgressFill.BorderSizePixel = 0
homeProgressFill.Parent = homeProgressBack
round(homeProgressFill, 6)

local dailyPreview = makeCard(homePage, 62)
local dailyPreviewTitle = text(dailyPreview, "DAILY REWARDS", 10, COLORS.Gold, true)
dailyPreviewTitle.Position = UDim2.fromOffset(11, 8)
dailyPreviewTitle.Size = UDim2.new(1, -22, 0, 16)
local dailyPreviewText = text(dailyPreview, "Daily claim rewards are not enabled yet.", 11, COLORS.Muted, false)
dailyPreviewText.Position = UDim2.fromOffset(11, 29)
dailyPreviewText.Size = UDim2.new(1, -22, 0, 22)

local homeNote = makeCard(homePage, 68)
local noteTitle = text(homeNote, "FACILITY STATUS", 10, COLORS.Cyan, true)
noteTitle.Position = UDim2.fromOffset(11, 8)
noteTitle.Size = UDim2.new(1, -22, 0, 16)
local noteValue = text(homeNote, "Systems standing by.", 12, COLORS.White, false)
noteValue.Position = UDim2.fromOffset(11, 28)
noteValue.Size = UDim2.new(1, -22, 0, 30)

-- Build page: live infrastructure telemetry and actionable guidance
local buildPower = statCard(buildPage, "ELECTRICAL CAPACITY / DEMAND", "0 / 0", COLORS.Cyan)
local buildHeat = statCard(buildPage, "FACILITY TEMPERATURE", "8%", COLORS.Green)
local buildCable = statCard(buildPage, "DATA + POWER LINK", "DISCONNECTED", COLORS.Gold)
local buildCooling = statCard(buildPage, "COOLING SYSTEM", "OFFLINE", COLORS.Gold)
local buildHardware = statCard(buildPage, "MANUAL HARDWARE", "0 / 5 INSTALLED", COLORS.Gold)
local buildPatchLinks = statCard(buildPage, "PATCH CABLE ROUTING", "0 / 4 CONNECTED", COLORS.Cyan)
local buildBreaker = statCard(buildPage, "MAIN CIRCUIT BREAKER", "ONLINE", COLORS.Green)
local buildDiagnostics = makeCard(buildPage, 80)
local buildDiagnosticsTitle = text(buildDiagnostics, "SYSTEM READINESS", 10, COLORS.Cyan, true)
buildDiagnosticsTitle.Position = UDim2.fromOffset(11, 8)
buildDiagnosticsTitle.Size = UDim2.new(1, -22, 0, 16)
local buildDiagnosticsValue = text(buildDiagnostics, "ASSEMBLY 0/5  •  LINKS 0/4", 11, COLORS.White, true)
buildDiagnosticsValue.Position = UDim2.fromOffset(11, 29)
buildDiagnosticsValue.Size = UDim2.new(1, -22, 0, 18)
local buildDiagnosticsHint = text(buildDiagnostics, "Complete hardware and cable setup before training.", 10, COLORS.Muted, false)
buildDiagnosticsHint.Position = UDim2.fromOffset(11, 51)
buildDiagnosticsHint.Size = UDim2.new(1, -22, 0, 20)
local buildBenchmark = statCard(buildPage, "LATEST AI BENCHMARK", "NOT TESTED", COLORS.Purple)
local buildHint = makeCard(buildPage, 92)
local buildHintTitle = text(buildHint, "INFRASTRUCTURE CONTROL", 11, COLORS.Cyan, true)
buildHintTitle.Position = UDim2.fromOffset(11, 9)
buildHintTitle.Size = UDim2.new(1, -22, 0, 18)
local buildHintText = text(buildHint, "Use the physical generator, cable port and cooling station on your plot. Generator upgrades are validated by the server.", 11, COLORS.White, false)
buildHintText.Position = UDim2.fromOffset(11, 31)
buildHintText.Size = UDim2.new(1, -22, 0, 51)

-- Research page
local researchGen = statCard(researchPage, "CURRENT AI GENERATION", "1 / 10", COLORS.Gold)
local researchTraining = statCard(researchPage, "TRAINING PROCESS", "STANDBY", COLORS.Purple)
local researchModules = statCard(researchPage, "AVAILABLE COMPUTE MODULES", "0", COLORS.Cyan)
local trainingProgressCard = makeCard(researchPage, 78)
local trainingProgressTitle = text(trainingProgressCard, "LIVE TRAINING PROGRESS", 10, COLORS.Cyan, true)
trainingProgressTitle.Position = UDim2.fromOffset(11, 8)
trainingProgressTitle.Size = UDim2.new(1, -22, 0, 16)
local trainingProgressValue = text(trainingProgressCard, "0%", 13, COLORS.White, true)
trainingProgressValue.Position = UDim2.new(1, -54, 0, 7)
trainingProgressValue.Size = UDim2.fromOffset(43, 18)
trainingProgressValue.TextXAlignment = Enum.TextXAlignment.Right
local trainingProgressBack = Instance.new("Frame")
trainingProgressBack.Position = UDim2.fromOffset(11, 39)
trainingProgressBack.Size = UDim2.new(1, -22, 0, 12)
trainingProgressBack.BackgroundColor3 = COLORS.Surface3
trainingProgressBack.BorderSizePixel = 0
trainingProgressBack.Parent = trainingProgressCard
round(trainingProgressBack, 6)
local trainingProgressFill = Instance.new("Frame")
trainingProgressFill.Size = UDim2.fromScale(0, 1)
trainingProgressFill.BackgroundColor3 = COLORS.Purple
trainingProgressFill.BorderSizePixel = 0
trainingProgressFill.Parent = trainingProgressBack
round(trainingProgressFill, 6)
local trainingHistoryCard = makeCard(researchPage, 94)
local trainingHistoryTitle = text(trainingHistoryCard, "RECENT TRAINING / BENCHMARK HISTORY", 10, COLORS.Cyan, true)
trainingHistoryTitle.Position = UDim2.fromOffset(11, 8)
trainingHistoryTitle.Size = UDim2.new(1, -22, 0, 16)
local trainingHistoryText = text(trainingHistoryCard, "History starts tracking during this session.", 10, COLORS.Muted, false)
trainingHistoryText.Position = UDim2.fromOffset(11, 29)
trainingHistoryText.Size = UDim2.new(1, -22, 0, 55)
local researchHint = makeCard(researchPage, 88)
local researchHintTitle = text(researchHint, "RESEARCH CONSOLE", 11, COLORS.Cyan, true)
researchHintTitle.Position = UDim2.fromOffset(11, 9)
researchHintTitle.Size = UDim2.new(1, -22, 0, 18)
local researchHintText = text(researchHint, "Visit the AI Training console in your facility to start the next generation. Training requirements are checked on the server.", 11, COLORS.White, false)
researchHintText.Position = UDim2.fromOffset(11, 31)
researchHintText.Size = UDim2.new(1, -22, 0, 48)

-- Workers page
local workersCount = statCard(workersPage, "ACTIVE WORKERS", "0 / 12", COLORS.Cyan)
local workersRoles = statCard(workersPage, "AVAILABLE JOB ROLES", "5 ROLES", COLORS.Purple)
local workerImpactCard = makeCard(workersPage, 78)
local workerImpactTitle = text(workerImpactCard, "WORKFORCE CONTRIBUTION", 10, COLORS.Cyan, true)
workerImpactTitle.Position = UDim2.fromOffset(11, 8)
workerImpactTitle.Size = UDim2.new(1, -22, 0, 16)
local workerImpactText = text(workerImpactCard, "Research +0 • Engineering +0 • Maintenance +0", 10, COLORS.White, false)
workerImpactText.Position = UDim2.fromOffset(11, 29)
workerImpactText.Size = UDim2.new(1, -22, 0, 38)
local workersHint = makeCard(workersPage, 100)
local workersHintTitle = text(workersHint, "WORKFORCE MANAGEMENT", 11, COLORS.Cyan, true)
workersHintTitle.Position = UDim2.fromOffset(11, 9)
workersHintTitle.Size = UDim2.new(1, -22, 0, 18)
local workersHintText = text(workersHint, "Hire workers at the physical hiring station on your plot. Roles currently include Engineer, Researcher, Technician, Security and Manager.", 11, COLORS.White, false)
workersHintText.Position = UDim2.fromOffset(11, 31)
workersHintText.Size = UDim2.new(1, -22, 0, 62)
local workerRolesCard = makeCard(workersPage, 82)
local workerRolesTitle = text(workerRolesCard, "AUTO-ASSIGNED ROLE DISTRIBUTION", 10, COLORS.Cyan, true)
workerRolesTitle.Position = UDim2.fromOffset(11, 8)
workerRolesTitle.Size = UDim2.new(1, -22, 0, 16)
local workerRolesValue = text(workerRolesCard, "No workers hired yet.", 10, COLORS.White, false)
workerRolesValue.Position = UDim2.fromOffset(11, 29)
workerRolesValue.Size = UDim2.new(1, -22, 0, 43)

-- Version 4.0: inventory, statistics, achievements and settings.
local inventoryCompute = statCard(inventoryPage, "COMPUTE MODULES", "0", COLORS.Cyan)
local inventoryCables = statCard(inventoryPage, "CABLE SPOOLS", "0", COLORS.Gold)
local inventoryCooling = statCard(inventoryPage, "COOLING UNITS", "0", COLORS.Green)
local inventoryHardware = statCard(inventoryPage, "HARDWARE PARTS", "0", COLORS.Purple)
local inventoryPatchCables = statCard(inventoryPage, "PATCH CABLES", "0", COLORS.Cyan)
local inventoryCapacity = makeCard(inventoryPage, 62)
local inventoryCapacityText = text(inventoryCapacity, "SUPPLY STORAGE  •  Quantities update from your server profile.", 10, COLORS.Muted, false)
inventoryCapacityText.Position = UDim2.fromOffset(11, 10)
inventoryCapacityText.Size = UDim2.new(1, -22, 0, 42)

local statsGeneration = statCard(statsPage, "AI GENERATION", "1 / 10", COLORS.Gold)
local statsProduction = statCard(statsPage, "BASE PRODUCTION", "5 / SEC", COLORS.Green)
local statsEfficiency = statCard(statsPage, "POWER EFFICIENCY", "100%", COLORS.Cyan)
local statsResearch = statCard(statsPage, "RESEARCH LEVEL", "0 / 10", COLORS.Purple)
local statsNetwork = statCard(statsPage, "NETWORK CAPACITY", "10 PORTS", COLORS.Cyan)
local statsFacility = statCard(statsPage, "FACILITY STAGE", "STAGE 1", COLORS.Gold)

local dcStatus = statCard(dataCenterPage, "ULTIMATE DATA CENTER", "LOCKED", COLORS.Purple)
local dcRacks = statCard(dataCenterPage, "ONLINE SERVER RACKS", "0 / 30", COLORS.Cyan)
local dcGpu = statCard(dataCenterPage, "AI GPU CLUSTERS", "0 / 8", COLORS.Gold)
local dcStorage = statCard(dataCenterPage, "MODEL STORAGE", "0 / 5000 TB", COLORS.Green)
local dcLoad = statCard(dataCenterPage, "COMPUTE LOAD", "0%", COLORS.Cyan)
local dcThroughput = statCard(dataCenterPage, "AI COMPUTE THROUGHPUT", "0 TFLOPS", COLORS.Purple)
local dcTraining = statCard(dataCenterPage, "LIVE TRAINING PROGRESS", "STANDBY • 0%", COLORS.Gold)
local dcHealth = statCard(dataCenterPage, "SERVER HEALTH", "100%", COLORS.Green)
local dcDataset = statCard(dataCenterPage, "DATASET QUALITY", "50", COLORS.Cyan)
local dcHint = makeCard(dataCenterPage, 86)
local dcHintText = text(dcHint, "Reach Generation 9 to open the multi-floor Stage 5 data center. Generation 10 + Research Level 10 unlocks the Ultimate AI Core bonus. AI models train digitally on GPU clusters.", 11, COLORS.White, false)
dcHintText.Position = UDim2.fromOffset(11, 12)
dcHintText.Size = UDim2.new(1, -22, 0, 62)
local dcAlerts = makeCard(dataCenterPage, 76)
local dcAlertsTitle = text(dcAlerts, "OPERATIONS ALERTS", 10, COLORS.Gold, true)
dcAlertsTitle.Position = UDim2.fromOffset(11, 8)
dcAlertsTitle.Size = UDim2.new(1, -22, 0, 16)
local dcAlertsText = text(dcAlerts, "No critical alerts detected.", 10, COLORS.White, false)
dcAlertsText.Position = UDim2.fromOffset(11, 29)
dcAlertsText.Size = UDim2.new(1, -22, 0, 38)

local achievementCards: {[string]: TextLabel} = {}
local achievementStates: {[string]: boolean} = {}
local function achievementNumber(name: string, fallback: number): number
    local value = player:GetAttribute(name)
    return typeof(value) == "number" and value or fallback
end
local achievementDefinitions = {
    {Id = "first_generation", Title = "FIRST INTELLIGENCE", Detail = "Reach AI Generation 2.", Check = function() return achievementNumber("AIGeneration", 1) >= 2 end},
    {Id = "team_builder", Title = "TEAM BUILDER", Detail = "Hire 5 workers.", Check = function() return achievementNumber("WorkerCount", 0) >= 5 end},
    {Id = "full_team", Title = "FULL WORKFORCE", Detail = "Hire all 12 workers.", Check = function() return achievementNumber("WorkerCount", 0) >= Config.MaxWorkers end},
    {Id = "network_pro", Title = "NETWORK EXPANSION", Detail = "Reach Network Stage 4.", Check = function() return achievementNumber("NetworkStage", 1) >= 4 end},
    {Id = "power_ready", Title = "POWER ENGINEER", Detail = "Upgrade power at least once.", Check = function() return achievementNumber("PowerLevel", 0) >= 1 end},
    {Id = "cooling_online", Title = "COOLING ONLINE", Detail = "Bring facility cooling online.", Check = function() return player:GetAttribute("CoolingOnline") == true end},
    {Id = "ultimate_ai", Title = "ULTIMATE INTELLIGENCE", Detail = "Reach AI Generation 10.", Check = function() return achievementNumber("AIGeneration", 1) >= 10 end},
    {Id = "data_center", Title = "DATA CENTER TYCOON", Detail = "Unlock the Ultimate Data Center.", Check = function() return player:GetAttribute("DataCenterUnlocked") == true end},
}
for index, definition in ipairs(achievementDefinitions) do
    local card = makeCard(achievementsPage, 64)
    card.LayoutOrder = index
    local titleLabel = text(card, definition.Title, 11, COLORS.Gold, true)
    titleLabel.Position = UDim2.fromOffset(11, 8)
    titleLabel.Size = UDim2.new(1, -22, 0, 18)
    local detailLabel = text(card, definition.Detail, 10, COLORS.Muted, false)
    detailLabel.Position = UDim2.fromOffset(11, 29)
    detailLabel.Size = UDim2.new(0.72, -11, 0, 25)
    local statusLabel = text(card, "LOCKED", 10, COLORS.Red, true)
    statusLabel.Position = UDim2.new(0.72, 0, 0, 25)
    statusLabel.Size = UDim2.new(0.28, -10, 0, 22)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Right
    achievementCards[definition.Id] = statusLabel
end

local notificationHistoryCard = makeCard(settingsPage, 74)
local notificationHistoryTitle = text(notificationHistoryCard, "NOTIFICATION CENTER", 11, COLORS.Cyan, true)
notificationHistoryTitle.Position = UDim2.fromOffset(11, 8)
notificationHistoryTitle.Size = UDim2.new(1, -22, 0, 18)
local notificationHistoryValue = text(notificationHistoryCard, "No recent notifications.", 10, COLORS.Muted, false)
notificationHistoryValue.Position = UDim2.fromOffset(11, 31)
notificationHistoryValue.Size = UDim2.new(1, -22, 0, 32)

local animationCard = makeCard(settingsPage, 58)
local animationLabel = text(animationCard, "UI ANIMATIONS  •  ON", 11, COLORS.White, true)
animationLabel.Position = UDim2.fromOffset(11, 17)
animationLabel.Size = UDim2.new(0.62, -11, 0, 20)
local animationToggle = button(animationCard, "ON", COLORS.Green, 30)
animationToggle.Position = UDim2.new(0.72, 0, 0, 13)
animationToggle.Size = UDim2.new(0.24, -4, 0, 32)
animationToggle.Activated:Connect(function()
    animationsEnabled = not animationsEnabled
    animationLabel.Text = "UI ANIMATIONS  •  " .. (animationsEnabled and "ON" or "OFF")
    animationToggle.Text = animationsEnabled and "ON" or "OFF"
    animationToggle.BackgroundColor3 = animationsEnabled and COLORS.Green or COLORS.Surface3
end)

local settingsDescription = makeCard(settingsPage, 70)
local settingsDescriptionText = text(settingsDescription, "DISPLAY SETTINGS", 11, COLORS.Cyan, true)
settingsDescriptionText.Position = UDim2.fromOffset(11, 8)
settingsDescriptionText.Size = UDim2.new(1, -22, 0, 18)
local settingsValueText = text(settingsDescription, "Adjust interface scale for your device.", 10, COLORS.Muted, false)
settingsValueText.Position = UDim2.fromOffset(11, 31)
settingsValueText.Size = UDim2.new(1, -22, 0, 24)
local scaleCard = makeCard(settingsPage, 58)
local scaleLabel = text(scaleCard, "UI SCALE  •  100%", 11, COLORS.White, true)
scaleLabel.Position = UDim2.fromOffset(11, 7)
scaleLabel.Size = UDim2.new(0.55, -11, 0, 18)
local scaleDown = button(scaleCard, "−", COLORS.Surface3, 30)
scaleDown.Position = UDim2.new(0.62, 0, 0, 13)
scaleDown.Size = UDim2.new(0.16, -4, 0, 32)
local scaleUp = button(scaleCard, "+", COLORS.Blue, 30)
scaleUp.Position = UDim2.new(0.82, 0, 0, 13)
scaleUp.Size = UDim2.new(0.16, -4, 0, 32)
local function applyScale()
    local camera = workspace.CurrentCamera
    local width = camera and camera.ViewportSize.X or 430
    local deviceScale = math.clamp(width / 430, 0.72, 1.08)
    scale.Scale = deviceScale * currentScale
    scaleLabel.Text = "UI SCALE  •  " .. tostring(math.floor(currentScale * 100)) .. "%"
end
scaleDown.Activated:Connect(function()
    currentScale = math.max(0.8, math.floor((currentScale - 0.05) * 100 + 0.5) / 100)
    applyScale()
end)
scaleUp.Activated:Connect(function()
    currentScale = math.min(1.2, math.floor((currentScale + 0.05) * 100 + 0.5) / 100)
    applyScale()
end)

-- Shop page catalogue, purchase confirmation stays client-side only; server remains authoritative.
local notify: (string, boolean?) -> ()
local shopIntro = makeCard(shopPage, 55)
shopIntro.LayoutOrder = 1
local shopIntroText = text(shopIntro, "Expand your campus with production-boosting facilities.", 11, COLORS.Muted, false)
shopIntroText.Position = UDim2.fromOffset(11, 10)
shopIntroText.Size = UDim2.new(1, -22, 0, 35)

-- Redeem codes panel
local redeemCard = makeCard(shopPage, 142)
redeemCard.Name = "RedeemCodes"
redeemCard.LayoutOrder = 2
local redeemTitle = text(redeemCard, "REDEEM A CODE", 12, COLORS.Cyan, true)
redeemTitle.Position = UDim2.fromOffset(11, 9)
redeemTitle.Size = UDim2.new(1, -22, 0, 18)
local redeemDescription = text(redeemCard, "Enter a code to claim a one-time reward.", 10, COLORS.Muted, false)
redeemDescription.Position = UDim2.fromOffset(11, 29)
redeemDescription.Size = UDim2.new(1, -22, 0, 17)
local redeemInput = Instance.new("TextBox")
redeemInput.Name = "RedeemCodeInput"
redeemInput.Position = UDim2.fromOffset(11, 53)
redeemInput.Size = UDim2.new(1, -22, 0, 36)
redeemInput.BackgroundColor3 = COLORS.Surface3
redeemInput.BorderSizePixel = 0
redeemInput.PlaceholderText = "ENTER CODE"
redeemInput.PlaceholderColor3 = COLORS.Muted
redeemInput.Text = ""
redeemInput.ClearTextOnFocus = false
redeemInput.TextColor3 = COLORS.White
redeemInput.TextSize = 13
redeemInput.Font = Enum.Font.GothamBold
redeemInput.TextXAlignment = Enum.TextXAlignment.Center
redeemInput.MaxLength = 32
redeemInput.Parent = redeemCard
round(redeemInput, 9)
local redeemButton = button(redeemCard, "REDEEM CODE", COLORS.Purple, 34)
redeemButton.Position = UDim2.fromOffset(11, 98)
redeemButton.Size = UDim2.new(1, -22, 0, 34)
local redeemPending = false
local function submitRedeemCode()
    if redeemPending then return end
    local code = string.upper(string.gsub(redeemInput.Text, "%s+", ""))
    if code == "" then
        notify("Enter a redeem code first.", false)
        return
    end
    redeemPending = true
    redeemButton.Text = "CHECKING..."
    redeemRemote:FireServer(code)
    task.delay(1.5, function()
        redeemPending = false
        if redeemButton.Parent then redeemButton.Text = "REDEEM CODE" end
    end)
end
redeemButton.Activated:Connect(submitRedeemCode)
redeemInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then submitRedeemCode() end
end)

local shopStatus = makeCard(shopPage, 48)
shopStatus.LayoutOrder = 3
local shopStatusText = text(shopStatus, "Select a facility to review its requirements.", 11, COLORS.Muted, false)
shopStatusText.Position = UDim2.fromOffset(11, 7)
shopStatusText.Size = UDim2.new(1, -22, 0, 34)
local shopCompare = makeCard(shopPage, 72)
shopCompare.LayoutOrder = 4
local shopCompareTitle = text(shopCompare, "UPGRADE VALUE GUIDE", 10, COLORS.Cyan, true)
shopCompareTitle.Position = UDim2.fromOffset(11, 7)
shopCompareTitle.Size = UDim2.new(1, -22, 0, 16)
local shopCompareText = text(shopCompare, "Compare facility cost, production gain and estimated payback.", 10, COLORS.White, false)
shopCompareText.Position = UDim2.fromOffset(11, 27)
shopCompareText.Size = UDim2.new(1, -22, 0, 36)
local shopFilterCard = makeCard(shopPage, 44)
shopFilterCard.LayoutOrder = 5
local shopSearch = Instance.new("TextBox")
shopSearch.Name = "ShopSearch"
shopSearch.Position = UDim2.fromOffset(9, 6)
shopSearch.Size = UDim2.new(0.48, -9, 0, 32)
shopSearch.BackgroundColor3 = COLORS.Surface3
shopSearch.BorderSizePixel = 0
shopSearch.PlaceholderText = "Search facilities"
shopSearch.PlaceholderColor3 = COLORS.Muted
shopSearch.Text = ""
shopSearch.TextColor3 = COLORS.White
shopSearch.TextSize = 10
shopSearch.Font = Enum.Font.Gotham
shopSearch.ClearTextOnFocus = false
shopSearch.Parent = shopFilterCard
round(shopSearch, 8)
local shopFilterButton = button(shopFilterCard, "ALL ITEMS", COLORS.Blue, 32)
shopFilterButton.Position = UDim2.new(0.52, 0, 0, 6)
shopFilterButton.Size = UDim2.new(0.45, -9, 0, 32)
local shopFilterMode = "ALL"
local shopCards: {any} = {}
local compareSelection: {any} = {}
local function updateShopComparison()
    if #compareSelection == 0 then
        shopCompareText.Text = "Tap COMPARE on two facilities to review cost, production gain and estimated payback."
    elseif #compareSelection == 1 then
        local first = compareSelection[1]
        shopCompareText.Text = "First: " .. first.Name .. " • $" .. tostring(first.Price) .. " • +" .. tostring(first.ProductionBonus) .. "/sec. Choose another facility."
    else
        local a, b = compareSelection[1], compareSelection[2]
        local payA = a.ProductionBonus > 0 and math.ceil(a.Price / a.ProductionBonus) or 0
        local payB = b.ProductionBonus > 0 and math.ceil(b.Price / b.ProductionBonus) or 0
        shopCompareText.Text = a.Name .. ": $" .. a.Price .. ", +" .. a.ProductionBonus .. "/sec, ~" .. payA .. " sec.  |  " .. b.Name .. ": $" .. b.Price .. ", +" .. b.ProductionBonus .. "/sec, ~" .. payB .. " sec."
    end
end
local function refreshShopFilters()
    local query = string.lower(shopSearch.Text)
    local cashAmount = 0
    local stats = player:FindFirstChild("leaderstats")
    local cashValue = stats and stats:FindFirstChild("Cash")
    if cashValue and cashValue:IsA("IntValue") then cashAmount = cashValue.Value end
    local generationValue = player:GetAttribute("AIGeneration")
    local stageValue = player:GetAttribute("NetworkStage")
    local generation = typeof(generationValue) == "number" and generationValue or 1
    local stage = typeof(stageValue) == "number" and stageValue or 1
    for _, entry in ipairs(shopCards) do
        local item = entry.Item
        local eligible = generation >= item.MinGeneration and stage >= item.MinStage
        local affordable = cashAmount >= item.Price
        local matchesSearch = query == "" or string.find(string.lower(item.Name .. " " .. item.Description), query, 1, true) ~= nil
        local matchesMode = shopFilterMode == "ALL"
            or (shopFilterMode == "AFFORDABLE" and affordable)
            or (shopFilterMode == "UNLOCKED" and eligible)
        entry.Card.Visible = matchesSearch and matchesMode
        entry.Buy.Text = eligible and (affordable and ("REVIEW • $" .. tostring(item.Price)) or ("NEED $" .. tostring(item.Price - cashAmount))) or ("LOCKED • GEN " .. tostring(item.MinGeneration))
        entry.Buy.BackgroundColor3 = eligible and (affordable and COLORS.Blue or COLORS.Surface3) or COLORS.Surface
    end
    shopFilterButton.Text = shopFilterMode
end
shopSearch:GetPropertyChangedSignal("Text"):Connect(refreshShopFilters)
shopFilterButton.Activated:Connect(function()
    shopFilterMode = shopFilterMode == "ALL" and "AFFORDABLE" or (shopFilterMode == "AFFORDABLE" and "UNLOCKED" or "ALL")
    refreshShopFilters()
end)

local confirmOverlay = Instance.new("Frame")
confirmOverlay.Name = "PurchaseConfirmation"
confirmOverlay.Size = UDim2.fromScale(1, 1)
confirmOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
confirmOverlay.BackgroundTransparency = 0.28
confirmOverlay.Visible = false
confirmOverlay.ZIndex = 30
confirmOverlay.Parent = gui

local confirmCard = Instance.new("Frame")
confirmCard.AnchorPoint = Vector2.new(0.5, 0.5)
confirmCard.Position = UDim2.fromScale(0.5, 0.5)
confirmCard.Size = UDim2.new(1, -42, 0, 190)
confirmCard.BackgroundColor3 = COLORS.Surface
confirmCard.BorderSizePixel = 0
confirmCard.ZIndex = 31
confirmCard.Parent = confirmOverlay
round(confirmCard, 16)
outline(confirmCard, COLORS.Cyan, 0.25)

local confirmTitle = text(confirmCard, "CONFIRM PURCHASE", 15, COLORS.Cyan, true)
confirmTitle.Position = UDim2.fromOffset(14, 14)
confirmTitle.Size = UDim2.new(1, -28, 0, 24)
confirmTitle.ZIndex = 32
local confirmDescription = text(confirmCard, "Purchase this facility?", 12, COLORS.White, false)
confirmDescription.Position = UDim2.fromOffset(14, 45)
confirmDescription.Size = UDim2.new(1, -28, 0, 48)
confirmDescription.ZIndex = 32
local confirmYes = button(confirmCard, "CONFIRM", COLORS.Blue, 40)
confirmYes.Position = UDim2.new(0, 14, 1, -54)
confirmYes.Size = UDim2.new(0.5, -19, 0, 40)
confirmYes.ZIndex = 32
local confirmNo = button(confirmCard, "CANCEL", COLORS.Surface3, 40)
confirmNo.Position = UDim2.new(0.5, 5, 1, -54)
confirmNo.Size = UDim2.new(0.5, -19, 0, 40)
confirmNo.ZIndex = 32

local selectedItem: any = nil
local purchasePending = false

for index, item in ipairs(Config.ShopItems) do
    local card = makeCard(shopPage, 122)
    card.Name = item.Id
    card.LayoutOrder = index + 5
    local titleLabel = text(card, item.Name, 13, COLORS.White, true)
    titleLabel.Position = UDim2.fromOffset(11, 9)
    titleLabel.Size = UDim2.new(1, -22, 0, 20)
    local desc = text(card, item.Description, 10, COLORS.Muted, false)
    desc.Position = UDim2.fromOffset(11, 32)
    desc.Size = UDim2.new(1, -22, 0, 30)
    local payback = item.ProductionBonus > 0 and math.ceil(item.Price / item.ProductionBonus) or 0
    local requirement = text(card, "GEN " .. item.MinGeneration .. " • STAGE " .. item.MinStage .. " • +" .. item.ProductionBonus .. "/SEC • ~" .. tostring(payback) .. " SEC PAYBACK", 9, COLORS.Gold, true)
    requirement.Position = UDim2.fromOffset(11, 65)
    requirement.Size = UDim2.new(1, -22, 0, 18)
    local buy = button(card, "REVIEW  •  $" .. tostring(item.Price), COLORS.Blue, 30)
    buy.Position = UDim2.new(0, 11, 1, -38)
    buy.Size = UDim2.new(0.57, -15, 0, 30)
    local compareButton = button(card, "COMPARE", COLORS.Surface3, 30)
    compareButton.Position = UDim2.new(0.59, 0, 1, -38)
    compareButton.Size = UDim2.new(0.41, -11, 0, 30)
    compareButton.Activated:Connect(function()
        local alreadySelected = false
        for i, selected in ipairs(compareSelection) do
            if selected.Id == item.Id then
                table.remove(compareSelection, i)
                alreadySelected = true
                break
            end
        end
        if not alreadySelected then
            if #compareSelection >= 2 then table.remove(compareSelection, 1) end
            table.insert(compareSelection, item)
        end
        updateShopComparison()
    end)
    table.insert(shopCards, {Item = item, Card = card, Buy = buy})
    buy.Activated:Connect(function()
        selectedItem = item
        confirmTitle.Text = "PURCHASE " .. string.upper(item.Name)
        confirmDescription.Text = "$" .. tostring(item.Price) .. "  •  +" .. tostring(item.ProductionBonus) .. " production/sec\nRequires AI Gen " .. item.MinGeneration .. " and Stage " .. item.MinStage .. "."
        confirmOverlay.Visible = true
        confirmCard.Size = UDim2.new(1, -42, 0, 176)
    end)
end

refreshShopFilters()

confirmNo.Activated:Connect(function()
    confirmOverlay.Visible = false
    selectedItem = nil
end)
confirmYes.Activated:Connect(function()
    if not selectedItem or purchasePending then return end
    purchasePending = true
    confirmYes.Text = "SENDING..."
    shopStatusText.Text = "Purchase request sent. Waiting for server..."
    shopRemote:FireServer(selectedItem.Id)
    confirmOverlay.Visible = false
    selectedItem = nil
    task.delay(2, function()
        purchasePending = false
        if confirmYes.Parent then confirmYes.Text = "CONFIRM" end
    end)
end)

-- Toast notifications
local toast = Instance.new("TextLabel")
toast.Name = "NotificationToast"
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 143)
toast.Size = UDim2.new(1, -34, 0, 38)
toast.BackgroundColor3 = COLORS.Surface3
toast.BackgroundTransparency = 0.05
toast.BorderSizePixel = 0
toast.Text = ""
toast.TextColor3 = COLORS.White
toast.TextSize = 11
toast.Font = Enum.Font.GothamBold
toast.TextWrapped = true
toast.Visible = false
toast.ZIndex = 25
toast.Parent = gui
round(toast, 10)
outline(toast, COLORS.Cyan, 0.5)
local toastToken = 0
local notificationHistory: {string} = {}
notify = function(message: string, success: boolean?)
    toastToken += 1
    local token = toastToken
    toast.Text = message
    table.insert(notificationHistory, 1, message)
    while #notificationHistory > 5 do table.remove(notificationHistory) end
    notificationHistoryValue.Text = table.concat(notificationHistory, "\n")
    notificationHistoryValue.TextColor3 = success == false and COLORS.Red or COLORS.Muted
    toast.TextColor3 = success == false and COLORS.Red or COLORS.White
    toast.Visible = true
    toast.BackgroundTransparency = 0.05
    task.delay(3, function()
        if token == toastToken and toast.Parent then
            local tween = TweenService:Create(toast, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextTransparency = 1})
            tween:Play()
            tween.Completed:Wait()
            if token == toastToken then
                toast.Visible = false
                toast.TextTransparency = 0
            end
        end
    end)
end

shopRemote.OnClientEvent:Connect(function(kind, message)
    if kind == "Result" and typeof(message) == "string" then
        shopStatusText.Text = message
        notify(message, not string.find(string.lower(message), "not") and not string.find(string.lower(message), "failed"))
    end
end)

redeemRemote.OnClientEvent:Connect(function(kind, message, success)
    if kind == "Result" and typeof(message) == "string" then
        notify(message, success == true)
        if success == true then redeemInput.Text = "" end
    end
end)

-- Bottom navigation
local nav = Instance.new("ScrollingFrame")
nav.Name = "BottomNavigation"
nav.AnchorPoint = Vector2.new(0.5, 1)
nav.Position = UDim2.new(0.5, 0, 1, -8)
nav.Size = UDim2.new(1, -20, 0, 54)
nav.BackgroundColor3 = COLORS.Surface
nav.BorderSizePixel = 0
nav.ScrollBarThickness = 2
nav.ScrollBarImageColor3 = COLORS.Cyan
nav.ScrollingDirection = Enum.ScrollingDirection.X
nav.AutomaticCanvasSize = Enum.AutomaticSize.X
nav.CanvasSize = UDim2.fromOffset(0, 0)
nav.Parent = gui
round(nav, 15)
outline(nav, COLORS.Cyan, 0.72)

local navLayout = Instance.new("UIListLayout")
navLayout.FillDirection = Enum.FillDirection.Horizontal
navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
navLayout.VerticalAlignment = Enum.VerticalAlignment.Center
navLayout.Padding = UDim.new(0, 5)
navLayout.Parent = nav
addPadding(nav, 6)

local navItems = {
    {Name = "HOME", Page = homePage, Heading = "COMMAND CENTER", Sub = "Your AI facility at a glance.", Accent = COLORS.Cyan},
    {Name = "BUILD", Page = buildPage, Heading = "INFRASTRUCTURE", Sub = "Power, cooling and network systems.", Accent = COLORS.Green},
    {Name = "RESEARCH", Page = researchPage, Heading = "AI RESEARCH", Sub = "Train and advance your AI generation.", Accent = COLORS.Gold},
    {Name = "WORKERS", Page = workersPage, Heading = "WORKFORCE", Sub = "Review your facility team.", Accent = COLORS.Purple},
    {Name = "ITEMS", Page = inventoryPage, Heading = "INVENTORY", Sub = "Track your facility supplies.", Accent = COLORS.Gold},
    {Name = "STATS", Page = statsPage, Heading = "STATISTICS", Sub = "Monitor your current progression.", Accent = COLORS.Green},
    {Name = "AWARDS", Page = achievementsPage, Heading = "ACHIEVEMENTS", Sub = "Track your progression milestones.", Accent = COLORS.Gold},
    {Name = "SETTINGS", Page = settingsPage, Heading = "SETTINGS", Sub = "Adjust your interface preferences.", Accent = COLORS.Cyan},
    {Name = "SHOP", Page = shopPage, Heading = "FACILITY SHOP", Sub = "Purchase buildings and expand production.", Accent = COLORS.Cyan},
    {Name = "DATA CENTER", Page = dataCenterPage, Heading = "ULTIMATE AI DATA CENTER", Sub = "Monitor server racks, GPU clusters and AI training.", Accent = COLORS.Purple},
}
local navButtons: {TextButton} = {}
local activePage = homePage

local function selectPage(item: any)
    activePage = item.Page
    for _, page in ipairs({homePage, buildPage, researchPage, workersPage, inventoryPage, statsPage, achievementsPage, settingsPage, shopPage, dataCenterPage}) do
        page.Visible = page == activePage
    end
    pageHeading.Text = item.Heading
    pageSubheading.Text = item.Sub
    for i, navButton in ipairs(navButtons) do
        local chosen = navItems[i].Page == activePage
        navButton.BackgroundColor3 = chosen and COLORS.Surface3 or COLORS.Surface
        navButton.TextColor3 = chosen and navItems[i].Accent or COLORS.Muted
    end
end

for _, item in ipairs(navItems) do
    local b = Instance.new("TextButton")
    b.Name = item.Name .. "Tab"
    b.AutoButtonColor = false
    b.BackgroundColor3 = COLORS.Surface
    b.BorderSizePixel = 0
    b.Size = UDim2.fromOffset(76, 1)
    b.Text = item.Name
    b.TextColor3 = COLORS.Muted
    b.TextSize = 9
    b.Font = Enum.Font.GothamBold
    b.Parent = nav
    round(b, 10)
    table.insert(navButtons, b)
    b.Activated:Connect(function() selectPage(item) end)
end
selectPage(navItems[1])

-- Live telemetry from server-owned attributes
local function attributeNumber(name: string, fallback: number): number
    local value = player:GetAttribute(name)
    return typeof(value) == "number" and value or fallback
end

local function updateCash()
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash and cash:IsA("IntValue") then
        cashLabel.Text = "$" .. tostring(cash.Value)
    end
end

local function updateStats()
    local production = attributeNumber("Production", Config.StartingProduction)
    local efficiency = attributeNumber("PowerEfficiency", 1)
    local effectiveProduction = math.floor(production * efficiency)
    local generation = attributeNumber("AIGeneration", 1)
    local workers = attributeNumber("WorkerCount", 0)
    local compute = attributeNumber("ComputeModules", 0)
    local cables = attributeNumber("CableSpools", 0)
    local cooling = attributeNumber("CoolingUnits", 0)
    local stage = attributeNumber("NetworkStage", 1)
    local routers = attributeNumber("RouterCount", 1)
    local ports = attributeNumber("TotalRouterPorts", 10)
    local capacity = attributeNumber("PowerCapacity", 0)
    local demand = attributeNumber("PowerDemand", 0)
    local heat = math.floor(attributeNumber("Heat", 0))
    local linked = player:GetAttribute("CablesConnected") == true
    local cooled = player:GetAttribute("CoolingOnline") == true
    local training = player:GetAttribute("AITraining") == true
    local overheated = player:GetAttribute("Overheated") == true
    local unlocked = player:GetAttribute("DataCenterUnlocked") == true
    local installed = 0
    for _, key in ipairs({"Hardware_CPU","Hardware_RAM","Hardware_GPU","Hardware_PSU","Hardware_FAN"}) do if player:GetAttribute(key)==true then installed+=1 end end
    local patchLinks = attributeNumber("CableLinks",0)
    local tripped = player:GetAttribute("PowerTripped")==true
    local grade = player:GetAttribute("LastModelGrade")
    local score = attributeNumber("LastModelScore",0)

    incomeLabel.Text = "+" .. tostring(effectiveProduction) .. " / SEC"
    genValue.Text = tostring(generation) .. " / 10"
    workerValue.Text = tostring(workers) .. " / " .. tostring(Config.MaxWorkers)
    networkValue.Text = "STAGE " .. stage .. "  •  " .. routers .. " ROUTER(S)"
    powerValue.Text = tostring(demand) .. " / " .. tostring(capacity)
    heatValue.Text = tostring(heat) .. "%  •  " .. (overheated and "OVERHEATED" or "NORMAL")
    heatValue.TextColor3 = overheated and COLORS.Red or (heat >= 75 and COLORS.Gold or COLORS.Green)
    suppliesValue.Text = "COMPUTE " .. compute .. "  •  CABLE " .. cables .. "  •  COOL " .. cooling
    local contractActive = player:GetAttribute("ActiveContract") == true
    local contractProgress = attributeNumber("ContractProgress", 0)
    noteValue.Text = contractActive and ("AI client contract • " .. tostring(contractProgress) .. "%") or (unlocked and "Ultimate AI Data Center unlocked." or (training and "AI training is currently running." or "Facility systems are ready for your next upgrade."))
    buildPower.Text = tostring(demand) .. " / " .. tostring(capacity)
    buildHeat.Text = tostring(heat) .. "%  •  " .. (overheated and "OVERHEATED" or "STABLE")
    buildHeat.TextColor3 = overheated and COLORS.Red or (heat >= 75 and COLORS.Gold or COLORS.Green)
    buildCable.Text = linked and "CONNECTED" or "DISCONNECTED"
    buildCable.TextColor3 = linked and COLORS.Green or COLORS.Gold
    buildCooling.Text = cooled and "ONLINE" or "OFFLINE"
    buildCooling.TextColor3 = cooled and COLORS.Green or COLORS.Gold
    buildHardware.Text = tostring(installed) .. " / 5 INSTALLED"
    buildHardware.TextColor3 = installed==4 and COLORS.Green or COLORS.Gold
    buildPatchLinks.Text = tostring(patchLinks) .. " / 4 CONNECTED"
    buildPatchLinks.TextColor3 = patchLinks==4 and COLORS.Green or COLORS.Gold
    buildBreaker.Text = tripped and "TRIPPED • RESET REQUIRED" or "ONLINE"
    buildBreaker.TextColor3 = tripped and COLORS.Red or COLORS.Green
    buildBenchmark.Text = typeof(grade)=="string" and grade~="" and (grade .. " GRADE • " .. tostring(score) .. " PTS") or "NOT TESTED"
    researchGen.Text = tostring(generation) .. " / 10"
    local trainingPause = player:GetAttribute("TrainingPausedReason")
    researchTraining.Text = training and ((typeof(trainingPause) == "string" and trainingPause ~= "") and trainingPause or ("TRAINING • " .. tostring(attributeNumber("AITrainingProgress", 0)) .. "%")) or "STANDBY"
    researchModules.Text = tostring(compute)
    workersCount.Text = tostring(workers) .. " / " .. tostring(Config.MaxWorkers)
    workerImpactText.Text = workers > 0
        and ("Engineer " .. tostring(roleCounts.Engineer or 0) .. " • Researcher " .. tostring(roleCounts.Researcher or 0)
            .. " • Technician " .. tostring(roleCounts.Technician or 0) .. " • Security " .. tostring(roleCounts.Security or 0)
            .. " • Manager " .. tostring(roleCounts.Manager or 0))
        or "No workers assigned. Hire at the physical hiring station."
    local roleCounts = {}
    for _, role in ipairs(Config.WorkerRoles) do roleCounts[role] = 0 end
    for workerIndex = 1, workers do
        local role = Config.WorkerRoles[((workerIndex - 1) % #Config.WorkerRoles) + 1]
        roleCounts[role] = (roleCounts[role] or 0) + 1
    end
    local roleParts = {}
    for _, role in ipairs(Config.WorkerRoles) do
        if (roleCounts[role] or 0) > 0 then
            table.insert(roleParts, role .. " " .. tostring(roleCounts[role]))
        end
    end
    workerRolesValue.Text = #roleParts > 0 and table.concat(roleParts, "  •  ") or "No workers hired yet."
    inventoryCompute.Text = tostring(compute)
    inventoryCables.Text = tostring(cables)
    inventoryCooling.Text = tostring(cooling)
    inventoryHardware.Text = tostring(attributeNumber("HardwareParts",0))
    inventoryPatchCables.Text = tostring(attributeNumber("PatchCables",0))
    statsGeneration.Text = tostring(generation) .. " / 10"
    statsProduction.Text = tostring(production) .. " / SEC"
    statsEfficiency.Text = tostring(math.floor(efficiency * 100)) .. "%"
    statsResearch.Text = tostring(attributeNumber("UpgradeLevel", 0)) .. " / " .. tostring(Config.MaxUpgradeLevel)
    statsNetwork.Text = tostring(ports) .. " PORTS  •  " .. tostring(routers) .. " ROUTER(S)"
    statsFacility.Text = "STAGE " .. tostring(stage)
    local dcUnlocked = stage >= 5
    local serverRacks = attributeNumber("DataCenterServerRacksOnline", 0)
    local gpuClusters = attributeNumber("DataCenterGPUClustersOnline", 0)
    local storageUsed = attributeNumber("DataCenterStorageUsedTB", 0)
    local computeLoad = attributeNumber("DataCenterComputeLoad", 0)
    local throughput = attributeNumber("DataCenterThroughputTFLOPS", 0)
    local trainingProgress = attributeNumber("AITrainingProgress", 0)
    local modelName = player:GetAttribute("ModelName") or "BestAI"
    local trainingProgressValueNumber = math.clamp(attributeNumber("AITrainingProgress", 0), 0, 100)
    local modelQualityValue = attributeNumber("ModelQuality", 0)
    local datasetSizeValue = attributeNumber("DatasetSize", 100)
    local datasetQualityValue = attributeNumber("DatasetQuality", 50)
    local serverHealthValue = attributeNumber("ServerHealth", 100)
    modelOverviewName.Text = tostring(modelName) .. "  •  GENERATION " .. tostring(generation)
    modelOverviewMetrics.Text = "QUALITY " .. tostring(modelQualityValue) .. "  •  DATA " .. tostring(datasetSizeValue) .. "  •  SERVER " .. tostring(serverHealthValue) .. "%"
    homeProgressFill.Size = UDim2.fromScale(trainingProgressValueNumber / 100, 1)
    trainingProgressValue.Text = tostring(math.floor(trainingProgressValueNumber)) .. "%"
    trainingProgressFill.Size = UDim2.fromScale(trainingProgressValueNumber / 100, 1)
    buildDiagnosticsValue.Text = "ASSEMBLY " .. tostring(installed) .. "/5  •  LINKS " .. tostring(patchLinks) .. "/4"
    buildDiagnosticsHint.Text = (installed == 5 and patchLinks == 4 and linked and cooled) and "Infrastructure is ready for AI training." or "Complete hardware, patch links, main cable and cooling."
    local modelQuality = attributeNumber("ModelQuality", 0)
    local datasetSize = attributeNumber("DatasetSize", 100)
    local datasetQuality = attributeNumber("DatasetQuality", 50)
    local serverHealth = attributeNumber("ServerHealth", 100)
    local hardwarePerformance = attributeNumber("HardwarePerformance", 0)
    local researcherEfficiency = attributeNumber("ResearcherEfficiency", 0)
    dcTraining.Text = modelName .. " • Q" .. tostring(modelQuality) .. " • " .. (training and ("TRAINING " .. tostring(trainingProgress) .. "%") or "STANDBY")
    dcStorage.Text = tostring(datasetSize) .. " DATA • QUALITY " .. tostring(datasetQuality)
    dcLoad.Text = "HW " .. tostring(hardwarePerformance) .. "% • WORKERS +" .. tostring(researcherEfficiency)
    dcThroughput.Text = "SERVER HEALTH " .. tostring(serverHealth) .. "%"
    dcStatus.Text = serverHealth < 30 and "FAULT • REPAIR REQUIRED" or (dcUnlocked and "ONLINE" or "LOCKED • STAGE 5")
    dcStatus.Text = dcUnlocked and "ONLINE" or "LOCKED • STAGE 5"
    dcRacks.Text = tostring(serverRacks) .. " / " .. tostring(Config.DataCenterServerRacks)
    dcGpu.Text = tostring(gpuClusters) .. " / " .. tostring(Config.DataCenterGPUClusters)
    dcStorage.Text = tostring(storageUsed) .. " / " .. tostring(Config.DataCenterStorageCapacityTB) .. " TB"
    dcLoad.Text = tostring(computeLoad) .. "%"
    dcThroughput.Text = tostring(throughput) .. " TFLOPS"
    dcTraining.Text = training and ("TRAINING • " .. tostring(trainingProgress) .. "%") or "STANDBY • " .. tostring(trainingProgress) .. "%"
    dcHealth.Text = tostring(serverHealth) .. "%"
    dcHealth.TextColor3 = serverHealth < 30 and COLORS.Red or (serverHealth < 60 and COLORS.Gold or COLORS.Green)
    dcDataset.Text = tostring(datasetQuality) .. " / 100"
    local alertParts = {}
    if serverHealth < 30 then table.insert(alertParts, "CRITICAL: server health below 30%. Repair the server.") end
    if overheated then table.insert(alertParts, "Overheating detected. Restore cooling or reduce power demand.") end
    if tripped then table.insert(alertParts, "Main breaker tripped. Reset it at the breaker panel.") end
    if training and typeof(trainingPause) == "string" and trainingPause ~= "" then table.insert(alertParts, "Training paused: " .. trainingPause) end
    dcAlertsText.Text = #alertParts > 0 and table.concat(alertParts, "\n") or "No critical alerts detected. Keep monitoring heat and server health."
    dcAlertsText.TextColor3 = #alertParts > 0 and COLORS.Gold or COLORS.Green
    refreshShopFilters()
    for _, definition in ipairs(achievementDefinitions) do
        local status = achievementCards[definition.Id]
        local unlocked = definition.Check()
        local previous = achievementStates[definition.Id]
        if previous == false and unlocked then
            notify("Achievement unlocked: " .. definition.Title, true)
        end
        achievementStates[definition.Id] = unlocked
        status.Text = unlocked and "UNLOCKED" or "LOCKED"
        status.TextColor3 = unlocked and COLORS.Green or COLORS.Red
    end
end

local attributeKeys = {
    "Production", "PowerEfficiency", "AIGeneration", "WorkerCount", "ComputeModules",
    "CableSpools", "CoolingUnits", "NetworkStage", "RouterCount", "TotalRouterPorts",
    "PowerCapacity", "PowerDemand", "Heat", "CablesConnected", "CoolingOnline",
    "AITraining", "TrainingPausedReason", "Overheated", "PowerTripped", "DataCenterUnlocked", "PowerLevel", "UpgradeLevel",
    "HardwareParts", "PatchCables", "Hardware_CPU", "Hardware_RAM", "Hardware_GPU", "Hardware_PSU",
    "Cable_CPU_POWER", "Cable_GPU_POWER", "Cable_DATA_LINK", "Cable_COOLING_LINK", "CableLinks",
    "DataCenterUnlocked", "DataCenterServerRacksOnline", "DataCenterGPUClustersOnline",
    "DataCenterStorageUsedTB", "DataCenterComputeLoad", "DataCenterThroughputTFLOPS", "AITrainingProgress",
    "ModelName", "ModelQuality", "DatasetSize", "DatasetQuality", "ServerHealth", "HardwarePerformance", "ActiveContract", "ContractProgress", "AITrainingProgress",
}
for _, key in ipairs(attributeKeys) do
    player:GetAttributeChangedSignal(key):Connect(updateStats)
end

task.spawn(function()
    local stats = player:WaitForChild("leaderstats", 20)
    if not stats then return end
    local cash = stats:WaitForChild("Cash", 20)
    if cash and cash:IsA("IntValue") then
        updateCash()
        cash:GetPropertyChangedSignal("Value"):Connect(updateCash)
    end
end)

updateStats()
updateCash()
applyScale()
-- First-session setup: BestAI is prefilled and can be changed once.
local setupOverlay = Instance.new("Frame")
setupOverlay.Name = "AIModelSetup"
setupOverlay.Size = UDim2.fromScale(1, 1)
setupOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
setupOverlay.BackgroundTransparency = 0.22
setupOverlay.Visible = false
setupOverlay.ZIndex = 50
setupOverlay.Parent = gui
local setupCard = Instance.new("Frame")
setupCard.AnchorPoint = Vector2.new(0.5, 0.5)
setupCard.Position = UDim2.fromScale(0.5, 0.5)
setupCard.Size = UDim2.new(1, -36, 0, 205)
setupCard.BackgroundColor3 = COLORS.Surface
setupCard.BorderSizePixel = 0
setupCard.ZIndex = 51
setupCard.Parent = setupOverlay
round(setupCard, 16)
outline(setupCard, COLORS.Cyan, 0.2)
local setupTitle = text(setupCard, "NAME YOUR AI MODEL", 16, COLORS.Cyan, true)
setupTitle.Position = UDim2.fromOffset(16, 15)
setupTitle.Size = UDim2.new(1, -32, 0, 25)
setupTitle.ZIndex = 52
local setupInfo = text(setupCard, "Your one AI model evolves through all 10 generations.", 11, COLORS.Muted, false)
setupInfo.Position = UDim2.fromOffset(16, 45)
setupInfo.Size = UDim2.new(1, -32, 0, 35)
setupInfo.ZIndex = 52
local setupInput = Instance.new("TextBox")
setupInput.Name = "ModelNameInput"
setupInput.Position = UDim2.fromOffset(16, 87)
setupInput.Size = UDim2.new(1, -32, 0, 38)
setupInput.BackgroundColor3 = COLORS.Surface3
setupInput.BorderSizePixel = 0
setupInput.Text = "BestAI"
setupInput.PlaceholderText = "BestAI"
setupInput.TextColor3 = COLORS.White
setupInput.TextSize = 14
setupInput.Font = Enum.Font.GothamBold
setupInput.ClearTextOnFocus = false
setupInput.MaxLength = 20
setupInput.ZIndex = 52
setupInput.Parent = setupCard
round(setupInput, 9)
local setupButton = button(setupCard, "CREATE MY AI", COLORS.Blue, 40)
setupButton.Position = UDim2.fromOffset(16, 140)
setupButton.Size = UDim2.new(1, -32, 0, 40)
setupButton.ZIndex = 52
local setupSent = false
local function submitModelName()
    if setupSent then return end
    local name = string.gsub(setupInput.Text, "^%s*(.-)%s*$", "%1")
    if #name < 3 then setupInfo.Text = "Use at least 3 characters."; return end
    setupSent = true
    setupButton.Text = "SAVING..."
    modelSetupRemote:FireServer(name)
end
setupButton.Activated:Connect(submitModelName)
modelSetupRemote.OnClientEvent:Connect(function(kind, value)
    if kind == "SetupRequired" then
        setupOverlay.Visible = true
        setupInput.Text = "BestAI"
    elseif kind == "Saved" then
        setupOverlay.Visible = false
        notify("Your AI model is now named " .. tostring(value) .. ".", true)
    elseif kind == "Error" then
        setupSent = false
        setupButton.Text = "CREATE MY AI"
        setupInfo.Text = tostring(value)
    end
end)
if not player:GetAttribute("ModelNameConfirmed") then
    task.delay(1, function()
        if not player:GetAttribute("ModelNameConfirmed") then setupOverlay.Visible = true end
    end)
end
-- First-time guided tour: client-side guidance only; it does not grant items or alter progression.
local tutorialOverlay = Instance.new("Frame")
tutorialOverlay.Name = "FacilityTutorial"
tutorialOverlay.Size = UDim2.fromScale(1, 1)
tutorialOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
tutorialOverlay.BackgroundTransparency = 0.25
tutorialOverlay.Visible = false
tutorialOverlay.ZIndex = 60
tutorialOverlay.Parent = gui
local tutorialCard = Instance.new("Frame")
tutorialCard.AnchorPoint = Vector2.new(0.5, 0.5)
tutorialCard.Position = UDim2.fromScale(0.5, 0.5)
tutorialCard.Size = UDim2.new(1, -38, 0, 220)
tutorialCard.BackgroundColor3 = COLORS.Surface
tutorialCard.BorderSizePixel = 0
tutorialCard.ZIndex = 61
tutorialCard.Parent = tutorialOverlay
round(tutorialCard, 16)
outline(tutorialCard, COLORS.Cyan, 0.2)
local tutorialTitle = text(tutorialCard, "WELCOME TO YOUR AI FACILITY", 15, COLORS.Cyan, true)
tutorialTitle.Position = UDim2.fromOffset(15, 14)
tutorialTitle.Size = UDim2.new(1, -30, 0, 24)
tutorialTitle.ZIndex = 62
local tutorialBody = text(tutorialCard, "1. Build your computer hardware.\n2. Connect power, data and cooling.\n3. Gather compute modules and datasets.\n4. Train your one AI model through 10 generations.\n5. Expand into the ultimate data center.", 11, COLORS.White, false)
tutorialBody.Position = UDim2.fromOffset(15, 48)
tutorialBody.Size = UDim2.new(1, -30, 0, 112)
tutorialBody.ZIndex = 62
local tutorialClose = button(tutorialCard, "LET'S BUILD", COLORS.Blue, 38)
tutorialClose.Position = UDim2.new(0, 15, 1, -52)
tutorialClose.Size = UDim2.new(1, -30, 0, 38)
tutorialClose.ZIndex = 62
tutorialClose.Activated:Connect(function() tutorialOverlay.Visible = false end)

local tutorialShown = false
local function showTutorial()
    if tutorialShown then return end
    tutorialShown = true
    tutorialOverlay.Visible = true
end
modelSetupRemote.OnClientEvent:Connect(function(kind)
    if kind == "Saved" then
        task.delay(0.6, showTutorial)
    end
end)
-- UX Version 7.0: contextual guidance, quick actions and navigation usability.
local nextStepCard = makeCard(homePage, 112)
nextStepCard.Name = "ContextualNextStep"
nextStepCard.LayoutOrder = 0
local nextStepTitle = text(nextStepCard, "RECOMMENDED NEXT STEP", 10, COLORS.Cyan, true)
nextStepTitle.Position = UDim2.fromOffset(11, 8)
nextStepTitle.Size = UDim2.new(1, -22, 0, 16)
local nextStepBody = text(nextStepCard, "Checking your facility...", 11, COLORS.White, false)
nextStepBody.Position = UDim2.fromOffset(11, 29)
nextStepBody.Size = UDim2.new(1, -22, 0, 42)
local nextStepAction = button(nextStepCard, "OPEN RECOMMENDED PAGE", COLORS.Blue, 30)
nextStepAction.Position = UDim2.new(0, 11, 1, -38)
nextStepAction.Size = UDim2.new(1, -22, 0, 30)

local quickActions = makeCard(homePage, 82)
quickActions.Name = "QuickActions"
quickActions.LayoutOrder = 1
local quickActionsTitle = text(quickActions, "QUICK ACTIONS", 10, COLORS.Cyan, true)
quickActionsTitle.Position = UDim2.fromOffset(11, 7)
quickActionsTitle.Size = UDim2.new(1, -22, 0, 16)
local quickBuild = button(quickActions, "BUILD", COLORS.Surface3, 34)
quickBuild.Position = UDim2.new(0, 11, 0, 35)
quickBuild.Size = UDim2.new(0.31, -5, 0, 34)
local quickResearch = button(quickActions, "RESEARCH", COLORS.Blue, 34)
quickResearch.Position = UDim2.new(0.345, 0, 0, 35)
quickResearch.Size = UDim2.new(0.31, -5, 0, 34)
local quickShop = button(quickActions, "SHOP", COLORS.Surface3, 34)
quickShop.Position = UDim2.new(0.69, 0, 0, 35)
quickShop.Size = UDim2.new(0.31, -11, 0, 34)
local assistantCard = makeCard(homePage, 88)
assistantCard.Name = "FacilityAssistant"
assistantCard.LayoutOrder = 2
local assistantTitle = text(assistantCard, "FACILITY ASSISTANT", 10, COLORS.Purple, true)
assistantTitle.Position = UDim2.fromOffset(11, 8)
assistantTitle.Size = UDim2.new(1, -22, 0, 16)
local assistantMessage = text(assistantCard, "Analyzing facility status...", 11, COLORS.White, false)
assistantMessage.Position = UDim2.fromOffset(11, 29)
assistantMessage.Size = UDim2.new(1, -22, 0, 48)
quickBuild.Activated:Connect(function()
    selectPage(navItems[2])
end)
quickResearch.Activated:Connect(function()
    selectPage(navItems[3])
end)
quickShop.Activated:Connect(function()
    selectPage(navItems[9])
end)

local recommendedPage = buildPage
local function refreshNextStep()
    local generation = attributeNumber("AIGeneration", 1)
    local workers = attributeNumber("WorkerCount", 0)
    local installed = 0
    for _, key in ipairs({"Hardware_CPU", "Hardware_RAM", "Hardware_GPU", "Hardware_PSU", "Hardware_FAN"}) do
        if player:GetAttribute(key) == true then installed += 1 end
    end
    local links = attributeNumber("CableLinks", 0)
    local training = player:GetAttribute("AITraining") == true
    local pausedReason = player:GetAttribute("TrainingPausedReason")
    local unlocked = player:GetAttribute("DataCenterUnlocked") == true
    local cash = 0
    local stats = player:FindFirstChild("leaderstats")
    local cashValue = stats and stats:FindFirstChild("Cash")
    if cashValue and cashValue:IsA("IntValue") then cash = cashValue.Value end

    if unlocked then
        nextStepBody.Text = "Your Ultimate Data Center is unlocked. Monitor server health, rack capacity and model training."
        recommendedPage = dataCenterPage
        nextStepAction.Text = "OPEN DATA CENTER"
    elseif training and typeof(pausedReason) == "string" and pausedReason ~= "" then
        nextStepBody.Text = "Training is paused: " .. pausedReason .. ". Check power, cooling, dataset and server health."
        recommendedPage = buildPage
        nextStepAction.Text = "CHECK INFRASTRUCTURE"
    elseif training then
        nextStepBody.Text = "Your AI is training. Monitor progress in Research and keep your facility stable."
        recommendedPage = researchPage
        nextStepAction.Text = "VIEW TRAINING"
    elseif installed < 5 then
        nextStepBody.Text = "Install all five computer components before attempting advanced AI training. Installed: " .. tostring(installed) .. "/5."
        recommendedPage = buildPage
        nextStepAction.Text = "OPEN BUILD"
    elseif links < 4 or player:GetAttribute("CablesConnected") ~= true or player:GetAttribute("CoolingOnline") ~= true then
        nextStepBody.Text = "Finish your four patch links, main cable connection and cooling setup before training."
        recommendedPage = buildPage
        nextStepAction.Text = "FIX CONNECTIONS"
    elseif attributeNumber("ComputeModules", 0) <= 0 then
        nextStepBody.Text = "You need compute modules to train your AI. Check your supplies and facility shop."
        recommendedPage = shopPage
        nextStepAction.Text = "OPEN SHOP"
    elseif workers == 0 and generation >= 2 then
        nextStepBody.Text = "Hire workers to improve research, engineering and facility maintenance."
        recommendedPage = workersPage
        nextStepAction.Text = "OPEN WORKERS"
    elseif generation < 10 then
        nextStepBody.Text = "Your infrastructure is ready for the next step. Visit the physical AI Training console to advance your model."
        recommendedPage = researchPage
        nextStepAction.Text = "OPEN RESEARCH"
    else
        nextStepBody.Text = "Review your research level and facility requirements to complete the Ultimate AI Data Center unlock."
        recommendedPage = dataCenterPage
        nextStepAction.Text = "VIEW DATA CENTER"
    end
end
nextStepAction.Activated:Connect(function()
    if recommendedPage == dataCenterPage then
        selectPage(navItems[10])
    elseif recommendedPage == researchPage then
        selectPage(navItems[3])
    elseif recommendedPage == workersPage then
        selectPage(navItems[4])
    elseif recommendedPage == shopPage then
        selectPage(navItems[9])
    else
        selectPage(navItems[2])
    end
end)

-- Keep the active tab visible in the horizontally scrolling mobile navigation.
local function revealActiveNavigation(itemIndex: number)
    local target = navButtons[itemIndex]
    if not target then return end
    local left = target.AbsolutePosition.X - nav.AbsolutePosition.X
    local right = left + target.AbsoluteSize.X
    local visibleWidth = nav.AbsoluteSize.X
    local current = nav.CanvasPosition.X
    if left < 0 then
        nav.CanvasPosition = Vector2.new(math.max(0, current + left - 8), 0)
    elseif right > visibleWidth then
        nav.CanvasPosition = Vector2.new(current + (right - visibleWidth) + 8, 0)
    end
end

-- Re-evaluate guidance when server-owned state changes; no client-side progression is granted.
for _, key in ipairs({
    "AIGeneration", "WorkerCount", "Hardware_CPU", "Hardware_RAM", "Hardware_GPU",
    "Hardware_PSU", "Hardware_FAN", "CableLinks", "CablesConnected", "CoolingOnline",
    "AITraining", "TrainingPausedReason", "DataCenterUnlocked", "ComputeModules",
}) do
    player:GetAttributeChangedSignal(key):Connect(refreshNextStep)
end
local leaderstatsForGuidance = player:FindFirstChild("leaderstats")
local cashForGuidance = leaderstatsForGuidance and leaderstatsForGuidance:FindFirstChild("Cash")
if cashForGuidance and cashForGuidance:IsA("IntValue") then
    cashForGuidance:GetPropertyChangedSignal("Value"):Connect(refreshNextStep)
end
task.defer(refreshNextStep)

-- UX Version 7.0 also resets a page to its top when the player reopens it.
local originalSelectPage = selectPage
selectPage = function(item: any)
    originalSelectPage(item)
    item.Page.CanvasPosition = Vector2.new(0, 0)
    for index, navItem in ipairs(navItems) do
        if navItem == item then
            revealActiveNavigation(index)
            break
        end
    end
end

-- Facility Assistant: prioritize actionable blockers and explain their cause.
local function refreshFacilityAssistant()
    local health = attributeNumber("ServerHealth", 100)
    local heat = attributeNumber("Heat", 0)
    local generation = attributeNumber("AIGeneration", 1)
    local researchLevel = attributeNumber("UpgradeLevel", 0)
    local paused = player:GetAttribute("TrainingPausedReason")
    if player:GetAttribute("PowerTripped") == true then
        assistantMessage.Text = "Power breaker is tripped. Reset the main breaker before relying on normal production."
    elseif health < 30 then
        assistantMessage.Text = "Server health is critical (" .. tostring(health) .. "%). Repair the server before starting more training."
    elseif player:GetAttribute("Overheated") == true or heat >= 85 then
        assistantMessage.Text = "Thermal risk detected (" .. tostring(heat) .. "% heat). Improve cooling or reduce power demand."
    elseif player:GetAttribute("AITraining") == true and typeof(paused) == "string" and paused ~= "" then
        assistantMessage.Text = "Training is paused: " .. paused .. ". Resolve the requirement, then check Research."
    elseif player:GetAttribute("AITraining") == true then
        assistantMessage.Text = "Your model is training. Keep server health and cooling stable until completion."
    elseif generation < 10 and attributeNumber("ComputeModules", 0) <= 0 then
        assistantMessage.Text = "You need a Compute Module for the next training session. Check supply ordering and the Shop."
    elseif generation >= 10 and researchLevel < Config.MaxUpgradeLevel then
        assistantMessage.Text = "Generation 10 reached. Continue research to level " .. tostring(Config.MaxUpgradeLevel) .. " for the Ultimate AI Core requirements."
    elseif player:GetAttribute("DataCenterUnlocked") == true then
        assistantMessage.Text = "Your Data Center is online. Monitor server health, cooling, compute load and dataset quality."
    else
        assistantMessage.Text = "No critical blocker detected. Review your next step and choose upgrades based on their cost and production gain."
    end
end

-- Session-local history only; no historical records are fabricated or persisted.
local trainingHistory: {string} = {}
local lastHistoryGeneration = attributeNumber("AIGeneration", 1)
local lastHistoryScore = attributeNumber("LastModelScore", 0)
local function addTrainingHistory(message: string)
    table.insert(trainingHistory, 1, os.date("%H:%M") .. " • " .. message)
    while #trainingHistory > 4 do table.remove(trainingHistory) end
    trainingHistoryText.Text = table.concat(trainingHistory, "\n")
    trainingHistoryText.TextColor3 = COLORS.White
end
player:GetAttributeChangedSignal("AIGeneration"):Connect(function()
    local current = attributeNumber("AIGeneration", 1)
    if current > lastHistoryGeneration then
        addTrainingHistory("Advanced to Generation " .. tostring(current))
        notify("Generation " .. tostring(current) .. " unlocked! Your AI has evolved.", true)
    end
    lastHistoryGeneration = current
    refreshFacilityAssistant()
end)
player:GetAttributeChangedSignal("LastModelScore"):Connect(function()
    local score = attributeNumber("LastModelScore", 0)
    if score > 0 and score ~= lastHistoryScore then
        addTrainingHistory("Benchmark: " .. tostring(score) .. " pts • " .. tostring(player:GetAttribute("LastModelGrade") or "UNRANKED"))
    end
    lastHistoryScore = score
end)
for _, key in ipairs({"ServerHealth", "Heat", "Overheated", "PowerTripped", "TrainingPausedReason", "AITraining", "ComputeModules", "UpgradeLevel", "DataCenterUnlocked"}) do
    player:GetAttributeChangedSignal(key):Connect(refreshFacilityAssistant)
end
local cashStats = player:FindFirstChild("leaderstats")
local cashObject = cashStats and cashStats:FindFirstChild("Cash")
if cashObject and cashObject:IsA("IntValue") then
    cashObject:GetPropertyChangedSignal("Value"):Connect(refreshFacilityAssistant)
    cashObject:GetPropertyChangedSignal("Value"):Connect(refreshShopFilters)
end
task.defer(refreshFacilityAssistant)
task.defer(refreshShopFilters)
task.defer(updateShopComparison)

print("Train Your Own AI UX Version 8.0 loaded.")
