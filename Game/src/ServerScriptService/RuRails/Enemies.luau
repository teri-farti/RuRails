local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Shared = game.ReplicatedStorage:WaitForChild("RuRails")
local Util, Config = require(Shared.Util), require(Shared.Config)
local Physics, Items = require(script.Parent.Physics), require(script.Parent.Items)
local Enemies = {}
local active = {}
local initialized = false

local function setting(npc, name, fallback)
	local configuration = npc:FindFirstChild("Configuration")
	local value = configuration and configuration:FindFirstChild(name)
	return if value and value:IsA("ValueBase") then value.Value else fallback
end
local function clearSight(state, target)
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { state.npc }
	local hit = workspace:Raycast(state.root.Position, target.Position - state.root.Position, params)
	return not hit or hit.Instance:IsDescendantOf(target.Parent)
end
local function corpse(state)
	if not state.alive then return end
	state.alive = false; active[state.npc] = nil
	Items.releaseObject(state.npc)
	CollectionService:AddTag(state.npc, Config.CorpseTag)
	CollectionService:AddTag(state.npc, Config.ItemTag)
	state.npc:SetAttribute("IsCorpse", true)
	state.humanoid:Move(Vector3.zero)
	local animator = state.humanoid:FindFirstChildOfClass("Animator")
	if animator then for _, track in animator:GetPlayingAnimationTracks() do track:Stop(0) end end
	for _, motor in state.npc:GetDescendants() do
		if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 then
			local first, second = Instance.new("Attachment"), Instance.new("Attachment")
			first.Name = "RR_Ragdoll"; second.Name = "RR_Ragdoll"
			first.CFrame = motor.C0; second.CFrame = motor.C1
			first.Parent = motor.Part0; second.Parent = motor.Part1
			local socket = Instance.new("BallSocketConstraint")
			socket.Attachment0 = first; socket.Attachment1 = second
			socket.LimitsEnabled = true; socket.UpperAngle = 45
			socket.TwistLimitsEnabled = true; socket.TwistLowerAngle = -45; socket.TwistUpperAngle = 45
			socket.Parent = motor.Part0
			motor.Enabled = false
		end
	end
	Physics.prepareItem(state.npc, true)
	-- Keep the Humanoid (dead) and the model so dragging has a stable root.
	Debris:AddItem(state.npc, 180)
end
local function register(npc)
	if active[npc] or not npc:IsDescendantOf(workspace) then return end
	local humanoid, root = npc:FindFirstChildOfClass("Humanoid"), npc:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then return end
	humanoid.BreakJointsOnDeath = false
	Physics.actor(npc)
	CollectionService:AddTag(npc, Config.ItemTag)
	local ranged = npc.Name == "FSB" or npc.Name == "PoliceOfficer" or npc.Name == "Police Officer"
	local state = { npc = npc, humanoid = humanoid, root = root, alive = true, nextAttack = 0,
		range = setting(npc, "AttackRadius", ranged and 70 or 4), ranged = ranged,
		damage = setting(npc, "AttackDamage", npc.Name == "Gopota" and 25 or 15),
		cooldown = math.max(0.5, setting(npc, "AttackDelay", 2)) }
	active[npc] = state
	humanoid.Died:Once(function() corpse(state) end)
	npc.Destroying:Once(function() state.alive = false; active[npc] = nil; Items.releaseObject(npc) end)
	if humanoid.Health <= 0 then corpse(state) end
end
function Enemies.Register(npc)
	if npc then CollectionService:AddTag(npc, Config.EnemyTag) end
end
function Enemies.CanAttack(npc, target)
	local state=active[npc]
	return state ~= nil and state.alive and npc.Parent ~= nil and state.humanoid.Health > 0 and not Items.isHeld(npc)
		and target.Parent ~= nil and Util.alive(target.Parent)
		and (target.Position-state.root.Position).Magnitude <= state.range and clearSight(state,target)
end
function Enemies.Init()
	if initialized then return end
	initialized = true; Physics.Init()
	Util.observeTag(Config.EnemyTag, register)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.2 then return end
		elapsed = 0
		local targets = {}
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if Util.alive(character) and character:FindFirstChild("HumanoidRootPart") then table.insert(targets, character.HumanoidRootPart) end
		end
		for npc, state in active do
			if not npc.Parent or state.humanoid.Health <= 0 then corpse(state); continue end
			if Items.isHeld(npc) then continue end
			local target, nearest = nil, 100
			for _, candidate in targets do
				local distance = (candidate.Position - state.root.Position).Magnitude
				if distance < nearest then target = candidate; nearest = distance end
			end
			if not target then continue end
			if nearest > (state.ranged and 20 or 3) then state.humanoid:MoveTo(target.Position)
			else state.humanoid:MoveTo(state.root.Position) end
			if nearest <= state.range and os.clock() >= state.nextAttack and clearSight(state, target) then
				state.nextAttack = os.clock() + state.cooldown
				local animations = npc:FindFirstChild("Animations")
				local animation = animations and animations:FindFirstChild("AttackAnimation")
				local animator = state.humanoid:FindFirstChildOfClass("Animator")
				if animation and animator then
					if not state.track then state.track = animator:LoadAnimation(animation) end
					state.track:Play()
				end
				task.delay(0.15, function()
					-- Death, pickup, range and cover are checked again at the actual hit.
					if not Enemies.CanAttack(npc,target) then return end
					target.Parent:FindFirstChildOfClass("Humanoid"):TakeDamage(state.damage)
				end)
			end
		end
	end)
end
return Enemies
