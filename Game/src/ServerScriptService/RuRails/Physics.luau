local PhysicsService = game:GetService("PhysicsService")
local CollectionService = game:GetService("CollectionService")
local Shared = game.ReplicatedStorage:WaitForChild("RuRails")
local Util = require(Shared.Util)
local Config = require(Shared.Config)
local Physics = {}
local prepared = setmetatable({}, { __mode = "k" })
local actors = setmetatable({}, { __mode = "k" })
local initialized = false

function Physics.prepareItem(object, corpse)
	local root = Util.root(object)
	if not root then return end
	if not prepared[object] then
		prepared[object] = true
		-- Keep existing joints and all offsets. Never weld a ragdoll rigid.
		if not corpse then
			local connected = { [root] = true }
			for _, part in root:GetConnectedParts(true) do connected[part] = true end
			for _, part in Util.parts(object) do
				if part ~= root and not connected[part] then
					local weld = Instance.new("WeldConstraint")
					weld.Name = "RR_ItemAssembly"; weld.Part0 = root; weld.Part1 = part; weld.Parent = root
				end
			end
		end
	end
	for _, part in Util.parts(object) do
		part.Anchored = false
		part.CollisionGroup = corpse and "RR_Corpses" or "RR_Items"
		part.CanCollide = part.Transparency < 1 or part == root
		part.CanQuery = true
		if part.Name == "HumanoidRootPart" and corpse then part.CanCollide = false end
		-- Positive density, finite friction and no bounce: no mass-zero fling.
		part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.6, 0, 100, 100)
	end
	if not root.Anchored then pcall(function() root:SetNetworkOwner(nil) end) end
	return root
end

function Physics.actor(character)
	if actors[character] then return end
	actors[character] = true
	local function apply(part)
		if part:IsA("BasePart") and not CollectionService:HasTag(character, Config.CorpseTag) then
			part.CollisionGroup = "RR_Actors"
		end
	end
	for _, part in character:GetDescendants() do apply(part) end
	local connection = character.DescendantAdded:Connect(apply)
	character.Destroying:Once(function() connection:Disconnect() end)
end

function Physics.Init()
	if initialized then return end
	initialized = true
	for _, name in { "RR_Items", "RR_Actors", "RR_Corpses" } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then PhysicsService:RegisterCollisionGroup(name) end
	end
	PhysicsService:CollisionGroupSetCollidable("RR_Items", "RR_Actors", false)
	PhysicsService:CollisionGroupSetCollidable("RR_Corpses", "RR_Actors", false)
	PhysicsService:CollisionGroupSetCollidable("RR_Corpses", "RR_Corpses", false)
	for _, name in { "RR_Items", "RR_Corpses" } do
		PhysicsService:CollisionGroupSetCollidable(name, "Default", true)
		PhysicsService:CollisionGroupSetCollidable(name, "RR_Items", true)
	end
	Util.observeTag(Config.ItemTag, function(object)
		if object:IsDescendantOf(workspace) and not Util.alive(object) then
			Physics.prepareItem(object, CollectionService:HasTag(object, Config.CorpseTag))
		end
	end)
	local function discover(instance)
		if not instance.Parent or not instance:IsDescendantOf(workspace) then return end
		if instance:IsA("Humanoid") and instance.Parent:IsA("Model") then Physics.actor(instance.Parent) end
		if instance.Name == "ThisTool" or instance.Name == "ThisMebel" then
			local object = instance.Parent
			local ancestor = object.Parent
			while ancestor and ancestor ~= workspace do
				if ancestor:FindFirstChild("ThisTool") or ancestor:FindFirstChild("ThisMebel") then object = ancestor end
				ancestor = ancestor.Parent
			end
			if not object:IsA("Tool") and not object:FindFirstChildOfClass("Humanoid") then
				CollectionService:AddTag(object, Config.ItemTag)
			end
		end
	end
	workspace.DescendantAdded:Connect(discover)
	for _, instance in workspace:GetDescendants() do discover(instance) end
end
return Physics
