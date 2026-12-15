local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Shared = game.ReplicatedStorage:WaitForChild("RuRails")
local Config, Util = require(Shared.Config), require(Shared.Util)
local Items = require(script.Parent.Items)
local Train = {}
local states = setmetatable({}, { __mode = "k" })
local controls = setmetatable({}, { __mode = "k" })
local initialized = false
local MAX_SPEED = 70
local function findTrain(instance)
	while instance and instance ~= workspace do
		if instance:FindFirstChild("TrainEnginecar") and instance:FindFirstChild("Main Conveyor") then return instance end
		instance = instance.Parent
	end
end
local function weld(root, part)
	if root == part then return end
	local joint = Instance.new("WeldConstraint")
	joint.Name = "RR_TrainBody"; joint.Part0 = root; joint.Part1 = part; joint.Parent = part
	part.Anchored = false
end
local function motorFor(train, body, part, assembly)
	if not part or not part:IsA("BasePart") or part == body then return end
	local moving = {[part]=true}
	if assembly then
		for _,p in Util.parts(assembly) do
			if p.Name~="one" and p.Name~="two" and p.Name~="tre" then moving[p]=true end
		end
	end
	-- Detach only joints crossing the moving assembly boundary. Keep handles,
	-- windows and spokes together instead of leaving them on the chassis.
	for _, joint in train:GetDescendants() do
		if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
			if (moving[joint.Part0] == true) ~= (moving[joint.Part1] == true) then joint:Destroy() end
		end
	end
	for p in moving do
		p.Anchored=false;p.CanCollide=false;p.Massless=true
		if p~=part then weld(part,p) end
	end
	part.Anchored = false; part.CanCollide = false; part.Massless = true
	local motor = Instance.new("Motor6D")
	motor.Name = "RR_ControlMotor"; motor.Part0 = body; motor.Part1 = part
	motor.C0 = body.CFrame:ToObjectSpace(part.CFrame); motor.Parent = part
	return motor
end
local function stateFor(instance)
	local train = findTrain(instance)
	if not train then return end
	if states[train] then return states[train] end
	local body, root = train:FindFirstChild("TrainEnginecar"), train:FindFirstChild("Main Conveyor")
	if not body:IsA("BasePart") or not root:IsA("BasePart") then return end
	local seat = body:FindFirstChildWhichIsA("VehicleSeat", true)
	local gyro = root:FindFirstChildOfClass("BodyGyro") or Instance.new("BodyGyro")
	gyro.MaxTorque = Vector3.new(2e7, 2e7, 2e7); gyro.P = 20000; gyro.D = 1000; gyro.Parent = root
	local state = { train = train, root = root, body = body, seat = seat, speed = 0, gyro = gyro, distance = 0, gauges = {}, drivingControls={}, lightStates={} }
	states[train] = state; CollectionService:AddTag(train, Config.TrainTag)
	task.defer(function()
		if not train.Parent then return end
		if root.AssemblyRootPart ~= body.AssemblyRootPart then weld(root, body) end
		local connected = { [root] = true }
		for _, part in root:GetConnectedParts(true) do connected[part] = true end
		for _, part in Util.parts(train) do
			if not connected[part] and not part:FindFirstChild("RR_ControlMotor") then weld(root, part) end
			part.Anchored = false
		end
		pcall(function() root:SetNetworkOwner(nil) end)
	end)
	return state
end
local function sound(part, name)
	local s = part:FindFirstChild(name, true)
	if s and s:IsA("Sound") then s:Play() end
end
local function validPlayer(player, part)
	local character = player and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return Util.alive(character) and root and (root.Position-part.Position).Magnitude <= 20
end
local function lights(state, name, on)
	local grani = state.body:FindFirstChild("Grani")
	local folder = grani and grani:FindFirstChild("LIghts")
	local group = folder and folder:FindFirstChild(name)
	local groups={}
	if group then table.insert(groups,group) end
	if name=="Front" and folder then
		local cabin=folder:FindFirstChild("Industrial_Light")
		if cabin then table.insert(groups,cabin) end
	end
	for _,g in groups do
		for _, effect in g:GetDescendants() do
			if effect:IsA("Light") or effect:IsA("Beam") or effect:IsA("ParticleEmitter") then effect.Enabled = on end
			if effect:IsA("BasePart") then
				if effect.Material==Enum.Material.Neon then effect:SetAttribute("RR_LampNeon",true) end
				if effect:GetAttribute("RR_LampNeon") then effect.Material=if on then Enum.Material.Neon else Enum.Material.Glass end
			end
		end
	end
	state.lightStates[name]=on
	state.train:SetAttribute("RR_Lights"..name,on)
end
local function lightsOn(state,name)
	if state.lightStates[name]~=nil then return state.lightStates[name] end
	local grani=state.body:FindFirstChild("Grani")
	local folder=grani and grani:FindFirstChild("LIghts")
	local group=folder and folder:FindFirstChild(name)
	if group then
		for _,effect in group:GetDescendants() do
			if (effect:IsA("Light") or effect:IsA("Beam")) and effect.Enabled then return true end
		end
	end
	return false
end
function Train.BindControl(source, kind, role)
	local state = stateFor(source)
	if not state then return end
	local detector = source.Parent
	local moving, container
	if kind == "Button" then moving = detector.Parent; container = moving.Parent
	elseif kind == "Door" then
		moving = detector.Parent; container = moving.Parent
		moving=container:FindFirstChild("Loops") or container:FindFirstChild("Solo") or moving
	else
		container = detector.Parent
		moving = if kind == "Lever" then container:FindFirstChild("Block") else detector
		detector = detector:FindFirstChildOfClass("ClickDetector")
	end
	if not detector or not moving or controls[moving] then return end
	local one, two = container:FindFirstChild("one"), container:FindFirstChild("two")
	if not one or not two or not one:IsA("BasePart") or not two:IsA("BasePart") then return end
	local motor = motorFor(state.train, state.body, moving, if kind=="Button" then nil else container)
	if not motor then return end
	moving:SetAttribute("RR_ControlKind",kind)
	moving:SetAttribute("RR_ControlRole",role)
	local closed = motor.C0
	local opened = state.body.CFrame:ToObjectSpace(two.CFrame * one.CFrame:ToObjectSpace(moving.CFrame))
	if kind=="Door" then
		local a,b=one.CFrame.LookVector,two.CFrame.LookVector
		if math.abs(a.Y)>0.9 then a,b=one.CFrame.RightVector,two.CFrame.RightVector end
		local angle=math.atan2(a:Cross(b).Y,a:Dot(b))
		local hinge=CFrame.new(one.Position)
		opened=state.body.CFrame:ToObjectSpace(hinge*CFrame.Angles(0,angle,0)*hinge:Inverse()*moving.CFrame)
	end
	-- Marker positions become local offsets and stay fixed to the moving chassis.
	for _, marker in { one, two, container:FindFirstChild("tre") } do
		if marker then marker.CanCollide = false; marker.Transparency = 1; weld(state.body, marker) end
	end
	if kind=="Lever" or kind=="Toggle" then
		-- The legacy adapter kinds are reversed relative to the model names:
		-- lever.pullS slides along its markers; ruchka.Ss turns about its axle.
		local sliding = container.Parent.Name == "lever"
		local pivot = state.body.CFrame:ToObjectSpace(one.CFrame)
		table.insert(state.drivingControls,{
			motor=motor,base=closed,sliding=sliding,position=0,
			travel=state.body.CFrame:VectorToObjectSpace(two.Position-one.Position),
			pivot=pivot,offset=pivot:ToObjectSpace(closed),
		})
		controls[moving]=true
		return
	end
	local busy, toggled = false, false
	local function activate(player)
		if busy or not validPlayer(player,moving) then return end
		busy = true
		toggled = if kind=="Button" and role~="Horn" then not lightsOn(state,role) else not toggled
		sound(moving, if kind == "Door" then (toggled and "Open" or "Close") else "Lever sound")
		sound(moving, "clik")
		local target = if toggled then opened else closed
		local tween = TweenService:Create(motor, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { C0 = target })
		tween:Play()
		if kind == "Button" then
			if role == "Horn" then sound(state.body,"Sound") else lights(state,role,toggled) end
			task.delay(0.55,function()
				if motor.Parent then TweenService:Create(motor,TweenInfo.new(0.25),{C0=closed}):Play() end
			end)
		end
		task.delay(0.85,function() busy = false end)
	end
	controls[moving] = activate
	local connection
	if detector:IsA("ProximityPrompt") then connection = detector.Triggered:Connect(activate)
	elseif detector:IsA("ClickDetector") then connection = detector.MouseClick:Connect(activate) end
	if connection then moving.Destroying:Once(function() connection:Disconnect() end) end
end
function Train.ActivateControl(part,player)
	local activate=controls[part]
	if typeof(activate)=="function" then activate(player) end
end
function Train.BindGauge(source, valueName)
	local state = stateFor(source)
	local part = source.Parent
	if not state or not part:IsA("BasePart") or controls[part] then return end
	local motor = motorFor(state.train,state.body,part,part.Parent)
	if not motor then return end
	controls[part] = true
	-- Solo is the axle; the other needle parts must travel with it.
	-- Match the intake's full tank, rather than treating starting fuel as full.
	local capacity = 10000
	table.insert(state.gauges,{motor=motor, base=motor.C0, name=valueName,angle=0,capacity=math.max(1,capacity)})
end
function Train.BindFuel(sensor)
	local state = stateFor(sensor)
	if not state or controls[sensor] then return end
	controls[sensor] = true
	sensor.CanTouch = true
	-- The intake is a trigger. Its solid frame supplies the physical collision.
	sensor.CanCollide = false
	local function consume(part)
		local object = Util.taggedAncestor(part, Config.ItemTag)
		local fuel = state.body:FindFirstChild("Top")
		if not object or object.Name ~= "Сanister" or not fuel or fuel.Value >= 10000 or object:GetAttribute("RR_Consumed") then return end
		object:SetAttribute("RR_Consumed",true)
		local owner = object:GetAttribute("RR_CarriedBy") or object:GetAttribute("RR_LastHandledBy")
		Items.releaseObject(object); object:Destroy()
		fuel.Value = math.min(10000,fuel.Value+1000); sound(sensor,"Fire")
		local player = owner and game.Players:GetPlayerByUserId(owner)
		if player then player:SetAttribute("RR_TutorialStage",math.max(5,player:GetAttribute("RR_TutorialStage") or 1)) end
	end
	local touch=sensor.Touched:Connect(consume)
	task.spawn(function()
		while sensor:IsDescendantOf(workspace) do
			for _,part in workspace:GetPartsInPart(sensor) do consume(part) end
			task.wait(0.2)
		end
		touch:Disconnect()
	end)
end
function Train.Register(instance) return stateFor(instance) end
function Train.Init()
	if initialized then return end
	initialized = true
	RunService.PreSimulation:Connect(function(dt)
		for train, state in states do
			if not train:IsDescendantOf(workspace) then states[train] = nil; continue end
			local fuel = state.body:FindFirstChild("Top")
			local throttle = if state.seat and state.seat.Occupant and fuel and fuel.Value > 0 then state.seat.ThrottleFloat else 0
			if throttle > 0 then state.speed = math.min(MAX_SPEED,state.speed+30*dt)
			else state.speed = math.max(0,state.speed-(throttle < 0 and 50 or 10)*dt) end
			local root = state.root
			local velocity = -root.CFrame.RightVector * state.speed
			root.AssemblyLinearVelocity = Vector3.new(velocity.X,root.AssemblyLinearVelocity.Y,velocity.Z)
			local steering = root:FindFirstChild("PovoInt")
			local yaw = steering and math.clamp(steering.Value,-1,1)*0.18 or 0
			local _, heading = root.CFrame:ToOrientation()
			state.gyro.CFrame = CFrame.Angles(0,heading+yaw*dt,0)
			root.AssemblyAngularVelocity = Vector3.new(0,yaw,0)
			state.distance += state.speed*dt
			local gear=if state.speed<0.5 then 0 elseif state.speed<25 then 1 elseif state.speed<45 then 2 else 3
			state.train:SetAttribute("RR_Gear",gear)
			state.train:SetAttribute("RR_Throttle",throttle)
			for _,control in state.drivingControls do
				if control.motor.Parent then
					local target = if control.sliding then gear/3 else math.clamp(state.speed/MAX_SPEED,0,1)
					control.position += (target-control.position)*(1-math.exp(-10*dt))
					if control.sliding then
						control.motor.C0=control.base+control.travel*control.position
					else
						-- Interpolate the angle, not CFrames: a 340 degree sweep must
						-- not take the shortest path backwards across zero.
						control.motor.C0=control.pivot*CFrame.Angles(0,math.rad(-340)*control.position,0)*control.offset
					end
				end
			end
			if fuel then fuel.Value = math.max(0,fuel.Value-state.speed*dt/2) end
			local speedValue = state.body:FindFirstChild("Speed")
			if speedValue then speedValue.Value = math.floor(state.speed) end
			local metr = state.body:FindFirstChild("Metr")
			if metr then metr.Value = math.floor(state.distance) end
			for _, gauge in state.gauges do
				if gauge.motor.Parent then
					local ratio = math.clamp(if gauge.name == "Speed" then state.speed/MAX_SPEED else (fuel and fuel.Value or 0)/gauge.capacity,0,1)
					-- Both authored poses are minimum; fuel sweeps 80 degrees when full.
					local target = if gauge.name == "Speed" then math.rad(-300)*ratio else math.rad(-80)*ratio
					gauge.angle += (target-gauge.angle)*(1-math.exp(-8*dt))
					gauge.motor.C0 = gauge.base*CFrame.Angles(gauge.angle,0,0)
				end
			end
		end
	end)
end
return Train
