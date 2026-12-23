--!strict
-- Build an AI: Ultimate | Shared configuration

local Config = {
    GameName = "Build an AI: Ultimate",
    PlotCount = 4,
    PlotSpacing = 115,

    StartingCash = 500,
    StartingProduction = 5,
    UpgradeBonus = 5,
    FirstUpgradeCost = 250,
    UpgradeCostMultiplier = 1.6,
    MaxUpgradeLevel = 10,

    WorkerBaseCost = 500,
    WorkerCostMultiplier = 1.75,
    WorkerProductionBonus = 12,
    MaxWorkers = 12,
    WorkerRoles = {"Engineer", "Researcher", "Technician", "Security", "Manager"},
    PowerUpgradeBaseCost = 900,
    PowerUpgradeCostMultiplier = 1.85,
    MaxPowerLevel = 5,
    BasePowerCapacity = 55,
    PowerCapacityPerLevel = 45,
    BaseHeat = 8,
    HeatPerGeneration = 3.5,
    HeatPerWorker = 1.8,
    HeatPerPowerDeficit = 5,
    CoolingHeatReduction = 8,
    OverheatThreshold = 100,
    HeatTickSeconds = 2,

    DataCenterUnlockLevel = 10,
    DataCenterProductionMultiplier = 3,
    DataCenterServerRacks = 30,
    DataCenterGPUClusters = 8,
    DataCenterStorageCapacityTB = 5000,

    -- Network progression: one 10-port main router through Stage 3.
    -- Stages 4 and 5 expand into multi-router racks.
    NetworkPortsPerRouter = 10,
    NetworkStages = {
        { MinGeneration = 1, MaxGeneration = 2, RouterCount = 1 },
        { MinGeneration = 3, MaxGeneration = 4, RouterCount = 1 },
        { MinGeneration = 5, MaxGeneration = 6, RouterCount = 1 },
        { MinGeneration = 7, MaxGeneration = 8, RouterCount = 4 },
        { MinGeneration = 9, MaxGeneration = 10, RouterCount = 8 },
    },

    ShopItems = {
        { Id = "server_hall", Name = "Mega Server Hall", Description = "A large server building that boosts production.", Price = 12000, MinGeneration = 3, MinStage = 2, ProductionBonus = 35, Size = Vector3.new(22, 18, 18), Color = Color3.fromRGB(25, 70, 105) },
        { Id = "cooling_tower", Name = "Quantum Cooling Tower", Description = "Industrial cooling tower for advanced AI hardware.", Price = 35000, MinGeneration = 5, MinStage = 3, ProductionBonus = 90, Size = Vector3.new(16, 26, 16), Color = Color3.fromRGB(20, 120, 145) },
        { Id = "network_campus", Name = "Network Campus", Description = "A major facility for the multi-router network.", Price = 90000, MinGeneration = 7, MinStage = 4, ProductionBonus = 220, Size = Vector3.new(30, 22, 24), Color = Color3.fromRGB(45, 55, 125) },
        { Id = "mega_datacenter", Name = "Mega Data Center", Description = "A massive endgame computing complex.", Price = 250000, MinGeneration = 9, MinStage = 5, ProductionBonus = 600, Size = Vector3.new(38, 30, 30), Color = Color3.fromRGB(80, 45, 135) },
    },

    -- Add trusted developer Roblox UserIds here to exempt them from automatic enforcement.
    AntiCheatExemptUserIds = {},

    MaxAIGeneration = 10,
    GenerationProductionBonus = 0.25,
    SupplyCrateCost = 1200,
    CrateComputeModules = 3,
    CrateCableSpools = 2,
    CrateCoolingUnits = 2,
    -- Manual assembly supplies delivered by each industrial crate.
    CrateHardwareParts = 5,
    CratePatchCables = 4,
    TrainingBaseCost = 600,
    TrainingCostMultiplier = 1.7,
    TrainingDuration = 30,
    TrainingPowerDemand = 18,
    TrainingHeatPerTick = 1.5,
    MinimumTrainingPowerEfficiency = 0.5,
    ProductionTickSeconds = 1,
    DefaultAIModelName = "BestAI",
    ModelNameMinLength = 3,
    ModelNameMaxLength = 20,
    DatasetStartingSize = 100,
    DatasetGrowthPerMinute = 2,
    DatasetQualityBase = 50,
    ServerHealthMax = 100,
    ServerHealthTickSeconds = 30,
    ServerHealthDecay = 1,
    ServerRepairBaseCost = 750,
    ContractCooldownSeconds = 120,
    ContractDurationSeconds = 45,

    Colors = {
        Background = Color3.fromRGB(8, 15, 29),
        Panel = Color3.fromRGB(15, 29, 49),
        Cyan = Color3.fromRGB(0, 225, 255),
        Blue = Color3.fromRGB(0, 125, 255),
        Purple = Color3.fromRGB(155, 75, 255),
        White = Color3.fromRGB(235, 245, 255),
        Muted = Color3.fromRGB(135, 160, 185),
        Gold = Color3.fromRGB(255, 190, 65),
    },
}

return Config
