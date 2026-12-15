local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("RuRails")
local Util, Config = require(Shared.Util), require(Shared.Config)
local Physics = require(script.Parent.Physics)
local Items = {}
local held, owners, cooldowns = {}, {}, {}
local initialized = false

local function reachable(player, root)
	local character = player.Character
	local origin = character and character:FindFirstChild("HumanoidRootPart")
	return Util.alive(character) and origin and root and (origin.Position - root.Position).Magnitude <= Config.Reach
end
function Items.release(player)
	local state = held[player]
	if not state then return end
	held[player] = nil; owners[state.object] = nil
	if state.object.Parent then state.object:SetAttribute("RR_CarriedBy", nil) end
	if state.humanoid and state.humanoid.Parent and state.humanoid.Health > 0 then
		state.humanoid.PlatformStand = state.platformStand
		for _, part in Util.parts(state.object) do part.CollisionGroup = "RR_Actors" end
	end
	for _, instance in state.constraints do instance:Destroy() end
	if state.root.Parent then
		local velocity = state.root.AssemblyLinearVelocity
		if velocity.Magnitude > 25 then state.root.AssemblyLinearVelocity = velocity.Unit * 25 end
		state.root.AssemblyAngularVelocity = Vector3.zero
	end
	if player.Parent then player:SetAttribute("RR_Holding", false) end
end
local function findItem(target)
	if typeof(target) ~= "Instance" or not target:IsDescendantOf(workspace) then return end
	return Util.taggedAncestor(target, Config.ItemTag)
end
local function begin(player, object)
	if owners[object] and owners[object] ~= player then return end
	if held[player] and held[player].object == object then return end
	local root = Util.root(object)
	if not reachable(player, root) or object:GetAttribute("RR_Mounted") then return end
	-- Alive enemies are carried too; the AI stops while a player holds them.
	local humanoid = object:FindFirstChildOfClass("Humanoid")
	if not humanoid then root = Physics.prepareItem(object) end
	if not root or root.Anchored or root.AssemblyMass > 1500 then return end
	for _, part in root:GetConnectedParts(true) do
		if not part:IsDescendantOf(object) and part ~= object then return end
	end
	Items.release(player)
	local attachment = Instance.new("Attachment"); attachment.Name = "RR_DragAttachment"; attachment.Parent = root
	local align = Instance.new("AlignPosition")
	align.Name = "RR_Drag"; align.Mode = Enum.PositionAlignmentMode.OneAttachment
	align.Attachment0 = attachment; align.Position = root.Position; align.ApplyAtCenterOfMass = true
	align.MaxForce = math.clamp(root.AssemblyMass * workspace.Gravity * 6, 2000, 300000)
	align.MaxVelocity = 16; align.Responsiveness = 14; align.RigidityEnabled = false; align.Parent = root
	pcall(function() root:SetNetworkOwner(nil) end)
	root.AssemblyAngularVelocity = Vector3.zero
	local platformStand = humanoid and humanoid.PlatformStand
	if humanoid and humanoid.Health > 0 then
		humanoid.PlatformStand = true
		for _, part in Util.parts(object) do part.CollisionGroup = "RR_Items" end
	end
	held[player] = { object = object, root = root, align = align, constraints = { align, attachment },
		humanoid = humanoid, platformStand = platformStand, last = os.clock(), lastMove = 0 }
	owners[object] = player
	object:SetAttribute("RR_CarriedBy", player.UserId); player:SetAttribute("RR_Holding", true)
	object:SetAttribute("RR_LastHandledBy", player.UserId)
	object:SetAttribute("RR_LastHandledAt", workspace:GetServerTimeNow())
	if Config.Recyclable[object.Name] then
		player:SetAttribute("RR_TutorialStage", math.max(3, player:GetAttribute("RR_TutorialStage") or 1))
	end
end
function Items.isHeld(object) return owners[object] ~= nil end
function Items.releaseObject(object)
	local owner = owners[object]
	if owner then Items.release(owner) end
	if object.Parent then object:SetAttribute("RR_CarriedBy", nil) end
end
local function move(player, position)
	local state = held[player]
	if not state or not Util.finiteVector(position) then return end
	if os.clock() - state.lastMove < 1 / 30 then return end
	state.lastMove = os.clock()
	if not reachable(player, state.root) then Items.release(player); return end
	local origin = player.Character.HumanoidRootPart.Position
	local delta = position - origin
	if delta.Magnitude > Config.HoldDistance + 3 then position = origin + delta.Unit * (Config.HoldDistance + 3) end
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, state.object }
	params.RespectCanCollide = true
	local ray = position - state.root.Position
	local hit = if ray.Magnitude > 0.01 then workspace:Raycast(state.root.Position, ray, params) else nil
	if hit then position = hit.Position + hit.Normal * (state.root.Size.Magnitude * 0.3 + 0.2) end
	state.align.Position = position; state.last = os.clock()
end
local function use(player, object)
	local root = Util.root(object)
	if not reachable(player, root) or (owners[object] and owners[object] ~= player) then return end
	if object:GetAttribute("RR_Consumed") then return end
	local ammoName = Config.Ammo[object.Name]
	local arm = player:FindFirstChild("Arm")
	local amount = object:FindFirstChild("Amm", true)
	if ammoName and arm and arm:FindFirstChild(ammoName) and amount then
		object:SetAttribute("RR_Consumed", true)
		arm[ammoName].Value += math.max(0, amount.Value)
	elseif object.Name == "Bag" then
		local value = object:FindFirstChild("Value", true)
		local stats = player:FindFirstChild("leaderstats")
		if not value or not stats or not stats:FindFirstChild("Cash") then return end
		object:SetAttribute("RR_Consumed", true); stats.Cash.Value += math.max(0, value.Value)
	elseif object.Name == "HatRUS" or object.Name == "HatSSSR" then
		local character = player.Character
		if character:GetAttribute(object.Name) then return end
		character:SetAttribute(object.Name, true)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		humanoid.MaxHealth += if object.Name == "HatRUS" then 50 else 100
		humanoid.Health = humanoid.MaxHealth
		object:SetAttribute("RR_Consumed", true)
	else
		local template = ReplicatedStorage.Tools:FindFirstChild(object.Name)
		if not template then begin(player, object); return end
		if not template:IsA("Tool") then return end
		object:SetAttribute("RR_Consumed", true)
		local tool = template:Clone()
		for _, name in { "Top", "Amm" } do
			local from, to = object:FindFirstChild(name, true), tool:FindFirstChild(name, true)
			if from and to and from:IsA("ValueBase") and from.ClassName == to.ClassName then to.Value = from.Value end
		end
		tool.Parent = player.Backpack
	end
	Items.releaseObject(object); object:Destroy()
	player:SetAttribute("RR_TutorialStage", math.max(2, player:GetAttribute("RR_TutorialStage") or 1))
end
local function mount(player, object)
	local root = Util.root(object)
	if not reachable(player, root) or (owners[object] and owners[object] ~= player) then return end
	if object:FindFirstChildOfClass("Humanoid") then return end
	local old = root:FindFirstChild("RR_TrainMount")
	if old then old:Destroy(); object:SetAttribute("RR_Mounted", nil); return end
	local nearest, distance = nil, 7
	for _, train in CollectionService:GetTagged(Config.TrainTag) do
		local body = train:FindFirstChild("TrainEnginecar")
		if body and body:IsA("BasePart") then
			local point = body.CFrame:PointToObjectSpace(root.Position)
			local half = body.Size / 2
			local closest = body.CFrame:PointToWorldSpace(Vector3.new(math.clamp(point.X,-half.X,half.X), math.clamp(point.Y,-half.Y,half.Y), math.clamp(point.Z,-half.Z,half.Z)))
			local d = (closest-root.Position).Magnitude
			if d < distance then distance = d; nearest = body end
		end
	end
	if not nearest then return end
	Items.release(player)
	local weld = Instance.new("WeldConstraint"); weld.Name = "RR_TrainMount"; weld.Part0 = nearest; weld.Part1 = root; weld.Parent = root
	object:SetAttribute("RR_Mounted", true)
end
function Items.dropTool(player)
	local character = player.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	if not tool or not Util.alive(character) then return end
	local template = ReplicatedStorage.Models.Tools:FindFirstChild(tool.Name)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not template or not root then return end
	local object = template:Clone()
	object:SetAttribute("RR_LastHandledBy", player.UserId)
	object:SetAttribute("RR_LastHandledAt", workspace:GetServerTimeNow())
	for _, name in { "Top", "Amm" } do
		local from, to = tool:FindFirstChild(name, true), object:FindFirstChild(name, true)
		if from and to and from.ClassName == to.ClassName then to.Value = from.Value end
	end
	object:PivotTo(root.CFrame * CFrame.new(0, 0, -4)); object.Parent = workspace
	CollectionService:AddTag(object, Config.ItemTag); Physics.prepareItem(object)
	tool:Destroy()
end
function Items.HandleAction(player, action, target, position)
	if action == "Release" then Items.release(player); return end
	if action == "Move" then move(player, position); return end
	local now = os.clock()
	if now - (cooldowns[player] or 0) < 0.12 then return end
	cooldowns[player] = now
	if action == "NextTip" then
		local stage = player:GetAttribute("RR_TutorialStage") or 1
		player:SetAttribute("RR_TutorialStage", math.min(stage + 1, 6))
		return
	end
	if action == "DropTool" then Items.dropTool(player); return end
	local object = findItem(target)
	if not object then return end
	if action == "Grab" then begin(player, object)
	elseif action == "Use" then use(player, object)
	elseif action == "Mount" then mount(player, object) end
end
function Items.Init()
	if initialized then return end
	initialized = true; Physics.Init()
	local remote = Shared:FindFirstChild("Action") or Instance.new("RemoteEvent")
	remote.Name = "Action"; remote.Parent = Shared
	remote.OnServerEvent:Connect(Items.HandleAction)
	RunService.Heartbeat:Connect(function()
		for player, state in held do
			if not state.root.Parent or not state.object:IsDescendantOf(workspace) or not reachable(player, state.root)
				or os.clock() - state.last > Config.DragTimeout then Items.release(player) end
		end
	end)
	Players.PlayerRemoving:Connect(function(player) Items.release(player); cooldowns[player] = nil end)
	local function playerAdded(player)
		player.CharacterRemoving:Connect(function() Items.release(player) end)
	end
	Players.PlayerAdded:Connect(playerAdded)
	for _, player in Players:GetPlayers() do playerAdded(player) end
end
return Items
