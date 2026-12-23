--!strict
-- Version 2.0 player persistence. All values are loaded/saved by the server.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local DataStore = DataStoreService:GetDataStore("BuildAnAIUltimate_PlayerData_v2")
local DataService = {}
local cache: {[Player]: any} = {}
local loadSucceeded: {[Player]: boolean} = {}
local saving: {[Player]: boolean} = {}
local started = false

local DEFAULT = {
    Cash = 500, UpgradeLevel = 0, WorkerCount = 0, AIGeneration = 1, PowerLevel = 0,
    ComputeModules = 0, CableSpools = 0, CoolingUnits = 0,
    CablesConnected = false, CoolingOnline = false, DataCenterUnlocked = false,
    ShopPurchased = {}, RedeemedCodes = {},
    HardwareParts = 0, PatchCables = 0,
    Hardware_CPU = false, Hardware_RAM = false, Hardware_GPU = false, Hardware_PSU = false,
    Cable_CPU_POWER = false, Cable_GPU_POWER = false, Cable_DATA_LINK = false, Cable_COOLING_LINK = false,
    BestModelScore = 0, DesertLandOwned = false, ArchitectHired = false,
    ConstructionCrewHired = false, DesertDataCenterBuilt = false,
}
local function boundedInteger(value: any, fallback: number, minimum: number, maximum: number): number
    if typeof(value) ~= "number" or value ~= value or value % 1 ~= 0 then return fallback end
    return math.clamp(value, minimum, maximum)
end
local function normalize(raw: any)
    local result = table.clone(DEFAULT)
    result.ShopPurchased = {}
    result.RedeemedCodes = {}
    if typeof(raw) ~= "table" then return result end
    result.Cash = boundedInteger(raw.Cash, DEFAULT.Cash, 0, 2000000000)
    result.UpgradeLevel = boundedInteger(raw.UpgradeLevel, 0, 0, 10)
    result.WorkerCount = boundedInteger(raw.WorkerCount, 0, 0, 12)
    result.AIGeneration = boundedInteger(raw.AIGeneration, 1, 1, 10)
    result.PowerLevel = boundedInteger(raw.PowerLevel, 0, 0, 5)
    result.HardwareParts = boundedInteger(raw.HardwareParts, 0, 0, 100000)
    result.PatchCables = boundedInteger(raw.PatchCables, 0, 0, 100000)
    result.BestModelScore = boundedInteger(raw.BestModelScore, 0, 0, 1000)
    for _, key in ipairs({"Hardware_CPU","Hardware_RAM","Hardware_GPU","Hardware_PSU","Cable_CPU_POWER","Cable_GPU_POWER","Cable_DATA_LINK","Cable_COOLING_LINK","DesertLandOwned","ArchitectHired","ConstructionCrewHired","DesertDataCenterBuilt"}) do result[key] = raw[key] == true end
    result.HardwareParts = boundedInteger(raw.HardwareParts, 0, 0, 100000)
    result.PatchCables = boundedInteger(raw.PatchCables, 0, 0, 100000)
    result.BestModelScore = boundedInteger(raw.BestModelScore, 0, 0, 1000)
    for _, key in ipairs({"Hardware_CPU","Hardware_RAM","Hardware_GPU","Hardware_PSU","Cable_CPU_POWER","Cable_GPU_POWER","Cable_DATA_LINK","Cable_COOLING_LINK","DesertLandOwned","ArchitectHired","ConstructionCrewHired","DesertDataCenterBuilt"}) do
        result[key] = raw[key] == true
    end
    result.ComputeModules = boundedInteger(raw.ComputeModules, 0, 0, 100000)
    result.CableSpools = boundedInteger(raw.CableSpools, 0, 0, 100000)
    result.CoolingUnits = boundedInteger(raw.CoolingUnits, 0, 0, 100000)
    result.CablesConnected = raw.CablesConnected == true
    result.CoolingOnline = raw.CoolingOnline == true
    -- The final facility is valid only when both progression gates are complete.
    result.DataCenterUnlocked = raw.DataCenterUnlocked == true
        and result.AIGeneration == 10 and result.UpgradeLevel >= 10
    if typeof(raw.ShopPurchased) == "table" then
        local seen = {}
        for _, id in ipairs(raw.ShopPurchased) do
            if typeof(id) == "string" and #id <= 40 and not seen[id] then
                table.insert(result.ShopPurchased, id)
                seen[id] = true
            end
        end
    end
    if typeof(raw.RedeemedCodes) == "table" then
        local seenCodes = {}
        for _, code in ipairs(raw.RedeemedCodes) do
            if typeof(code) == "string" and #code <= 32 and not seenCodes[code] then
                table.insert(result.RedeemedCodes, code)
                seenCodes[code] = true
            end
        end
    end
    return result
end
function DataService.LoadPlayer(player: Player)
    local ok, raw = pcall(function()
        return DataStore:GetAsync("player_" .. player.UserId)
    end)
    if not ok then
        warn("[PlayerData] Load failed for " .. player.Name .. ": " .. tostring(raw))
        cache[player] = table.clone(DEFAULT)
        cache[player].ShopPurchased = {}
        cache[player].RedeemedCodes = {}
        loadSucceeded[player] = false
    else
        cache[player] = normalize(raw)
        loadSucceeded[player] = true
    end
    return table.clone(cache[player])
end
function DataService.GetOwnedShopItems(player: Player): {string}
    local data = cache[player]
    return data and table.clone(data.ShopPurchased) or {}
end
function DataService.SetOwnedShopItems(player: Player, ids: {string})
    local data = cache[player]
    if data then data.ShopPurchased = table.clone(ids) end
end
function DataService.IsPersistenceAvailable(player: Player): boolean
    return loadSucceeded[player] == true
end
function DataService.GetRedeemedCodes(player: Player): {string}
    local data = cache[player]
    return data and table.clone(data.RedeemedCodes) or {}
end
function DataService.SetRedeemedCodes(player: Player, codes: {string})
    local data = cache[player]
    if data then data.RedeemedCodes = table.clone(codes) end
end
function DataService.SavePlayer(player: Player): boolean
    if not player.Parent or loadSucceeded[player] ~= true then return false end
    while saving[player] do task.wait(0.05) end
    if not player.Parent then return false end
    local data = cache[player]
    if not data then return false end
    saving[player] = true
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    local snapshot = {
        SchemaVersion = 2,
        Cash = cash and cash:IsA("IntValue") and cash.Value or data.Cash,
        UpgradeLevel = player:GetAttribute("UpgradeLevel") or data.UpgradeLevel,
        WorkerCount = player:GetAttribute("WorkerCount") or data.WorkerCount,
        AIGeneration = player:GetAttribute("AIGeneration") or data.AIGeneration,
        PowerLevel = player:GetAttribute("PowerLevel") or data.PowerLevel,
        HardwareParts = player:GetAttribute("HardwareParts") or data.HardwareParts,
        PatchCables = player:GetAttribute("PatchCables") or data.PatchCables,
        BestModelScore = player:GetAttribute("BestModelScore") or data.BestModelScore,
        Hardware_CPU = player:GetAttribute("Hardware_CPU") == true,
        Hardware_RAM = player:GetAttribute("Hardware_RAM") == true,
        Hardware_GPU = player:GetAttribute("Hardware_GPU") == true,
        Hardware_PSU = player:GetAttribute("Hardware_PSU") == true,
        Cable_CPU_POWER = player:GetAttribute("Cable_CPU_POWER") == true,
        Cable_GPU_POWER = player:GetAttribute("Cable_GPU_POWER") == true,
        Cable_DATA_LINK = player:GetAttribute("Cable_DATA_LINK") == true,
        Cable_COOLING_LINK = player:GetAttribute("Cable_COOLING_LINK") == true,
        DesertLandOwned = player:GetAttribute("DesertLandOwned") == true,
        ArchitectHired = player:GetAttribute("ArchitectHired") == true,
        ConstructionCrewHired = player:GetAttribute("ConstructionCrewHired") == true,
        DesertDataCenterBuilt = player:GetAttribute("DesertDataCenterBuilt") == true,
        HardwareParts = player:GetAttribute("HardwareParts") or data.HardwareParts,
        PatchCables = player:GetAttribute("PatchCables") or data.PatchCables,
        BestModelScore = player:GetAttribute("BestModelScore") or data.BestModelScore,
        Hardware_CPU = player:GetAttribute("Hardware_CPU") == true,
        Hardware_RAM = player:GetAttribute("Hardware_RAM") == true,
        Hardware_GPU = player:GetAttribute("Hardware_GPU") == true,
        Hardware_PSU = player:GetAttribute("Hardware_PSU") == true,
        Cable_CPU_POWER = player:GetAttribute("Cable_CPU_POWER") == true,
        Cable_GPU_POWER = player:GetAttribute("Cable_GPU_POWER") == true,
        Cable_DATA_LINK = player:GetAttribute("Cable_DATA_LINK") == true,
        Cable_COOLING_LINK = player:GetAttribute("Cable_COOLING_LINK") == true,
        DesertLandOwned = player:GetAttribute("DesertLandOwned") == true,
        ArchitectHired = player:GetAttribute("ArchitectHired") == true,
        ConstructionCrewHired = player:GetAttribute("ConstructionCrewHired") == true,
        DesertDataCenterBuilt = player:GetAttribute("DesertDataCenterBuilt") == true,
        ComputeModules = player:GetAttribute("ComputeModules") or data.ComputeModules,
        CableSpools = player:GetAttribute("CableSpools") or data.CableSpools,
        CoolingUnits = player:GetAttribute("CoolingUnits") or data.CoolingUnits,
        CablesConnected = player:GetAttribute("CablesConnected") == true,
        CoolingOnline = player:GetAttribute("CoolingOnline") == true,
        DataCenterUnlocked = player:GetAttribute("DataCenterUnlocked") == true,
        ShopPurchased = table.clone(data.ShopPurchased),
        RedeemedCodes = table.clone(data.RedeemedCodes),
    }
    local ok, err = pcall(function()
        DataStore:UpdateAsync("player_" .. player.UserId, function()
            return snapshot
        end)
    end)
    saving[player] = nil
    if not ok then
        warn("[PlayerData] Save failed for " .. player.Name .. ": " .. tostring(err))
        return false
    end
    cache[player] = normalize(snapshot)
    return true
end
function DataService.ReleasePlayer(player: Player)
    while saving[player] do task.wait(0.05) end
    DataService.SavePlayer(player)
    cache[player] = nil
    loadSucceeded[player] = nil
    saving[player] = nil
end
function DataService.Start()
    if started then return end
    started = true
    Players.PlayerRemoving:Connect(function(player) DataService.ReleasePlayer(player) end)
    task.spawn(function()
        while true do
            task.wait(60)
            for _, player in ipairs(Players:GetPlayers()) do
                task.spawn(DataService.SavePlayer, player)
            end
        end
    end)
    game:BindToClose(function()
        local pending = 0
        for _, player in ipairs(Players:GetPlayers()) do
            pending += 1
            task.spawn(function()
                DataService.SavePlayer(player)
                pending -= 1
            end)
        end
        local deadline = os.clock() + 25
        while pending > 0 and os.clock() < deadline do task.wait(0.1) end
    end)
end
return DataService
