local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Config, Util = require(script.Parent.Config), require(script.Parent.Util)
local Input = {}
function Input.Start(character)
	local player = Players.LocalPlayer
	local humanoid = character:WaitForChild("Humanoid")
	local action = script.Parent:WaitForChild("Action")
	local sprintRemote = script.Parent:WaitForChild("Sprint")
	local connections, bound = {}, setmetatable({}, {__mode="k"})
	local target, held = nil, nil
	local sprintKeys, sprintButton = false, false
	local lastMove, lastRay, pressedDrag = 0, 0, false
	local highlight = Instance.new("Highlight")
	highlight.Name = "RR_ItemHighlight"
	highlight.FillTransparency = 1; highlight.OutlineColor = Color3.new(1,1,1)
	highlight.Enabled = false
	highlight.Parent = workspace
	local function connect(signal, callback) table.insert(connections,signal:Connect(callback)) end
	local function release()
		pressedDrag = false; held = nil; action:FireServer("Release")
	end
	local function runChanged() sprintRemote:FireServer(sprintKeys or sprintButton) end
	local function dispatch(name)
		if name=="NextTip" then
			local education=player.PlayerGui:FindFirstChild("Education")
			if education and education.Enabled then action:FireServer("NextTip") end
		elseif name == "E" then if held or target then action:FireServer("Use",held or target) end
		elseif name == "Z" then if held or target then action:FireServer("Mount",held or target); release() end
		elseif name == "Del" then action:FireServer("DropTool")
		elseif name == "R" then
			local tool = character:FindFirstChildOfClass("Tool")
			local reload = tool and tool:FindFirstChild("RR_Reload")
			if reload and reload:IsA("BindableEvent") then reload:Fire()
			elseif tool and tool:FindFirstChild("RemoteEvent") then tool.RemoteEvent:FireServer("rec") end
		elseif name == "Drag" then
			if pressedDrag then release()
			elseif target then held = target; pressedDrag = true; action:FireServer("Grab",target) end
		end
	end
	connect(UserInputService.InputBegan,function(input,processed)
		if processed or UserInputService:GetFocusedTextBox() then return end
		if input.KeyCode == Enum.KeyCode.LeftShift then sprintKeys = true; runChanged()
		elseif input.KeyCode == Enum.KeyCode.E then dispatch("E")
		elseif input.KeyCode == Enum.KeyCode.Z then dispatch("Z")
		elseif input.KeyCode == Enum.KeyCode.R then dispatch("R")
		elseif input.KeyCode == Enum.KeyCode.N then dispatch("NextTip")
		elseif input.KeyCode == Enum.KeyCode.Backspace then dispatch("Del")
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and target and not character:FindFirstChildOfClass("Tool") then
			held = target; pressedDrag = true; action:FireServer("Grab",target)
		end
	end)
	connect(UserInputService.InputEnded,function(input)
		-- Releases must still be processed when the pointer leaves a UI element.
		if input.KeyCode == Enum.KeyCode.LeftShift then sprintKeys = false; runChanged() end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then release() end
	end)
	connect(UserInputService.WindowFocusReleased,function()
		release(); sprintKeys = false; sprintButton = false; runChanged()
	end)
	local gui = player:WaitForChild("PlayerGui")
	local function order(screen)
		if screen.Name=="Button" and screen:IsA("ScreenGui") then screen.DisplayOrder=200 end
	end
	connect(gui.ChildAdded,order)
	for _,screen in gui:GetChildren() do order(screen) end
	local function bind(button)
		if not button:IsA("GuiButton") or bound[button] then return end
		if button:GetAttribute("RR_TutorialButton") or (button.Name=="NextTip" and button:FindFirstAncestor("Education")) then
			bound[button] = true
			connect(button.Activated,function() dispatch("NextTip") end)
			return
		end
		local panel = button:FindFirstAncestor("Button")
		if not panel then return end
		bound[button] = true
		if button.Name == "Shift" then
			connect(button.Activated,function() sprintButton = not sprintButton; runChanged() end)
		elseif button.Name == "E" or button.Name == "Z" or button.Name == "R" or button.Name == "Del" or button.Name == "Drag" then
			connect(button.Activated,function() dispatch(button.Name) end)
		end
	end
	connect(gui.DescendantAdded,bind)
	for _, descendant in gui:GetDescendants() do bind(descendant) end
	-- Provide a touch drag action even in the original UI which only has E/Z/Del.
	local panel = gui:FindFirstChild("Button")
	if panel and not panel:FindFirstChild("Drag",true) then
		local button = Instance.new("TextButton"); button.Name = "Drag"; button.Text = "Drag / Release"
		button.Size = UDim2.fromOffset(130,44); button.Position = UDim2.new(1,-150,1,-210)
		button.Visible = UserInputService.TouchEnabled; button.Parent = panel; bind(button)
	end
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	-- Invisible spawn regions and trigger hitboxes must not hide loot from E.
	params.RespectCanCollide = true
	connect(RunService.RenderStepped,function(dt)
		local camera = workspace.CurrentCamera
		if not camera or humanoid.Health <= 0 then return end
		lastRay += dt; lastMove += dt
		if lastRay >= 0.05 and not pressedDrag then
			lastRay = 0
			local mouse = UserInputService:GetMouseLocation()
			local ray = if UserInputService.TouchEnabled then camera:ViewportPointToRay(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
				else camera:ViewportPointToRay(mouse.X,mouse.Y)
			local root = character:FindFirstChild("HumanoidRootPart")
			if not root then return end
			local length = Config.Reach+(camera.CFrame.Position-root.Position).Magnitude
			local hit = workspace:Raycast(ray.Origin,ray.Direction*length,params)
			if hit and (hit.Position-root.Position).Magnitude > Config.Reach then hit=nil end
			target = hit and Util.taggedAncestor(hit.Instance,Config.ItemTag)
			highlight.Adornee = target
			highlight.Enabled = target ~= nil
		end
		if pressedDrag and held and lastMove >= 1/Config.DragRate then
			lastMove = 0
			local root=character:FindFirstChild("HumanoidRootPart")
			if root then action:FireServer("Move",held,root.Position+Vector3.new(0,1.5,0)+camera.CFrame.LookVector*Config.HoldDistance) end
		end
	end)
	connect(player:GetAttributeChangedSignal("RR_Holding"),function()
		if not player:GetAttribute("RR_Holding") then held = nil; pressedDrag = false end
	end)
	local fovTween
	connect(character:GetAttributeChangedSignal("RR_Sprinting"),function()
		if fovTween then fovTween:Cancel() end
		local camera = workspace.CurrentCamera
		if camera then
			fovTween = TweenService:Create(camera,TweenInfo.new(0.2),{FieldOfView=character:GetAttribute("RR_Sprinting") and 80 or 70})
			fovTween:Play()
		end
	end)
	local function cleanup()
		release(); sprintKeys = false; sprintButton = false; runChanged()
		for _, connection in connections do connection:Disconnect() end
		highlight:Destroy()
		if fovTween then fovTween:Cancel() end
	end
	connect(humanoid.Died,cleanup)
	connect(character.Destroying,cleanup)
end
return Input
