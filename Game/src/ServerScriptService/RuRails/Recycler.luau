local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage:WaitForChild("RuRails")
local Util, Config = require(Shared.Util), require(Shared.Config)
local Items, Physics = require(script.Parent.Items), require(script.Parent.Physics)
local Recycler = {}
local bound = setmetatable({}, { __mode = "k" })
function Recycler.Owner(object)
	local id = object:GetAttribute("RR_CarriedBy")
	if not id then
		local last = object:GetAttribute("RR_LastHandledAt") or 0
		if workspace:GetServerTimeNow() - last <= 120 then id = object:GetAttribute("RR_LastHandledBy") end
	end
	return id and Players:GetPlayerByUserId(id)
end
function Recycler.Bind(sensor)
	if bound[sensor] or not sensor:IsA("BasePart") then return end
	bound[sensor] = true
	sensor.CanTouch = true
	local function consume(part)
		local object = Util.taggedAncestor(part, Config.ItemTag)
		if not object or not Config.Recyclable[object.Name] or object:GetAttribute("RR_Consumed") then return end
		local drop = sensor.Parent:FindFirstChild("drop")
		local template = game.ReplicatedStorage.Models.Tools:FindFirstChild("Сanister")
		if not drop or not drop:IsA("BasePart") or not template then return end
		local player = Recycler.Owner(object)
		object:SetAttribute("RR_Consumed", true)
		Items.releaseObject(object); object:Destroy()
		local canister = template:Clone()
		canister:PivotTo(CFrame.new(drop.Position + Vector3.new(0,2,0)) * canister:GetPivot().Rotation)
		if player then
			canister:SetAttribute("RR_LastHandledBy", player.UserId)
			canister:SetAttribute("RR_LastHandledAt", workspace:GetServerTimeNow())
			player:SetAttribute("RR_TutorialStage", math.max(4,player:GetAttribute("RR_TutorialStage") or 1))
		end
		canister.Parent = workspace
		CollectionService:AddTag(canister, Config.ItemTag)
		local root = Physics.prepareItem(canister)
		if root then root.AssemblyLinearVelocity = Vector3.new(0, 2, 0) end
		local sound = drop:FindFirstChild("Fire")
		if sound and sound:IsA("Sound") then sound:Play() end
	end
	local touch = sensor.Touched:Connect(consume)
	-- Include existing contacts and parts moved through the intake by constraints.
	task.spawn(function()
		while sensor:IsDescendantOf(workspace) do
			for _, part in workspace:GetPartsInPart(sensor) do consume(part) end
			task.wait(0.2)
		end
		touch:Disconnect(); bound[sensor] = nil
	end)
end
return Recycler
