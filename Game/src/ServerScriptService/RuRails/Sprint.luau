local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage:WaitForChild("RuRails")
local Util = require(Shared.Util)
local Sprint = {}
local states = {}
local initialized = false
function Sprint.Init()
	if initialized then return end
	initialized = true
	local remote = Shared:FindFirstChild("Sprint") or Instance.new("RemoteEvent")
	remote.Name = "Sprint"; remote.Parent = Shared
	local function added(player)
		local function characterAdded(character)
			states[player] = {character=character, wanted=false, stamina=100, last=0}
			character:SetAttribute("RR_Stamina",100)
		end
		player.CharacterAdded:Connect(characterAdded)
		player.CharacterRemoving:Connect(function() states[player]=nil end)
		if player.Character then characterAdded(player.Character) end
	end
	Players.PlayerAdded:Connect(added)
	for _, player in Players:GetPlayers() do added(player) end
	Players.PlayerRemoving:Connect(function(player) states[player]=nil end)
	remote.OnServerEvent:Connect(function(player,wanted)
		local state = states[player]
		if state and typeof(wanted)=="boolean" and (not wanted or os.clock()-state.last > 0.08) then
			state.wanted = wanted; state.last=os.clock()
		end
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.1 then return end
		local step = math.min(elapsed,0.5); elapsed=0
		for _, state in states do
			local character = state.character
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if not humanoid or not Util.alive(character) then continue end
			local running = state.wanted and state.stamina > 0 and humanoid.MoveDirection.Magnitude > 0.1 and not humanoid.Sit
			state.stamina = math.clamp(state.stamina+(running and -20 or 12)*step,0,100)
			if state.stamina == 0 then state.wanted=false; running=false end
			local count=0
			for _, child in character:GetChildren() do if child:IsA("Tool") then count+=1 end end
			local boost = (character:GetAttribute("RR_SpeedBoostUntil") or 0) > workspace:GetServerTimeNow()
			local speed = math.max(10,(running and 26 or 16)-count+(boost and 30 or 0))
			if humanoid.WalkSpeed ~= speed then humanoid.WalkSpeed=speed end
			character:SetAttribute("RR_Stamina",math.floor(state.stamina))
			character:SetAttribute("RR_Sprinting",running)
			-- Keep original GUI value bindings working without their old competing loops.
			local legacy=character:FindFirstChild("ScriptRunZ")
			if legacy then
				local stamina=legacy:FindFirstChild("Script")
				local value=stamina and stamina:FindFirstChild("speed")
				if value then value.Value=state.stamina end
				local kg=legacy:FindFirstChild("kg"); if kg then kg.Value=count end
			end
		end
	end)
end
return Sprint
