local ReplicatedStorage=game:GetService("ReplicatedStorage")
workspace:SetAttribute("RR_WorldReady",false)
local RunService=game:GetService("RunService")
local CollectionService=game:GetService("CollectionService")
local systems=script.Parent:WaitForChild("RuRails")
local Placement=require(systems.Placement)
local Physics=require(systems.Physics)
local Enemies=require(systems.Enemies)
local Train=require(systems.Train)
Physics.Init(); Enemies.Init(); Train.Init()
local assets=ReplicatedStorage.Models
local templates=assets.Models
local terrainTemplates=templates.Terain
local world=workspace.Models.Terain
local random=Random.new()
local chunkLength=2045
local nextX=0
local chunks={}
local buildingNames={"Trash","SmallHouse","Road","House","Bank","5-House","GasStation","Town","Barier","Apartment","House2","House3","House4","Electrical Lines","UtilityPole2","Complecks"}
local loot={"AK47","AmmunitionAK47","AmmunitionGun","AmmunitionMiniGun","AmmunitionRocketLauncher","AmmunitionShotGun","Bag","Broken bottle","C4","Gun","HatRUS","Healing  Drink","Metal","Mini Gun","RocketLauncher","Shot gun","Speed Drink","SprialWiring","Сanister","Cassette","Chair","Fridge","Gramophone","Microwave","Old Table","RadioMag","RadioStal","RadioVintage","Small Table","TV","HatSSSR","KInife","Battery","FlashLight","WoodenChair"}
local npcNames={"FSB","PoliceOfficer","Gopota","Homeless","Grandma"}
local function folder(parent,name)
	local result=parent:FindFirstChild(name)
	if not result then result=Instance.new("Folder");result.Name=name;result.Parent=parent end
	return result
end
local function lootPosition(object,building)
	local spawn=building:FindFirstChild("Spawn")
	local a=spawn and spawn:FindFirstChild("Part1")
	local b=spawn and spawn:FindFirstChild("Part2")
	if not a or not b then return false end
	local x=random:NextNumber(math.min(a.Position.X,b.Position.X),math.max(a.Position.X,b.Position.X))
	local z=random:NextNumber(math.min(a.Position.Z,b.Position.Z),math.max(a.Position.Z,b.Position.Z))
	local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances={building};params.RespectCanCollide=true
	local hit=workspace:Raycast(Vector3.new(x,math.max(a.Position.Y,b.Position.Y)+80,z),Vector3.new(0,-200,0),params)
	if not hit then return false end
	local cf,size=object:GetBoundingBox()
	local pivot=object:GetPivot()
	local target=CFrame.new(x,hit.Position.Y+size.Y/2+0.2,z)*cf.Rotation
	object:PivotTo(target*cf:ToObjectSpace(pivot))
	return true
end
local function populate(building)
	for _=1,random:NextInteger(2,10) do
		local name=loot[random:NextInteger(1,#loot)]
		local template=assets.Tools:FindFirstChild(name) or assets.Mebel:FindFirstChild(name)
		if template and template:IsA("Model") then
			local object=template:Clone()
			if lootPosition(object,building) then
				object.Parent=folder(building,"Tools");CollectionService:AddTag(object,"RR_Item");Physics.prepareItem(object)
			else object:Destroy() end
		end
	end
	for _=1,random:NextInteger(1,5) do
		local template=assets.Persons:FindFirstChild(npcNames[random:NextInteger(1,#npcNames)])
		if template then
			local npc=template:Clone()
			if lootPosition(npc,building) then npc.Parent=folder(building,"Persons");Enemies.Register(npc)
			else npc:Destroy() end
		end
	end
end
local function populateTerrain(terrain)
	Placement.zones(terrain)
	for _=1,random:NextInteger(1,3) do
		local template=templates.Structurs:FindFirstChild(buildingNames[random:NextInteger(1,#buildingNames)])
		if template then
			local building=template:Clone()
			if Placement.try(building,terrain:FindFirstChild("Spawn"),terrain) then
				building.Parent=folder(terrain,"Structurs");populate(building)
			else building:Destroy() end
		end
	end
	-- Once per chunk, rather than once for every building/recursive branch.
	for _=1,random:NextInteger(50,100) do
		local template=templates.Decor:FindFirstChild(random:NextInteger(1,15)==15 and "SmowMan" or "SnowTree")
		if template then
			local decor=template:Clone()
			if Placement.try(decor,terrain:FindFirstChild("SpawnDecor"),terrain) then decor.Parent=folder(terrain,"Decors")
			else decor:Destroy() end
		end
	end
end
local function generate(name)
	local template=terrainTemplates:FindFirstChild(name)
	if not template then return end
	local chunk=template:Clone()
	chunk:PivotTo(chunk:GetPivot()+Vector3.new(nextX,0,0))
	chunk.Parent=world; table.insert(chunks,chunk)
	populateTerrain(chunk)
	nextX-=chunkLength
	return chunk
end
local function randomChunk()
	local roll=random:NextInteger(1,150)
	return if roll<=10 then "Povorite" elseif roll<=20 then "Reals" elseif roll<=30 then "Road"
		elseif roll<=40 then "Road2" elseif roll<=50 then "Reals2" else "Clasic"
end
generate("Start")
local train=workspace:FindFirstChild("Train") or world:FindFirstChild("Train")
if not train then
	train=terrainTemplates:WaitForChild("Train"):Clone()
end
train.Parent=world
Train.Register(train)
for _=1,4 do generate(randomChunk());task.wait() end
workspace:SetAttribute("RR_WorldReady",true)
local busy,finished=false,false
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
	elapsed+=dt;if elapsed<0.5 or busy or finished then return end;elapsed=0
	local root=train:FindFirstChild("Main Conveyor")
	if not root or root.Position.X>nextX+chunkLength*3 then return end
	busy=true
	task.spawn(function()
		for _=1,4 do
			if nextX < -100000 then generate("End");finished=true;break end
			generate(randomChunk());task.wait()
		end
		for i=#chunks,1,-1 do
			local chunk=chunks[i]
			if chunk.Name~="Start" and chunk:GetPivot().X>root.Position.X+chunkLength*3 then
				chunk:Destroy();table.remove(chunks,i)
			end
		end
		busy=false
	end)
end)
