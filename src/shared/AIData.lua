--!strict
-- AI collectible catalog. Rarity weights total 100.

local AIData = {
    Rarities = {
        Common = {Color = Color3.fromRGB(190, 200, 210), Weight = 48},
        Rare = {Color = Color3.fromRGB(65, 155, 255), Weight = 27},
        Epic = {Color = Color3.fromRGB(175, 85, 255), Weight = 15},
        Legendary = {Color = Color3.fromRGB(255, 190, 55), Weight = 8},
        Mythic = {Color = Color3.fromRGB(255, 75, 115), Weight = 2},
    },

    Models = {
        {Id="byte_bot", Name="Byte Bot", Rarity="Common", BaseValue=5},
        {Id="pixel_mind", Name="Pixel Mind", Rarity="Common", BaseValue=6},
        {Id="data_spark", Name="Data Spark", Rarity="Common", BaseValue=7},
        {Id="micro_chip", Name="Micro Chip", Rarity="Common", BaseValue=8},
        {Id="cloud_pup", Name="Cloud Pup", Rarity="Common", BaseValue=9},
        {Id="bit_buddy", Name="Bit Buddy", Rarity="Common", BaseValue=10},
        {Id="code_critter", Name="Code Critter", Rarity="Common", BaseValue=11},
        {Id="tiny_titan", Name="Tiny Titan", Rarity="Common", BaseValue=12},
        {Id="blue_screen", Name="Blue Screen", Rarity="Common", BaseValue=13},
        {Id="circuit_kit", Name="Circuit Kit", Rarity="Common", BaseValue=14},
        {Id="neon_nano", Name="Neon Nano", Rarity="Rare", BaseValue=20},
        {Id="logic_fox", Name="Logic Fox", Rarity="Rare", BaseValue=24},
        {Id="cyber_owl", Name="Cyber Owl", Rarity="Rare", BaseValue=28},
        {Id="quantum_cube", Name="Quantum Cube", Rarity="Rare", BaseValue=32},
        {Id="neural_core", Name="Neural Core", Rarity="Rare", BaseValue=36},
        {Id="holo_hound", Name="Holo Hound", Rarity="Rare", BaseValue=40},
        {Id="syntax_serpent", Name="Syntax Serpent", Rarity="Rare", BaseValue=44},
        {Id="photon_panda", Name="Photon Panda", Rarity="Rare", BaseValue=48},
        {Id="matrix_moth", Name="Matrix Moth", Rarity="Epic", BaseValue=65},
        {Id="plasma_phoenix", Name="Plasma Phoenix", Rarity="Epic", BaseValue=75},
        {Id="singularity_eye", Name="Singularity Eye", Rarity="Epic", BaseValue=85},
        {Id="void_weaver", Name="Void Weaver", Rarity="Epic", BaseValue=95},
        {Id="hyperion", Name="Hyperion", Rarity="Epic", BaseValue=110},
        {Id="omega_sentinel", Name="Omega Sentinel", Rarity="Epic", BaseValue=125},
        {Id="quantum_ai", Name="Quantum AI", Rarity="Legendary", BaseValue=180},
        {Id="star_architect", Name="Star Architect", Rarity="Legendary", BaseValue=220},
        {Id="neon_overlord", Name="Neon Overlord", Rarity="Legendary", BaseValue=260},
        {Id="chrono_prime", Name="Chrono Prime", Rarity="Legendary", BaseValue=320},
        {Id="celestial_core", Name="Celestial Core", Rarity="Mythic", BaseValue=500},
        {Id="the_singularity", Name="The Singularity", Rarity="Mythic", BaseValue=750},
    },
}

return AIData
