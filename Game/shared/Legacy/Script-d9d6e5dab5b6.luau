local BuyTools = {"Battery", "FlashLight", "HatRUS", "HatSSSR", "Metal", "SprialWiring", "WoodenChair", "Сanister"}
for i = 1,5,1 do
	if math.random(1,10) <= 5 then
		local Tool = game.ReplicatedStorage.Models.BuyTools[BuyTools[math.random(1,8)]]:Clone()
		Tool.Parent = script.Parent["table" .. i]
		if Tool:FindFirstChild("Folder") then
			for _, child in ipairs(Tool.Folder:GetChildren()) do 
				if child.ClassName == "BasePart" or child.ClassName == "Part" or child.ClassName == "UnionOperation"  or child.ClassName == "MeshPart" or child.ClassName == "WedgePart" or child.ClassName == "CornerWedgePart" or child.ClassName == "SpherePart" or child.ClassName == "CylinderPart" then 
					child.Position = Vector3.new(script.Parent["table" .. i].Pos.Position.X, child.Position.Y ,script.Parent["table" .. i].Pos.Position.Z)
				end
			end
		end
		Tool.Handle.Position = Vector3.new(script.Parent["table" .. i].Pos.Position.X, Tool.Handle.Position.Y ,script.Parent["table" .. i].Pos.Position.Z)
		script.Parent["table" .. i].cennic.SurfaceGui.TextLabel.Text =  "$" .. Tool.Cash.Value 
	end
end