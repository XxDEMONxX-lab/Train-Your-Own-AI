--!strict
-- Version 2.0 server-authoritative facility shop with one remote listener.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))
local ShopService = {}

local remote: RemoteEvent
local playerPlots: {[Player]: any} = {}
local purchased: {[Player]: {[string]: boolean}} = {}
local initialized = false

local function getItem(itemId: string)
    for _, item in ipairs(Config.ShopItems) do
        if item.Id == itemId then return item end
    end
    return nil
end

local function buildStructure(plot, item, itemIndex: number)
    if plot.Model:FindFirstChild("Purchased_" .. item.Id) then return end
    local model = Instance.new("Model")
    model.Name = "Purchased_" .. item.Id
    model.Parent = plot.Model
    local basePosition = plot.Origin + Vector3.new(-20 + ((itemIndex - 1) % 2) * 37, item.Size.Y / 2 + 1, 24 - math.floor((itemIndex - 1) / 2) * 26)
    local body = Instance.new("Part")
    body.Name = item.Name:gsub(" ", "") .. "Structure"
    body.Size = item.Size
    body.Position = basePosition
    body.Anchored = true
    body.Material = Enum.Material.Metal
    body.Color = item.Color
    body.Parent = model
    local trim = Instance.new("Part")
    trim.Name = "NeonTrim"
    trim.Size = Vector3.new(item.Size.X + 0.6, 0.35, item.Size.Z + 0.6)
    trim.Position = basePosition - Vector3.new(0, item.Size.Y / 2 - 0.2, 0)
    trim.Anchored = true
    trim.Material = Enum.Material.Neon
    trim.Color = Config.Colors.Cyan
    trim.Parent = model
    local sign = Instance.new("BillboardGui")
    sign.Name = "StructureLabel"
    sign.Size = UDim2.fromOffset(230, 48)
    sign.StudsOffset = Vector3.new(0, item.Size.Y / 2 + 2, 0)
    sign.AlwaysOnTop = false
    sign.Parent = body
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.fromScale(1, 1)
    textLabel.BackgroundColor3 = Config.Colors.Background
    textLabel.BackgroundTransparency = 0.1
    textLabel.Text = item.Name
    textLabel.TextColor3 = Config.Colors.Cyan
    textLabel.TextScaled = true
    textLabel.Font = Enum.Font.GothamBold
    textLabel.Parent = sign
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = textLabel
end

local function handlePurchase(player: Player, itemId: any)
    local plot = playerPlots[player]
    if not plot or not purchased[player] then return end
    if not AntiCheatService.AllowRemote(player, "ShopPurchase", 4, 5) then return end
    if typeof(itemId) ~= "string" or #itemId > 40 then
        AntiCheatService.Flag(player, "Malformed shop purchase payload", 2)
        return
    end
    local item = getItem(itemId)
    if not item then
        remote:FireClient(player, "Result", "Unknown shop item.")
        return
    end
    if purchased[player][itemId] then
        remote:FireClient(player, "Result", "You already own this structure.")
        return
    end
    local generation = player:GetAttribute("AIGeneration") or 1
    local stage = player:GetAttribute("NetworkStage") or 1
    if generation < item.MinGeneration or stage < item.MinStage then
        remote:FireClient(player, "Result", "Locked: requires Gen " .. item.MinGeneration .. " and Network Stage " .. item.MinStage .. ".")
        return
    end
    local cash = EconomyService.GetCash(player)
    if not cash or cash.Value < item.Price then
        remote:FireClient(player, "Result", "Not enough cash. Need $" .. item.Price .. ".")
        return
    end
    cash.Value -= item.Price
    purchased[player][itemId] = true
    local ownedIds = PlayerDataService.GetOwnedShopItems(player)
    table.insert(ownedIds, itemId)
    PlayerDataService.SetOwnedShopItems(player, ownedIds)
    local itemIndex = table.find(Config.ShopItems, item) or 1
    buildStructure(plot, item, itemIndex)
    player:SetAttribute("ShopPurchasedCount", (player:GetAttribute("ShopPurchasedCount") or 0) + 1)
    player:SetAttribute("ShopProductionBonus", (player:GetAttribute("ShopProductionBonus") or 0) + item.ProductionBonus)
    remote:FireClient(player, "Result", item.Name .. " purchased and constructed! Production +" .. item.ProductionBonus .. "/sec.")
end

function ShopService.Init()
    if initialized then return end
    initialized = true
    local folder = ReplicatedStorage:FindFirstChild("AIUltimateRemotes")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "AIUltimateRemotes"
        folder.Parent = ReplicatedStorage
    end
    local existing = folder:FindFirstChild("ShopPurchase")
    if existing and existing:IsA("RemoteEvent") then
        remote = existing
    else
        remote = Instance.new("RemoteEvent")
        remote.Name = "ShopPurchase"
        remote.Parent = folder
    end
    remote.OnServerEvent:Connect(handlePurchase)
end

function ShopService.BindPlayer(player: Player, plot)
    playerPlots[player] = plot
    purchased[player] = {}
    local ownedCount = 0
    local restoredBonus = 0
    local ownedIds = PlayerDataService.GetOwnedShopItems(player)
    for _, itemId in ipairs(ownedIds) do
        local item = getItem(itemId)
        if item and not purchased[player][itemId] then
            purchased[player][itemId] = true
            ownedCount += 1
            restoredBonus += item.ProductionBonus
            buildStructure(plot, item, table.find(Config.ShopItems, item) or 1)
        end
    end
    PlayerDataService.SetOwnedShopItems(player, ownedIds)
    player:SetAttribute("ShopPurchasedCount", ownedCount)
    player:SetAttribute("ShopProductionBonus", restoredBonus)
end

function ShopService.Release(player: Player)
    playerPlots[player] = nil
    purchased[player] = nil
end

return ShopService
