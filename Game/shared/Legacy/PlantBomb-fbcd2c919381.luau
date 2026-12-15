bombScript = script.Parent.Bomb
Tool = script.Parent

function plant(pos)
	
   
	local vCharacter = Tool.Parent
	local vPlayer = game.Players:playerFromCharacter(vCharacter)

	local spawnPos = vCharacter.PrimaryPart.Position


	local bomb = Tool.Handle:Clone()
	bomb.CanCollide = true
	bomb.Transparency = 0
	bomb.Position = pos
	bomb.Size = Vector3.new(2,2,2)
	bomb.Name = "FuseBomb"
	bomb.Locked = true

	local spark = Instance.new("Sparkles")
	spark.Name = "Fuse"
	spark.Parent = bomb
	spark.Enabled = false


	local creator_tag = Instance.new("ObjectValue")
	creator_tag.Value = vPlayer
	creator_tag.Name = "creator"
	creator_tag.Parent = bomb

	bomb.Parent = game.Workspace
	local new_script = bombScript:clone()
	new_script.Disabled = false
	new_script.Parent = bomb

end


Tool.Enabled = true
function onActivated()

	if not Tool.Enabled then
		return
	end

	Tool.Enabled = false

	local character = Tool.Parent;
	local humanoid = character.Humanoid
	if humanoid == nil then
		print("Humanoid not found")
		return 
	end

	local targetPos = humanoid.TargetPoint

	Tool.Handle.Transparency = 1
	plant(Tool.Handle.Position)
	wait(3)
	Tool.Handle.Transparency = 0
	if Tool.Parent:FindFirstChild("ScriptRunZ") ~= nil then
		Tool.Parent.ScriptRunZ.kg -= 1
	else
		Tool.Parent.Parent.Character.ScriptRunZ.kg.Value -=  1
	end
	
	Tool:Destroy()
end


script.Parent.Activated:connect(onActivated)