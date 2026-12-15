local Players=game:GetService("Players")
local ReplicatedFirst=game:GetService("ReplicatedFirst")
local ContentProvider=game:GetService("ContentProvider")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="RuRailsLoading";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=1000
local background=Instance.new("Frame");background.Size=UDim2.fromScale(1,1)
background.BackgroundColor3=Color3.fromRGB(14,22,31);background.BorderSizePixel=0;background.Parent=gui
local label=Instance.new("TextLabel");label.Size=UDim2.new(1,-40,0,48)
label.AnchorPoint=Vector2.new(0.5,0.5);label.Position=UDim2.fromScale(0.5,0.48)
label.BackgroundTransparency=1;label.Font=Enum.Font.GothamMedium;label.TextSize=20
label.TextColor3=Color3.fromRGB(235,241,247);label.Text="Подключение к миру…";label.Parent=background
local track=Instance.new("Frame");track.AnchorPoint=Vector2.new(0.5,0.5)
track.Position=UDim2.fromScale(0.5,0.55);track.Size=UDim2.new(0.6,0,0,5)
track.BackgroundColor3=Color3.fromRGB(37,49,63);track.BorderSizePixel=0;track.Parent=background
local fill=Instance.new("Frame");fill.Size=UDim2.fromScale(0,1)
fill.BackgroundColor3=Color3.fromRGB(72,187,154);fill.BorderSizePixel=0;fill.Parent=track
gui.Parent=player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()
if not game:IsLoaded() then game.Loaded:Wait() end
label.Text="Подготовка мира…"
while workspace:GetAttribute("RR_WorldReady")~=true do
	workspace:GetAttributeChangedSignal("RR_WorldReady"):Wait()
end
local character=player.Character or player.CharacterAdded:Wait()
local root=character:WaitForChild("HumanoidRootPart")
character:WaitForChild("Humanoid")
local critical={character,player.PlayerGui}
local models=workspace:FindFirstChild("Models")
local terrain=models and models:FindFirstChild("Terain")
if terrain then
	table.insert(critical,terrain:WaitForChild("Start"))
	table.insert(critical,terrain:WaitForChild("Train"))
	local systems=game.ReplicatedStorage:WaitForChild("RuRails")
	systems:WaitForChild("Action");systems:WaitForChild("Sprint")
else
	table.insert(critical,workspace:WaitForChild("Spawn"))
end
if workspace.StreamingEnabled then
	label.Text="Загрузка области появления…"
	pcall(function() player:RequestStreamAroundAsync(root.Position,20) end)
end
local resources,seen={},{}
for _,container in critical do
	for index,object in container:GetDescendants() do
		if not seen[object] and (object:IsA("MeshPart") or object:IsA("SpecialMesh")
			or object:IsA("Decal") or object:IsA("Texture") or object:IsA("ImageLabel")
			or object:IsA("ImageButton") or object:IsA("SurfaceAppearance")) then
			seen[object]=true;table.insert(resources,object)
		end
		if index%1000==0 then task.wait() end
	end
end
local completed,failed=0,0
local total=#resources
label.Text="Загрузка ресурсов: 0 / "..total
-- Preload instances to preserve each dependency's content type: a mesh ID
-- passed as a raw string can be fetched as an image. Advance only after a
-- whole batch has actually resolved, including failed requests.
local ok=pcall(function()
	for first=1,total,50 do
		local batch={}
		for i=first,math.min(first+49,total) do table.insert(batch,resources[i]) end
		ContentProvider:PreloadAsync(batch,function(_,status)
			if status~=Enum.AssetFetchStatus.Success then failed+=1 end
		end)
		completed+=#batch;fill.Size=UDim2.fromScale(completed/math.max(1,total),1)
		label.Text=string.format("Загрузка ресурсов: %d / %d",completed,total)
		task.wait()
	end
end)
player:SetAttribute("RR_LoadingFailedAssets",failed)
player:SetAttribute("RR_LoadingFetchFinished",ok)
player:SetAttribute("RR_LoadingComplete",true)
label.Text="Готово";fill.Size=UDim2.fromScale(1,1)
local fade=TweenService:Create(background,TweenInfo.new(0.25),{BackgroundTransparency=1})
label.Visible=false;track.Visible=false;fade:Play();fade.Completed:Wait();gui:Destroy()
