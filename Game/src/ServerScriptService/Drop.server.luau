game.Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		wait()
		player.Character:WaitForChild("Humanoid").Died:Connect(function()
			for i,v in pairs(player.Backpack:GetChildren()) do
				if v.Name ~= "Gold Knife" and v.Name ~= "Gold Shotgun" then
					local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(v.Name):Clone()
					tool.Parent = workspace
					tool:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				end
			end

			for i,v in pairs(player.Character:GetChildren()) do
				if v:IsA("Tool") and v.Name ~= "Gold Knife" and v.Name ~= "Gold Shotgun" then
					local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(v.Name):Clone()
					tool.Parent = workspace
					tool:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				elseif v.Name == "HatRUS" then
					local tol = game.ReplicatedStorage.Models.Tools.HatRUS:Clone()
					tol.Parent = workspace
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				elseif v.Name == "HatSSSR" then
					local tol = game.ReplicatedStorage.Models.Tools.HatSSSR:Clone()
					tol.Parent = workspace
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				end
			end
			
			while player.Arm.ak47.Value > 0 do
				if player.Arm.ak47.Value >= 21 then
					player.Arm.ak47.Value -= 21
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = 21
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				else
					player.Arm.ak47.Value -= player.Arm.ak47.Value
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = player.Arm.ak47.Value
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				end
			end
			while player.Arm.shotgun.Value > 0 do
				player.Arm.shotgun.Value -= 21
				local tol = game.ReplicatedStorage.Models.Tools.AmmunitionShotGun:Clone()
				tol.Parent = workspace
				tol.Folder.Amm.Value = 21
				tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)

				if player.Arm.ak47.Value >= 21 then
					player.Arm.ak47.Value -= 21
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = 21
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				else
					player.Arm.ak47.Value -= player.Arm.ak47.Value
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = player.Arm.ak47.Value
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				end
			end
			while player.Arm.gun.Value > 0 do
				player.Arm.gun.Value -= 21
				local tol = game.ReplicatedStorage.Models.Tools.AmmunitionGun:Clone()
				tol.Parent = workspace
				tol.Folder.Amm.Value = 21
				tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)

				if player.Arm.ak47.Value >= 21 then
					player.Arm.ak47.Value -= 21
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = 21
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				else
					player.Arm.ak47.Value -= player.Arm.ak47.Value
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = player.Arm.ak47.Value
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				end
			end
			while player.Arm.minigun.Value > 0 do
				player.Arm.minigun.Value -= 100
				local tol = game.ReplicatedStorage.Models.Tools.AmmunitionMiniGun:Clone()
				tol.Parent = workspace
				tol.Folder.Amm.Value = 100
				tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)

				if player.Arm.ak47.Value >= 21 then
					player.Arm.ak47.Value -= 21
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = 21
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				else
					player.Arm.ak47.Value -= player.Arm.ak47.Value
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = player.Arm.ak47.Value
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				end
			end
			while player.Arm.rocketlauncher.Value > 0 do
				player.Arm.rocketlauncher.Value -= 7
				local tol = game.ReplicatedStorage.Models.Tools.AmmunitionRocketLauncher:Clone()
				tol.Parent = workspace
				tol.Folder.Amm.Value = 7
				tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)

				if player.Arm.ak47.Value >= 21 then
					player.Arm.ak47.Value -= 21
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = 21
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				else
					player.Arm.ak47.Value -= player.Arm.ak47.Value
					local tol = game.ReplicatedStorage.Models.Tools.AmmunitionAK47:Clone()
					tol.Parent = workspace
					tol.Folder.Amm.Value = player.Arm.ak47.Value
					tol:MoveTo(player.Character:GetPrimaryPartCFrame().Position)
				end
			end
			
		end)
	end)
end)
