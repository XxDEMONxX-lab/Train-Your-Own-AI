--!strict
-- Build an AI: Ultimate | Initial AI catalog

local AIData = {
    Rarities = {
        Common = {Color = Color3.fromRGB(190, 200, 210), Weight = 60},
        Rare = {Color = Color3.fromRGB(65, 155, 255), Weight = 25},
        Epic = {Color = Color3.fromRGB(175, 85, 255), Weight = 10},
        Legendary = {Color = Color3.fromRGB(255, 190, 55), Weight = 4},
        Mythic = {Color = Color3.fromRGB(255, 75, 115), Weight = 1},
    },

    Models = {
        {Id = "byte_bot", Name = "Byte Bot", Rarity = "Common", BaseValue = 5},
        {Id = "pixel_mind", Name = "Pixel Mind", Rarity = "Rare", BaseValue = 15},
        {Id = "neural_core", Name = "Neural Core", Rarity = "Epic", BaseValue = 40},
        {Id = "quantum_ai", Name = "Quantum AI", Rarity = "Legendary", BaseValue = 100},
        {Id = "singularity", Name = "Singularity", Rarity = "Mythic", BaseValue = 300},
    },
}

return AIData
