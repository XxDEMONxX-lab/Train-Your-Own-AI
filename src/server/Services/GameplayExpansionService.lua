--!strict
-- Manual hardware assembly, patch-cable routing, breaker safety, AI testing,
-- global Top Models board and desert data-center construction.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local AntiCheatService = require(script.Parent.Parent:WaitForChild("AntiCheat"):WaitForChild("AntiCheatService"))

local Expansion = {}
local BestScores = DataStoreService:GetOrderedDataStore("BuildAIUltimate_TopModels_v1")
local bound: {[Player]: boolean} = {}
local lastTest: {[Player]: number} = {}
local breakerResetAt: {[Player]: number} = {}

local COMPONENTS = {
    {Id="CPU", Label="Neural CPU", Offset=Vector3.new(-25, 3.2, -18)},
    {Id="RAM", Label="Memory Modules", Offset=Vector3.new(-15, 3.2, -18)},
    {Id="GPU", Label="AI Accelerator GPU", Offset=Vector3.new(-5, 3.2, -18)},
    {Id="PSU", Label="Power Supply", Offset=Vector3.new(5, 3.2, -18)},
    {Id="FAN", Label="Cooling Fan", Offset=Vector3.new(15, 3.2, -18)},
}
local CABLES = {
    {Id="CPU_POWER", Label="CPU power", Target="PSU", Offset=Vector3.new(-25, 3.2, -29)},
    {Id="GPU_POWER", Label="GPU power", Target="GPU", Offset=Vector3.new(-15, 3.2, -29)},
    {Id="DATA_LINK", Label="Data bus", Target="CPU", Offset=Vector3.new(-5, 3.2, -29)},
    {Id="COOLING_LINK", Label="Cooling control", Target="FAN", Offset=Vector3.new(5, 3.2, -29)},
}

local function part(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material?)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=position
    p.Anchored=true; p.Material=material or Enum.Material.Metal; p.Color=color
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent
    return p
end
local function prompt(parent: BasePart, action: string, object: string)
    local p=Instance.new("ProximityPrompt"); p.ActionText=action; p.ObjectText=object
    p.MaxActivationDistance=11; p.HoldDuration=0.45; p.RequiresLineOfSight=false; p.Parent=parent
    return p
end
local function label(parent: BasePart, title: string)
    local gui=Instance.new("BillboardGui"); gui.Size=UDim2.fromOffset(180,32); gui.StudsOffset=Vector3.new(0,2.5,0)
    gui.MaxDistance=75; gui.AlwaysOnTop=false; gui.Parent=parent
    local t=Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundColor3=Config.Colors.Background
    t.BackgroundTransparency=0.12; t.Text=title; t.TextColor3=Config.Colors.Cyan
    t.TextScaled=true; t.Font=Enum.Font.GothamBold; t.Parent=gui
end
local function cash(player: Player, amount: number): boolean
    local value=EconomyService.GetCash(player)
    if not value or value.Value<amount then return false end
    value.Value-=amount; return true
end
local function allInstalled(player: Player): boolean
    for _, item in ipairs(COMPONENTS) do
        if player:GetAttribute("Hardware_"..item.Id)~=true then return false end
    end
    return true
end
local function updateAssembly(player: Player, plot)
    local ready=allInstalled(player)
    player:SetAttribute("HardwareReady",ready)
    local links=0
    for _, item in ipairs(CABLES) do if player:GetAttribute("Cable_"..item.Id)==true then links+=1 end end
    player:SetAttribute("CableLinks",links)
    for _, item in ipairs(COMPONENTS) do
        local machine=plot.Model:FindFirstChild("Hardware_"..item.Id,true)
        if machine and machine:IsA("BasePart") then
            machine.Color=player:GetAttribute("Hardware_"..item.Id)==true and Color3.fromRGB(45,190,135) or Color3.fromRGB(38,75,105)
        end
    end
    for _, item in ipairs(CABLES) do
        local machine=plot.Model:FindFirstChild("CableNode_"..item.Id,true)
        if machine and machine:IsA("BasePart") then
            machine.Color=player:GetAttribute("Cable_"..item.Id)==true and Color3.fromRGB(40,205,150) or Config.Colors.Cyan
        end
    end
end

local function createLeaderboard(parent: Instance, origin: Vector3)
    local board=part(parent,"TopModelsLeaderboard",Vector3.new(18,11,0.8),origin+Vector3.new(26,7,-36),Color3.fromRGB(12,25,45),Enum.Material.Metal)
    local gui=Instance.new("SurfaceGui"); gui.Name="LeaderboardSurface"; gui.Face=Enum.NormalId.Front
    gui.CanvasSize=Vector2.new(700,440); gui.Parent=board
    local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,0,0,65); title.BackgroundTransparency=1
    title.Text="GLOBAL TOP AI MODELS"; title.TextColor3=Config.Colors.Cyan; title.TextScaled=true
    title.Font=Enum.Font.GothamBold; title.Parent=gui
    local rows=Instance.new("TextLabel"); rows.Name="LeaderboardRows"; rows.Position=UDim2.fromOffset(20,75)
    rows.Size=UDim2.new(1,-40,1,-90); rows.BackgroundTransparency=1; rows.Text="Loading global rankings..."
    rows.TextColor3=Config.Colors.White; rows.TextSize=25; rows.TextXAlignment=Enum.TextXAlignment.Left
    rows.TextYAlignment=Enum.TextYAlignment.Top; rows.Font=Enum.Font.Gotham; rows.Parent=gui
    return rows
end
local function refreshLeaderboard(rows: TextLabel)
    local ok,pages=pcall(function() return BestScores:GetSortedAsync(false,5) end)
    if not ok then rows.Text="Leaderboard temporarily unavailable."; return end
    local output={"TOP 5 TRAINED MODELS"}
    for rank, entry in ipairs(pages:GetCurrentPage()) do
        local userId=tonumber(entry.key)
        local display="Player"
        if userId then
            local nameOk,name=pcall(function() return game:GetService("Players"):GetNameFromUserIdAsync(userId) end)
            if nameOk then display=name end
        end
        table.insert(output,string.format("%d. %s  —  %d pts",rank,display,entry.value))
    end
    rows.Text=table.concat(output,"\n")
end
local function makeDesertSite(plot, player: Player)
    local origin=plot.Origin+Vector3.new(0,1.2,58)
    local folder=Instance.new("Folder"); folder.Name="DesertExpansion"; folder.Parent=plot.Model
    local sand=part(folder,"PurchasedDesertLand",Vector3.new(68,1,42),origin,Color3.fromRGB(190,157,100),Enum.Material.Sand)
    sand.Transparency=1
    local sign=part(folder,"DesertLandSign",Vector3.new(12,4,0.8),origin+Vector3.new(0,4,-18),Color3.fromRGB(95,70,45),Enum.Material.Wood)
    sign.Transparency=1; label(sign,"DESERT DATA CAMPUS")
    local landNode=part(folder,"LandOffice",Vector3.new(5,4,5),origin+Vector3.new(-25,2.5,0),Color3.fromRGB(95,75,48))
    local architectNode=part(folder,"ArchitectOffice",Vector3.new(5,5,5),origin+Vector3.new(-12,3,0),Color3.fromRGB(70,90,125))
    local crewNode=part(folder,"ConstructionOffice",Vector3.new(5,5,5),origin+Vector3.new(2,3,0),Color3.fromRGB(65,105,80))
    label(landNode,"LAND OFFICE"); label(architectNode,"ARCHITECT"); label(crewNode,"BUILD CREW")
    local landPrompt=prompt(landNode,"Purchase land ($250,000)","Desert expansion")
    local architectPrompt=prompt(architectNode,"Hire architect ($50,000)","Design your data center")
    local crewPrompt=prompt(crewNode,"Hire crew ($25,000)","Construction team")
    local function visuals()
        local owned=player:GetAttribute("DesertLandOwned")==true
        sand.Transparency=owned and 0 or 1; sign.Transparency=owned and 0 or 1
        landNode.Transparency=0; architectNode.Transparency=owned and 0 or 1; crewNode.Transparency=owned and 0 or 1
        architectPrompt.Enabled=owned; crewPrompt.Enabled=owned
    end
    landPrompt.Triggered:Connect(function(who)
        if who~=player or not AntiCheatService.ValidatePrompt(player,landPrompt,"BuyDesertLand",2) then return end
        if (player:GetAttribute("NetworkStage") or 1)<4 or player:GetAttribute("DesertLandOwned")==true then return end
        if not cash(player,Config.DesertLandCost) then return end
        player:SetAttribute("DesertLandOwned",true); visuals()
    end)
    architectPrompt.Triggered:Connect(function(who)
        if who~=player or not AntiCheatService.ValidatePrompt(player,architectPrompt,"HireArchitect",2) then return end
        if player:GetAttribute("DesertLandOwned")~=true or player:GetAttribute("ArchitectHired")==true then return end
        if not cash(player,Config.DesertArchitectCost) then return end
        player:SetAttribute("ArchitectHired",true); architectPrompt.ActionText="ARCHITECT HIRED"
    end)
    local function buildDataCenter()
        if folder:FindFirstChild("DesertDataCenter") then return end
        local building=Instance.new("Model"); building.Name="DesertDataCenter"; building.Parent=folder
        part(building,"Foundation",Vector3.new(42,1,28),origin+Vector3.new(0,1.5,0),Color3.fromRGB(30,40,55),Enum.Material.Metal)
        part(building,"MainHall",Vector3.new(38,18,24),origin+Vector3.new(0,11,0),Color3.fromRGB(25,55,85),Enum.Material.Metal)
        for rack=1,8 do
            local x=-16+((rack-1)%4)*10
            local z=-7+math.floor((rack-1)/4)*12
            local server=part(building,"ServerRack_"..rack,Vector3.new(3,12,4),origin+Vector3.new(x,8,z),Color3.fromRGB(12,24,40),Enum.Material.Metal)
            for led=1,5 do part(building,"RackLED",Vector3.new(2.4,0.18,0.15),server.Position+Vector3.new(0,-5+led*1.8,-2.08),Config.Colors.Cyan,Enum.Material.Neon) end
        end
        local roof=part(building,"Roof",Vector3.new(40,1,26),origin+Vector3.new(0,20.5,0),Color3.fromRGB(18,28,45),Enum.Material.Metal)
        label(roof,"DESERT AI DATA CENTER • CONSTRUCTION COMPLETE")
    end
    local function startConstruction()
        if player:GetAttribute("ConstructionInProgress")==true or player:GetAttribute("DesertDataCenterBuilt")==true then return end
        player:SetAttribute("ConstructionInProgress",true)
        player:SetAttribute("ConstructionProgress",0)
        task.spawn(function()
            for step=1,6 do
                task.wait(Config.DesertConstructionSeconds/6)
                if not player.Parent then return end
                player:SetAttribute("ConstructionProgress",math.floor(step/6*100))
            end
            player:SetAttribute("ConstructionInProgress",false)
            player:SetAttribute("DesertDataCenterBuilt",true)
            buildDataCenter()
        end)
    end
    crewPrompt.Triggered:Connect(function(who)
        if who~=player or not AntiCheatService.ValidatePrompt(player,crewPrompt,"HireConstructionCrew",2) then return end
        if player:GetAttribute("ArchitectHired")~=true then return end
        if player:GetAttribute("ConstructionCrewHired")~=true then
            if not cash(player,Config.ConstructionCrewCost) then return end
            player:SetAttribute("ConstructionCrewHired",true)
            crewPrompt.ActionText="CREW HIRED"
        end
        startConstruction()
    end)
    visuals()
    if player:GetAttribute("ArchitectHired")==true then architectPrompt.ActionText="ARCHITECT HIRED" end
    if player:GetAttribute("ConstructionCrewHired")==true then
        crewPrompt.ActionText="CREW HIRED"
        if player:GetAttribute("DesertDataCenterBuilt")==true then buildDataCenter() else startConstruction() end
    end
end

function Expansion.BindPlayer(player: Player, plot)
    if bound[player] then return end
    bound[player]=true
    local model=plot.Model
    local origin=plot.Origin
    local hardwareFolder=Instance.new("Folder"); hardwareFolder.Name="ManualHardware"; hardwareFolder.Parent=model
    local hardwareSockets: {[string]: BasePart} = {}
    local partsDepot=Instance.new("Folder"); partsDepot.Name="HardwarePartsDepot"; partsDepot.Parent=model
    player:SetAttribute("CarryingHardware","")
    player.CharacterRemoving:Connect(function() player:SetAttribute("CarryingHardware","") end)
    for index, item in ipairs(COMPONENTS) do
        local node=part(hardwareFolder,"Hardware_"..item.Id,Vector3.new(5,3,4),origin+item.Offset,Color3.fromRGB(38,75,105),Enum.Material.Metal)
        hardwareSockets[item.Id]=node
        label(node,item.Label.." SOCKET")
        local install=prompt(node,"Install "..item.Label,"Assembly socket")
        local pickupNode=part(partsDepot,"Pickup_"..item.Id,Vector3.new(2.8,2,2.8),origin+Vector3.new(-25+(index-1)*9,2.2,30),Color3.fromRGB(55,95,135),Enum.Material.Metal)
        label(pickupNode,"PICK UP "..item.Id)
        local pickup=prompt(pickupNode,"Pick up "..item.Id,"Hardware parts depot")
        pickup.Triggered:Connect(function(who)
            if who~=player or not AntiCheatService.ValidatePrompt(player,pickup,"Pickup"..item.Id,0.7) then return end
            if player:GetAttribute("Hardware_"..item.Id)==true or player:GetAttribute("CarryingHardware")~="" then return end
            if (player:GetAttribute("HardwareParts") or 0)<1 then return end
            local character=player.Character
            local hand=character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm") or character:FindFirstChild("HumanoidRootPart"))
            if not character or not hand or not hand:IsA("BasePart") then return end
            local carried=part(character,"CarriedHardware",Vector3.new(1.5,0.8,1.2),hand.Position,Color3.fromRGB(80,170,225),Enum.Material.Metal)
            carried.Anchored=false; carried.CanCollide=false; carried.Massless=true
            carried.CFrame=hand.CFrame*CFrame.new(0,-0.65,-0.55)
            local weld=Instance.new("WeldConstraint"); weld.Part0=hand; weld.Part1=carried; weld.Parent=carried
            player:SetAttribute("CarryingHardware",item.Id)
            pickup.ActionText="PICKED UP"
        end)
        install.Triggered:Connect(function(who)
            if who~=player or not AntiCheatService.ValidatePrompt(player,install,"Install"..item.Id,0.7) then return end
            if player:GetAttribute("Hardware_"..item.Id)==true or player:GetAttribute("CarryingHardware")~=item.Id then return end
            local stock=player:GetAttribute("HardwareParts") or 0
            if stock<1 then return end
            player:SetAttribute("HardwareParts",stock-1)
            player:SetAttribute("CarryingHardware","")
            local character=player.Character
            local carried=character and character:FindFirstChild("CarriedHardware")
            if carried then carried:Destroy() end
            player:SetAttribute("Hardware_"..item.Id,true)
            install.ActionText="INSTALLED"; pickup.ActionText="ALREADY INSTALLED"
            updateAssembly(player,plot)
        end)
        if player:GetAttribute("Hardware_"..item.Id)==true then
            install.ActionText="INSTALLED"; pickup.ActionText="ALREADY INSTALLED"
        end
    end
    local cableFolder=Instance.new("Folder"); cableFolder.Name="ManualCableNodes"; cableFolder.Parent=model
    for _, item in ipairs(CABLES) do
        local node=part(cableFolder,"CableNode_"..item.Id,Vector3.new(2.2,2.2,2.2),origin+item.Offset,Config.Colors.Cyan,Enum.Material.Neon)
        label(node,item.Label)
        local source=Instance.new("Attachment"); source.Parent=node
        local targetPart=hardwareSockets[item.Target]
        local target=Instance.new("Attachment"); target.Position=Vector3.new(0,0,-2); target.Parent=targetPart
        local beam=Instance.new("Beam"); beam.Name="PatchCableBeam_"..item.Id
        beam.Attachment0=source; beam.Attachment1=target; beam.Width0=0.12; beam.Width1=0.12
        beam.Color=ColorSequence.new(Config.Colors.Cyan); beam.LightEmission=0.7
        beam.Enabled=player:GetAttribute("Cable_"..item.Id)==true; beam.Parent=node
        local p=prompt(node,"Connect "..item.Label,"Patch cable routing")
        if beam.Enabled then p.ActionText="CONNECTED" end
        p.Triggered:Connect(function(who)
            if who~=player or not AntiCheatService.ValidatePrompt(player,p,"Patch"..item.Id,0.7) then return end
            if player:GetAttribute("Cable_"..item.Id)==true then return end
            local stock=player:GetAttribute("PatchCables") or 0
            if stock<1 then return end
            player:SetAttribute("PatchCables",stock-1); player:SetAttribute("Cable_"..item.Id,true)
            beam.Enabled=true; p.ActionText="CONNECTED"; updateAssembly(player,plot)
        end)
    end
    updateAssembly(player,plot)

    local breaker=part(model,"CircuitBreaker",Vector3.new(4,5,2),origin+Vector3.new(25,4.5,-5),Color3.fromRGB(90,65,35),Enum.Material.Metal)
    label(breaker,"MAIN CIRCUIT BREAKER")
    local reset=prompt(breaker,"Reset breaker","Electrical safety panel")
    reset.Triggered:Connect(function(who)
        if who~=player or not AntiCheatService.ValidatePrompt(player,reset,"ResetBreaker",1) then return end
        if player:GetAttribute("PowerTripped")~=true or os.clock()<(breakerResetAt[player] or 0) then return end
        player:SetAttribute("PowerTripped",false); reset.ActionText="BREAKER ONLINE"
    end)
    player:SetAttribute("PowerTripped",false)
    task.spawn(function()
        while player.Parent and bound[player] do
            task.wait(3)
            local demand=player:GetAttribute("PowerDemand") or 0
            local capacity=player:GetAttribute("PowerCapacity") or 1
            if player:GetAttribute("PowerTripped")~=true and demand>capacity*1.35 then
                player:SetAttribute("PowerTripped",true); breakerResetAt[player]=os.clock()+12
                reset.ActionText="TRIPPED • WAIT 12s"
            end
        end
    end)

    local testNode=part(model,"AITestBench",Vector3.new(7,4,6),origin+Vector3.new(14,5,-27),Color3.fromRGB(75,55,115),Enum.Material.Neon)
    label(testNode,"AI MODEL TEST BENCH")
    local testPrompt=prompt(testNode,"Run AI benchmark","Model evaluation")
    testPrompt.Triggered:Connect(function(who)
        if who~=player or not AntiCheatService.ValidatePrompt(player,testPrompt,"AITest",3) then return end
        if os.clock()-(lastTest[player] or 0)<30 then return end
        if player:GetAttribute("HardwareReady")~=true or (player:GetAttribute("CableLinks") or 0)<4 then return end
        if player:GetAttribute("AIGeneration")<2 then return end
        lastTest[player]=os.clock()
        local generation=player:GetAttribute("AIGeneration") or 1
        local score=math.clamp(generation*100+math.random(0,100),0,1000)
        local grade=score>=900 and "S" or score>=750 and "A" or score>=600 and "B" or score>=450 and "C" or "D"
        player:SetAttribute("LastModelScore",score); player:SetAttribute("LastModelGrade",grade)
        local best=player:GetAttribute("BestModelScore") or 0
        if score>best then
            player:SetAttribute("BestModelScore",score)
            task.spawn(function()
                local ok,err=pcall(function() BestScores:UpdateAsync(tostring(player.UserId),function(current) return math.max(tonumber(current) or 0,score) end) end)
                if not ok then warn("[TopModels] Score save failed: "..tostring(err)) end
            end)
        end
        testPrompt.ActionText="GRADE "..grade.." • "..score.." PTS"
    end)

    local rows=createLeaderboard(model,origin)
    local savedBest=player:GetAttribute("BestModelScore") or 0
    if savedBest>0 then task.spawn(function() pcall(function() BestScores:UpdateAsync(tostring(player.UserId),function(current) return math.max(tonumber(current) or 0,savedBest) end) end) end) end
    task.spawn(function()
        while player.Parent and bound[player] do
            refreshLeaderboard(rows); task.wait(60)
        end
    end)
    makeDesertSite(plot,player)
end

function Expansion.Release(player: Player)
    bound[player]=nil; lastTest[player]=nil; breakerResetAt[player]=nil
end
return Expansion
