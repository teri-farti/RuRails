local CollectionService = game:GetService("CollectionService")
local Util = {}
function Util.parts(object)
	local result = {}
	if object:IsA("BasePart") then table.insert(result, object) end
	for _, part in object:GetDescendants() do
		if part:IsA("BasePart") then table.insert(result, part) end
	end
	return result
end
function Util.root(object)
	if object:IsA("BasePart") then return object end
	return object:FindFirstChild("HumanoidRootPart") or object:FindFirstChild("Handle", true)
		or (object:IsA("Model") and object.PrimaryPart) or object:FindFirstChildWhichIsA("BasePart", true)
end
function Util.taggedAncestor(part, tag)
	local found
	while part and part ~= workspace do
		if CollectionService:HasTag(part, tag) then found = part end
		part = part.Parent
	end
	return found
end
function Util.alive(character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid.Health > 0 and humanoid:GetState() ~= Enum.HumanoidStateType.Dead
end
function Util.finiteVector(value)
	return typeof(value) == "Vector3" and value.X == value.X and value.Y == value.Y and value.Z == value.Z
		and math.abs(value.X) < 1e7 and math.abs(value.Y) < 1e7 and math.abs(value.Z) < 1e7
end
function Util.observeTag(tag, callback)
	CollectionService:GetInstanceAddedSignal(tag):Connect(callback)
	for _, instance in CollectionService:GetTagged(tag) do callback(instance) end
end
return Util
