local Shared=game.ReplicatedStorage:WaitForChild("RuRails")
local Config,Bounds=require(Shared.Config),require(Shared.Bounds)
local Placement={}
local cache=setmetatable({},{__mode="k"})
local random=Random.new()
function Placement.box(cframe,size)
	return {x=cframe.X,z=cframe.Z,hx=size.X/2,hz=size.Z/2,
		ax=cframe.RightVector.X,az=cframe.RightVector.Z,bx=cframe.LookVector.X,bz=cframe.LookVector.Z}
end
function Placement.zones(terrain)
	if cache[terrain] then return cache[terrain] end
	local data={rails={},occupied={}}
	for _, object in terrain:GetDescendants() do
		if object.Name=="Rails" and object:IsA("Model") and not object:FindFirstAncestor("Rails") then
			local cf,size=object:GetBoundingBox()
			table.insert(data.rails,Placement.box(cf,size))
		end
	end
	cache[terrain]=data
	return data
end
local function sample(region)
	if not region then return end
	local pairsList={}
	for _, pair in {{"Part1","Part2"},{"Part3","Part4"}} do
		local a,b=region:FindFirstChild(pair[1]),region:FindFirstChild(pair[2])
		if a and b and a:IsA("BasePart") and b:IsA("BasePart") then table.insert(pairsList,{a,b}) end
	end
	if #pairsList==0 then return end
	local pair=pairsList[random:NextInteger(1,#pairsList)]
	local a,b=pair[1].Position,pair[2].Position
	return random:NextNumber(math.min(a.X,b.X),math.max(a.X,b.X)),random:NextNumber(math.min(a.Z,b.Z),math.max(a.Z,b.Z))
end
local trackside = { Town=true, GasStation=true, Road=true, Barier=true, ["Electrical Lines"]=true, UtilityPole2=true }
function Placement.target(pivot,x,z,yaw)
	-- Asset pivots can have roll/pitch. Preserve their authored orientation.
	return CFrame.new(x,pivot.Y,z)*CFrame.Angles(0,yaw,0)*pivot.Rotation
end
function Placement.try(model,region,terrain)
	local data=Placement.zones(terrain)
	local pivot=model:GetPivot()
	local bounds,size=model:GetBoundingBox()
	local relative=pivot:ToObjectSpace(bounds)
	for _=1,Config.PlacementAttempts do
		local x,z=sample(region)
		if not x then return false end
		local integrated = trackside[model.Name] == true
		-- These assets include the train passage. Match the original X-only
		-- translation, keeping their authored Z offset and rotation.
		local target = if integrated then pivot + Vector3.new(x,0,0)
			else Placement.target(pivot,x,z,random:NextNumber(-math.pi,math.pi))
		local box=Placement.box(target*relative,size)
		local blocked=false
		if not integrated then
			for _, rail in data.rails do
				if Bounds.overlap(box,rail,Config.RailClearance) then blocked=true; break end
			end
		end
		if not blocked then
			for _, other in cache do
				for _, occupied in other.occupied do
					if Bounds.overlap(box,occupied,3) then blocked=true; break end
				end
				if blocked then break end
			end
		end
		if not blocked then
			model:PivotTo(target); table.insert(data.occupied,box)
			return true
		end
	end
	-- No unvalidated fallback position after exhausting retries.
	return false
end
return Placement
