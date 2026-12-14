function MoveCF(Part,Pos)
	for _, child in ipairs(Part:GetDescendants()) do
		if child.ClassName == "BasePart" or child.ClassName == "Part" or child.ClassName == "UnionOperation"  or child.ClassName == "MeshPart" or child.ClassName == "WedgePart" or child.ClassName == "CornerWedgePart" or child.ClassName == "SpherePart" or child.ClassName == "CylinderPart" then
			child.CFrame = child.CFrame + Pos
		end
	end
end


script.Parent.Touched:Connect(function(hit)
	if hit.Parent.Name == "WoodenChair" or hit.Parent.Name == "Battery" or hit.Parent.Name == "Small Table" or hit.Parent.Name == "Old Table" or hit.Parent.Name == "Chair" or hit.Parent.Name == "Gramophone" then
		hit.Parent:Destroy()
		local clone = game.ReplicatedStorage.Models.Tools["Сanister"]:Clone()
		
		local pivot = clone:GetPivot() -- получаем текущий центр модели
		local target = CFrame.new(script.Parent.Parent.drop.Position)
		clone:PivotTo(target) -- перемещаем модель в точку
		
		local primary = clone.Handle
		-- включаем физику
		primary.Anchored = false

		-- вектор выброса (например, вверх и вперёд)
		local dir = script.Parent.Parent.drop.CFrame.LookVector + (script.Parent.Parent.drop.CFrame.LookVector - script.Parent.Parent.pos.CFrame.LookVector).Unit
		local force = dir * 200 -- сила броска
		clone.Parent = workspace
		script.Parent.Parent["Ore Compressor"].F1.Fire.Enabled = true
		script.Parent.Parent["Ore Compressor"].F2.Fire.Enabled = true
		
		script.Parent.Parent.drop.Fire:Play()
		-- применяем импульс
		primary:ApplyImpulse(force * 10)
		wait(1)
		script.Parent.Parent["Ore Compressor"].F1.Fire.Enabled = false
		script.Parent.Parent["Ore Compressor"].F2.Fire.Enabled = false
	end
end)