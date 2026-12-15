local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local Physics=require(script.Parent.RuRails.Physics)
local ammo={ak47={"AmmunitionAK47",21},gun={"AmmunitionGun",21},shotgun={"AmmunitionShotGun",21},minigun={"AmmunitionMiniGun",100},rocketlauncher={"AmmunitionRocketLauncher",7}}
local function spawnDrop(name,position,value)
	local template=game.ReplicatedStorage.Models.Tools:FindFirstChild(name)
	if not template then return end
	local object=template:Clone()
	local amount=object:FindFirstChild("Amm",true)
	if value and amount then amount.Value=value end
	object:PivotTo(CFrame.new(position+Vector3.new(math.random(-3,3),2,math.random(-3,3))))
	object.Parent=workspace;CollectionService:AddTag(object,"RR_Item");Physics.prepareItem(object)
end
local function added(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid=character:WaitForChild("Humanoid")
		humanoid.Died:Once(function()
			local root=character:FindFirstChild("HumanoidRootPart")
			if not root then return end
			for _, container in {player.Backpack,character} do
				for _, tool in container:GetChildren() do
					if tool:IsA("Tool") and tool.Name~="Gold Knife" and tool.Name~="Gold Shotgun" then
						spawnDrop(tool.Name,root.Position)
						tool:Destroy()
					end
				end
			end
			local arm=player:FindFirstChild("Arm")
			if not arm then return end
			for name, entry in ammo do
				local value=arm:FindFirstChild(name)
				if value then
					local remaining=math.max(0,value.Value);value.Value=0
					while remaining>0 do
						local amount=math.min(remaining,entry[2]);remaining-=amount
						spawnDrop(entry[1],root.Position,amount)
					end
				end
			end
		end)
	end)
end
Players.PlayerAdded:Connect(added)
for _, player in Players:GetPlayers() do added(player) end
