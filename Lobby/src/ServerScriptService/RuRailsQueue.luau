local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local TeleportService=game:GetService("TeleportService")
local MarketplaceService=game:GetService("MarketplaceService")
local Queue={}
local membership,delays,requests,passCache={},{},{},{}
local bound=setmetatable({},{__mode="k"})
local remote
local function clearGui(player)
	local gui=player:FindFirstChildOfClass("PlayerGui")
	if gui then for _,name in {"TpGUi","exGUi"} do local old=gui:FindFirstChild(name);if old then old:Destroy() end end end
end
local function show(q,player)
	clearGui(player)
	local name=if player==q.owner then "TpGUi" else "exGUi"
	local template=game.StarterGui:FindFirstChild(name) or q.model:FindFirstChild(name)
	if not template then return end
	local gui=template:Clone();gui.ResetOnSpawn=false;gui.Enabled=true
	local count=gui:FindFirstChild("T");if count then count.Text=tostring(q.capacity) end
	gui.Parent=player:WaitForChild("PlayerGui")
end
local function update(q)
	for _,name in {"plr","Sec"} do
		local group=q.model:FindFirstChild(name)
		if group then for _,text in group:GetDescendants() do
			if text:IsA("TextLabel") then text.Text=if name=="plr" then #q.members.."/"..q.capacity else tostring(q.time) end
		end end
	end
	for _,p in q.members do
		local gui=p.PlayerGui:FindFirstChild("TpGUi")
		if gui and gui:FindFirstChild("T") then gui.T.Text=tostring(q.capacity) end
	end
end
local function leave(player,move)
	local q=membership[player];if not q then return end
	membership[player]=nil;delays[player]=os.clock()+1.5
	clearGui(player)
	local index=table.find(q.members,player);if index then table.remove(q.members,index) end
	if move and player.Character then player.Character:PivotTo(q.sensor.CFrame*CFrame.new(0,3,math.max(12,q.sensor.Size.Z/2+8))) end
	if #q.members==0 then
		q.owner=nil;q.token+=1;q.running=false;q.busy=false;q.time=30;q.capacity=4
	elseif q.owner==player then q.owner=q.members[1];show(q,q.owner) end
	update(q)
end
local function depart(q)
	if q.busy or #q.members==0 then return end
	q.running=false;q.token+=1;q.time=0;update(q)
	-- Studio players have no live teleport session. Keep the queue usable and
	-- expose a status instead of sending a request that always errors.
	if RunService:IsStudio() then
		for _,p in q.members do p:SetAttribute("RR_QueueStatus","StudioPreview") end
		return
	end
	q.busy=true
	local options=Instance.new("TeleportOptions");options.ShouldReserveServer=true
	local ok=pcall(function() TeleportService:TeleportAsync(73752416352560,table.clone(q.members),options) end)
	if not ok then
		q.busy=false
		for _,p in q.members do p:SetAttribute("RR_QueueStatus","Retry") end
	end
end
local function countdown(q)
	if q.running then return end
	q.running=true;q.token+=1
	local token=q.token
	task.spawn(function()
		for second=30,1,-1 do
			if token~=q.token or #q.members==0 then return end
			q.time=second;update(q);task.wait(1)
		end
		if token==q.token then depart(q) end
	end)
end
function Queue.Init()
	if remote then return end
	local shared=ReplicatedStorage:WaitForChild("RuRails")
	remote=shared:FindFirstChild("QueueAction") or Instance.new("RemoteEvent")
	remote.Name="QueueAction";remote.Parent=shared
	remote.OnServerEvent:Connect(function(player,action)
		local q=membership[player]
		if not q or q.busy or type(action)~="string" then return end
		local now=os.clock();if now-(requests[player] or 0)<0.15 then return end;requests[player]=now
		if action=="Exit" then leave(player,true);return end
		if player~=q.owner then return end
		if action=="Start" then depart(q)
		elseif action=="-" then q.capacity=math.max(#q.members,1,q.capacity-1);update(q)
		elseif action=="+" then
			if passCache[player]==nil then
				local ok,value=pcall(function() return MarketplaceService:UserOwnsGamePassAsync(player.UserId,1118358644) end)
				passCache[player]=ok and value or false
			end
			-- The owner may have left while the pass lookup yielded.
			if membership[player]~=q or q.owner~=player then return end
			q.capacity=math.min(passCache[player] and 50 or 4,q.capacity+1);update(q)
		end
	end)
	local function added(player) player.CharacterRemoving:Connect(function() leave(player,false) end) end
	Players.PlayerAdded:Connect(added);for _,p in Players:GetPlayers() do added(p) end
	Players.PlayerRemoving:Connect(function(player)
		leave(player,false);delays[player]=nil;requests[player]=nil;passCache[player]=nil
	end)
	TeleportService.TeleportInitFailed:Connect(function(player)
		local q=membership[player];if q then q.busy=false;player:SetAttribute("RR_QueueStatus","Retry") end
	end)
end
function Queue.Bind(sensor)
	if not sensor:IsA("BasePart") or bound[sensor] then return end
	Queue.Init()
	local q={sensor=sensor,model=sensor.Parent,members={},capacity=4,time=30,token=0,running=false,busy=false}
	bound[sensor]=q;update(q)
	local function join(hit)
		local character=hit:FindFirstAncestorOfClass("Model")
		local player=character and Players:GetPlayerFromCharacter(character)
		local h=character and character:FindFirstChildOfClass("Humanoid")
		if not player or not h or h.Health<=0 or membership[player] or q.busy or #q.members>=q.capacity
			or os.clock()<(delays[player] or 0) then return end
		membership[player]=q;table.insert(q.members,player)
		q.owner=q.owner or player
		player:SetAttribute("RR_QueueStatus",nil)
		character:PivotTo(sensor.CFrame*CFrame.new(0,3,0))
		show(q,player);update(q)
		if not q.running then countdown(q) end
	end
	sensor.Touched:Connect(join)
	-- Union platforms may have an empty collision volume at their centre;
	-- joining is based on the visible queue area, not only a physics contact.
	task.spawn(function()
		while sensor:IsDescendantOf(workspace) do
			local half=sensor.Size/2
			for _,player in Players:GetPlayers() do
				local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local p=sensor.CFrame:PointToObjectSpace(root.Position)
					if math.abs(p.X)<=half.X and math.abs(p.Z)<=half.Z and math.abs(p.Y)<=half.Y+6 then join(root) end
				end
			end
			task.wait(0.2)
		end
	end)
end
return Queue
