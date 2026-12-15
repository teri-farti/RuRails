local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Util = require(game.ReplicatedStorage:WaitForChild("RuRails").Util)
local states = {}
local function bind(player)
	player.CharacterAdded:Connect(function(character) states[player]={character=character, distance=0, left=true} end)
	player.CharacterRemoving:Connect(function() states[player]=nil end)
	if player.Character then states[player]={character=player.Character,distance=0,left=true} end
end
Players.PlayerAdded:Connect(bind)
Players.PlayerRemoving:Connect(function(player) states[player]=nil end)
for _, player in Players:GetPlayers() do bind(player) end
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
	elapsed+=dt; if elapsed<0.08 then return end; elapsed=0
	for _, state in states do
		local character=state.character
		local humanoid=character:FindFirstChildOfClass("Humanoid")
		local root=character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not root then continue end
		local previous=state.position; state.position=root.Position
		if not previous or not Util.alive(character) or humanoid.Sit or humanoid.FloorMaterial==Enum.Material.Air
			or humanoid:GetState()~=Enum.HumanoidStateType.Running then state.distance=0; continue end
		local foot=character:FindFirstChild(state.left and "LeftFoot" or "RightFoot")
			or character:FindFirstChild(state.left and "Left Leg" or "Right Leg")
		if not foot then continue end
		local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances={character}; params.RespectCanCollide=true
		local hit=workspace:Raycast(foot.Position+Vector3.new(0,0.2,0),Vector3.new(0,-(foot.Size.Y/2+0.6),0),params)
		if not hit or hit.Normal.Y<0.6 or Util.taggedAncestor(hit.Instance,"RR_Train") then state.distance=0; continue end
		if hit.Instance:IsA("BasePart") and not hit.Instance.Anchored then state.distance=0; continue end
		local delta=Vector3.new(root.Position.X-previous.X,0,root.Position.Z-previous.Z).Magnitude
		local velocity=root.AssemblyLinearVelocity
		if Vector3.new(velocity.X,0,velocity.Z).Magnitude<2 or delta>6 then state.distance=0; continue end
		state.distance+=delta
		if state.distance<2.8 then continue end
		state.distance=0; state.left=not state.left
		local mark=Instance.new("Part")
		mark.Name="Footprint"; mark.Size=Vector3.new(0.65,0.02,1)
		mark.Anchored=true; mark.CanCollide=false; mark.CanTouch=false; mark.CanQuery=false
		mark.Color=Color3.fromRGB(65,65,65); mark.Material=Enum.Material.SmoothPlastic
		mark.Transparency=0.6; mark.CastShadow=false
		local forward=root.CFrame.LookVector
		forward=(forward-hit.Normal*forward:Dot(hit.Normal)).Unit
		mark.CFrame=CFrame.lookAt(hit.Position+hit.Normal*0.015,hit.Position+hit.Normal*0.015+forward,hit.Normal)
		mark.Parent=workspace
		TweenService:Create(mark,TweenInfo.new(2,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,0,false,4),{Transparency=1}):Play()
		Debris:AddItem(mark,6.1)
	end
end)
