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

    DataCenterUnlockLevel = 10,
    DataCenterProductionMultiplier = 3,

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

    MaxAIGeneration = 10,
    GenerationProductionBonus = 0.25,
    SupplyCrateCost = 1200,
    CrateComputeModules = 3,
    CrateCableSpools = 2,
    CrateCoolingUnits = 2,
    TrainingBaseCost = 600,
    TrainingCostMultiplier = 1.7,
    TrainingDuration = 30,
    ProductionTickSeconds = 1,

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
