local old=[====[local TeleportService = game:GetService("TeleportService")
local players = {}
local a = 0
local b = 0
local max = 4
local d = 0
local f = 0


-- ID места, куда телепортировать
local targetPlaceId = 73752416352560  

-- функция для телепорта всех
local function TeleportAll(playersList)
	local plrObjs = {}
	for _, name in ipairs(playersList) do
		local plr = game.Players:FindFirstChild(name)
		if plr then
			table.insert(plrObjs, plr)
		end
	end

	if #plrObjs > 0 then
		local success, err = pcall(function()
			-- телепортируем всех сразу на один сервер
			TeleportService:TeleportPartyAsync(targetPlaceId, plrObjs)
		end)

		if not success then
			warn("Teleport error:", err)
		end
	end
end

script.Parent.Touched:Connect(function(hit)
	if b < max then
		local plr = game.Players:FindFirstChild(hit.Parent.Name)
		for i = 0,max,1 do
			if plr ~= nil and players[i] == hit.Parent.Name then
				a += 1
			end
		end
		if plr ~= nil and a == 0 then
			table.insert(players, plr.Name)
			b += 1
			if b == 1 then
				hit.Parent.Humanoid.HealthChanged:Connect(function()
					if hit.Parent.Humanoid.Health == 0 then
						for i,v in ipairs(players) do
							local tp = workspace:FindFirstChild(v)
							tp.Humanoid.Health = 0
						end
						f = 1
					end
				end)
				local gui = script.Parent.Parent.TpGUi:Clone()
				gui.Parent = plr.PlayerGui
				gui["-"].MouseButton1Click:Connect(function()
					if max >= 1 and b < max - 1 then
						max -= 1
						script.Parent.Parent.plr.SurfaceGui.TextLabel.Text = b .. "/" .. max
						script.Parent.Parent.plr.b.TextLabel.Text = b .. "/" .. max
						gui.T.Text = max
					end
				end)
				gui["+"].MouseButton1Click:Connect(function()
					if game.MarketplaceService:UserOwnsGamePassAsync(plr.UserId, 1118358644) then
						if max < 50  then
							max += 1
							script.Parent.Parent.plr.SurfaceGui.TextLabel.Text = b .. "/" .. max
							script.Parent.Parent.plr.b.TextLabel.Text = b .. "/" .. max
							gui.T.Text = max
						end
					else
						if max < 4  then
							max += 1
							script.Parent.Parent.plr.SurfaceGui.TextLabel.Text = b .. "/" .. max
							script.Parent.Parent.plr.b.TextLabel.Text = b .. "/" .. max
							gui.T.Text = max
						end
					end
				end)
				gui["Exit"].MouseButton1Click:Connect(function()
					for i,v in ipairs(players) do
						local tp = workspace:FindFirstChild(v)
						tp.HumanoidRootPart.Position = Vector3.new(script.Parent.Position.X,script.Parent.Position.Y,script.Parent.Position.Z+12)
						gui:Destroy()
					end
					f = 1
				end)
				gui["Start"].MouseButton1Click:Connect(function()
					d = 1
				end)
				hit.Parent.HumanoidRootPart.CFrame = script.Parent.CFrame
				for i = 30,0,-1 do
					script.Parent.Parent.plr.SurfaceGui.TextLabel.Text = b .. "/" .. max
					script.Parent.Parent.Sec.SurfaceGui.TextLabel.Text = i
					script.Parent.Parent.plr.b.TextLabel.Text = b .. "/" .. max
					script.Parent.Parent.Sec.b.TextLabel.Text = i
					if f == 1 then
						local players = {}
						local a = 0
						local b = 0
						local max = 1
						local d = 0
						local f = 0
						script.Parent.Parent.plr.SurfaceGui.TextLabel.Text = "0/4"
						script.Parent.Parent.Sec.SurfaceGui.TextLabel.Text = "30"
						script.Parent.Parent.plr.b.TextLabel.Text = "0/4"
						script.Parent.Parent.Sec.b.TextLabel.Text = "30"
						script:Destroy() 
						return
					end
					if d == 1 then
						break
					end
					wait(1)
				end
			else
				hit.Parent.Humanoid.HealthChanged:Connect(function()
					if hit.Parent.Humanoid.Health == 0 then
						for i,v in ipairs(players) do
							local tp = workspace:FindFirstChild(v)
							tp.Humanoid.Health = 0
						end
						f = 1
					end
				end)
				local gui = script.Parent.Parent.exGUi:Clone()
				gui.Parent = plr.PlayerGui
				gui["Exit"].MouseButton1Click:Connect(function()
					for i,v in ipairs(players) do
						local tp = workspace:FindFirstChild(v)
						local plrr = game.Players:FindFirstChild(v)
						if plrr.PlayerGui:FindFirstChild("exGUi") then
							plrr.PlayerGui.exGUi:Destroy()
							tp.HumanoidRootPart.Position = Vector3.new(script.Parent.Position.X,script.Parent.Position.Y,script.Parent.Position.Z+12)
							b -= 1
							for i = #players, 1, -1 do -- идём с конца, чтобы не сбить индексы
								if players[i] == v then
									table.remove(players, i)
								end
							end
							
						end
					end
				end)
				hit.Parent.HumanoidRootPart.CFrame = script.Parent.CFrame
				for i = 30,0,-1 do
					if f == 1 then
						local players = {}
						local a = 0
						local b = 0
						local max = 4
						local d = 0
						local f = 0
						script.Parent.Parent.plr.SurfaceGui.TextLabel.Text = "0/4"
						script.Parent.Parent.Sec.SurfaceGui.TextLabel.Text = "30"
						script.Parent.Parent.plr.b.TextLabel.Text = "0/4"
						script.Parent.Parent.Sec.b.TextLabel.Text = "30"
						script:Destroy() 
						return
					end
					if d == 1 then
						break
					end
					wait(1)
				end
			end
			TeleportAll(players)
			local players = {}
			local a = 0
			local b = 0
			local max = 4
			local d = 0
			local f = 0
			script.Parent.Parent.plr.SurfaceGui.TextLabel.Text = "0/4"
			script.Parent.Parent.Sec.SurfaceGui.TextLabel.Text = "30"
			script.Parent.Parent.plr.b.TextLabel.Text = "0/4"
			script.Parent.Parent.Sec.b.TextLabel.Text = "30"	
			script:Destroy() 
		else
			a = 0
		end
	end
end)]====] local replacement=[====[require(game.ServerScriptService.RuRailsQueue).Bind(script.Parent)
]====] return {Apply=function() local n=0 for index,s in game:GetDescendants() do if s:IsA("Script") and s.Source==old then s.Source=replacement;n+=1 end if index%1500==0 then task.wait() end end return n end}
