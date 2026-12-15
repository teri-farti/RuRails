-- Run through execute_luau in a disposable Studio Server playtest.
-- Uses the real asset templates and intake sensors; never saves playtest changes.
local P=require(game.ServerScriptService.RuRails.Placement)
local assets=game.ReplicatedStorage.Models.Models.Structurs
local result={}
for index,name in {"Town","GasStation"} do
	local terrain=Instance.new("Model")
	local rails=Instance.new("Model");rails.Name="Rails";rails.Parent=terrain
	local region=Instance.new("Folder")
	local x=1000000+index*100000
	local rail=Instance.new("Part");rail.Position=Vector3.new(x,0,0)
	rail.Size=Vector3.new(100000,1,16);rail.Anchored=true;rail.Parent=rails
	for _,n in {"Part1","Part2"} do
		local part=Instance.new("Part");part.Name=n;part.Position=Vector3.new(x,0,0);part.Parent=region
	end
	local m=assets[name]:Clone();local before=m:GetPivot()
	local ok=P.try(m,region,terrain);local after=m:GetPivot()
	local rotation=after.Rotation:FuzzyEq(before.Rotation,0.0001)
	local centered=math.abs(after.Z-before.Z)<0.001
	m:Destroy();terrain:Destroy();region:Destroy()
	assert(ok and centered and rotation,name.." must retain its authored railway passage")
	result[name]=true
end
for _,name in {"House","House2","House3","House4","SmallHouse","5-House","Apartment"} do
	local model=assets:FindFirstChild(name)
	if model then
		local p=model:GetPivot();local yaw=math.rad(73)
		local target=P.target(p,120,-80,yaw)
		assert(target.Rotation:FuzzyEq(CFrame.Angles(0,yaw,0)*p.Rotation,0.0001),name.." lost authored orientation")
		result[name]=true
	end
end
local player=game.Players:GetPlayers()[1]
assert(player,"Test player missing")
local sensor=workspace.Models.Terain.Start.Composter.touch
local template=game.ReplicatedStorage.Models.Mebel:FindFirstChild("Chair")
	or game.ReplicatedStorage.Models.Tools:FindFirstChild("WoodenChair")
assert(template,"Recyclable fixture missing")
local object=template:Clone()
object:SetAttribute("RR_LastHandledBy",player.UserId)
object:SetAttribute("RR_LastHandledAt",workspace:GetServerTimeNow())
player:SetAttribute("RR_TutorialStage",3)
local bounds=object:GetBoundingBox()
object:PivotTo(object:GetPivot()+(sensor.Position-bounds.Position))
object.Parent=workspace
game:GetService("CollectionService"):AddTag(object,"RR_Item")
local deadline=time()+3
repeat task.wait(0.1) until object.Parent==nil or time()>deadline
assert(object.Parent==nil,"Recycler did not accept released trash")
local output
for _,i in workspace:GetChildren() do
	if i.Name=="Сanister" and i:GetAttribute("RR_LastHandledBy")==player.UserId then output=i end
end
assert(output and player:GetAttribute("RR_TutorialStage")==4,"Recycler did not advance tutorial")
result.recycling=true
local train=workspace.Models.Terain.Train
local inlet=train.TrainEnginecar.Darka
local fuel=train.TrainEnginecar.Top
fuel.Value=8000
local canisterBounds=output:GetBoundingBox()
output:PivotTo(output:GetPivot()+(inlet.Position-canisterBounds.Position))
deadline=time()+3
repeat task.wait(0.1) until output.Parent==nil or time()>deadline
assert(output.Parent==nil and fuel.Value==9000,"Recycled canister did not refuel train")
assert(player:GetAttribute("RR_TutorialStage")==5,"Refueling did not advance tutorial")
result.refueling=true
return result
