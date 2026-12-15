local CollectionService=game:GetService("CollectionService")
local PhysicsService=game:GetService("PhysicsService")
local systems=game.ServerScriptService.RuRails
local Physics,Items,Enemies,Train,Placement=require(systems.Physics),require(systems.Items),require(systems.Enemies),require(systems.Train),require(systems.Placement)
Physics.Init();Items.Init();Enemies.Init();Train.Init()
local passed,failed=0,0
local fixtures=Instance.new("Folder");fixtures.Name="RegressionFixtures";fixtures.Parent=workspace
local function part(parent,name,position,size)
	local p=Instance.new("Part");p.Name=name;p.Size=size or Vector3.new(2,2,2);p.Position=position;p.Anchored=true;p.Parent=parent;return p
end
local function character(name,position)
	local model=Instance.new("Model");model.Name=name
	local root=part(model,"HumanoidRootPart",position)
	part(model,"Head",position+Vector3.new(0,2,0))
	local h=Instance.new("Humanoid");h.RequiresNeck=false;h.BreakJointsOnDeath=false;h.Parent=model
	model.PrimaryPart=root;model.Parent=fixtures
	return model,h,root
end
local function playerAt(position,id)
	local model=character("TestPlayer",position)
	local attributes={}
	return {Character=model,UserId=id or 9901,Parent=game.Players,
		SetAttribute=function(_,name,value) attributes[name]=value end,
		GetAttribute=function(_,name) return attributes[name] end}
end
local function test(name,callback)
	local ok,err=pcall(callback)
	if ok then passed+=1;print("[RuRailsTest] PASS "..name)
	else failed+=1;warn("[RuRailsTest] FAIL "..name..": "..tostring(err)) end
end
part(fixtures,"Ground",Vector3.new(0,98,0),Vector3.new(1000,2,1000))

test("Items collide with world but not living Humanoids",function()
	assert(not PhysicsService:CollisionGroupsAreCollidable("RR_Items","RR_Actors"))
	assert(PhysicsService:CollisionGroupsAreCollidable("RR_Items","Default"))
	assert(PhysicsService:CollisionGroupsAreCollidable("RR_Corpses","Default"))
	assert(not PhysicsService:CollisionGroupsAreCollidable("RR_Corpses","RR_Actors"))
end)
test("Item assembly preserves offsets and ground collision",function()
	local model=Instance.new("Model");model.Parent=fixtures
	local root=part(model,"Handle",Vector3.new(0,104,0))
	local detail=part(model,"Detail",Vector3.new(2,104,0))
	Physics.prepareItem(model)
	assert(not root.Anchored and root.CanCollide and root.CollisionGroup=="RR_Items")
	assert((detail.Position-root.Position-Vector3.new(2,0,0)).Magnitude<0.01)
	assert(root:FindFirstChild("RR_ItemAssembly"))
	model:Destroy()
end)
test("Drag owns whole object, rejects theft, NaN and untagged targets",function()
	local object=Instance.new("Model");object.Parent=fixtures
	local root=part(object,"Handle",Vector3.new(0,105,0))
	CollectionService:AddTag(object,"RR_Item");Physics.prepareItem(object)
	local first=playerAt(Vector3.new(3,105,0),9901)
	local second=playerAt(Vector3.new(4,105,0),9902)
	Items.HandleAction(first,"Grab",root)
	assert(Items.isHeld(object) and root:FindFirstChild("RR_Drag"))
	Items.HandleAction(second,"Grab",root)
	assert(object:GetAttribute("RR_CarriedBy")==9901)
	local before=root.RR_Drag.Position
	Items.HandleAction(first,"Move",root,Vector3.new(0/0,0,0))
	assert(root.RR_Drag.Position==before)
	Items.HandleAction(first,"Release")
	assert(not Items.isHeld(object) and not root:FindFirstChild("RR_Drag") and root.CanCollide)
	assert(object:GetAttribute("RR_CarriedBy")==nil)
	local untagged=part(fixtures,"Scenery",Vector3.new(2,105,0))
	Items.HandleAction(second,"Grab",untagged)
	assert(not untagged:FindFirstChild("RR_Drag"))
	object:Destroy()
end)
test("Dead enemies cannot attack and their corpse remains draggable",function()
	local npc,h,root=character("Gopota",Vector3.new(0,105,20))
	Enemies.Register(npc);task.wait(0.1)
	h.Health=0;task.wait(0.15)
	local player=playerAt(Vector3.new(3,105,20),9903)
	assert(CollectionService:HasTag(npc,"RR_Corpse"))
	assert(not Enemies.CanAttack(npc,player.Character.HumanoidRootPart))
	Items.HandleAction(player,"Grab",root)
	assert(Items.isHeld(npc),"Corpse must keep a usable root")
	Items.release(player);npc:Destroy()
end)
test("Living enemies pause their AI while carried",function()
	local npc,h,root=character("Grandma",Vector3.new(0,105,40))
	root.Anchored=false; npc.Head.Anchored=false
	local joint=Instance.new("WeldConstraint");joint.Part0=root;joint.Part1=npc.Head;joint.Parent=root
	Enemies.Register(npc);task.wait(0.1)
	local player=playerAt(Vector3.new(3,105,40),9904)
	Items.HandleAction(player,"Grab",root)
	assert(Items.isHeld(npc) and h.PlatformStand)
	assert(not Enemies.CanAttack(npc,player.Character.HumanoidRootPart))
	Items.release(player);assert(not h.PlatformStand);npc:Destroy()
end)
test("Failed building placement leaves no building on the railway",function()
	local terrain=Instance.new("Model");terrain.Parent=fixtures
	local rails=Instance.new("Model");rails.Name="Rails";rails.Parent=terrain
	part(rails,"Rail",Vector3.new(200,100,0),Vector3.new(200,1,10))
	local region=Instance.new("Folder");region.Parent=terrain
	part(region,"Part1",Vector3.new(180,0,0));part(region,"Part2",Vector3.new(220,0,0))
	local building=Instance.new("Model");part(building,"Wall",Vector3.new(0,5,0),Vector3.new(12,10,12))
	local original=building:GetPivot()
	assert(not Placement.try(building,region,terrain))
	assert(building:GetPivot()==original)
	region.Part1.Position=Vector3.new(180,0,60);region.Part2.Position=Vector3.new(220,0,60)
	assert(Placement.try(building,region,terrain),"A valid roadside position must be accepted")
	building:Destroy();terrain:Destroy()
end)
test("Train doors animate local joints while the chassis moves",function()
	local train=Instance.new("Model");train.Parent=fixtures
	local root=part(train,"Main Conveyor",Vector3.new(40,105,0))
	local body=part(train,"TrainEnginecar",root.Position,Vector3.new(10,2,6))
	local fuel=Instance.new("NumberValue");fuel.Name="Top";fuel.Value=1000;fuel.Parent=body
	local group=Instance.new("Model");group.Parent=body
	local moving=part(group,"hitbox",root.Position+Vector3.new(0,2,0))
	local one=part(group,"one",moving.Position)
	local two=part(group,"two",moving.Position);two.CFrame*=CFrame.Angles(0,math.rad(60),0)
	local click=Instance.new("ProximityPrompt");click.Parent=moving
	local source=Instance.new("Script");source.Parent=click
	Train.BindControl(source,"Door")
	local motor=moving:FindFirstChild("RR_ControlMotor")
	assert(motor and motor.Part0==body and motor.Part1==moving)
	local expected=body.CFrame:ToObjectSpace(two.CFrame)
	local player=playerAt(moving.Position+Vector3.new(3,0,0),9905)
	Train.ActivateControl(moving,player)
	task.wait(0.6)
	assert((motor.C0.Position-expected.Position).Magnitude<0.01)
	local relative=motor.C0
	train:PivotTo(train:GetPivot()+Vector3.new(100,0,0));task.wait(0.1)
	assert(motor.C0==relative and not moving.Anchored)
	assert(math.abs(select(2,motor.C0:ToOrientation()))>0.5,"Door should rotate around its vertical hinge")
	train:Destroy()
end)
workspace:SetAttribute("RR_TestsPassed",passed)
workspace:SetAttribute("RR_TestsFailed",failed)
print(string.format("[RuRailsTest] RESULT %d passed, %d failed",passed,failed))
