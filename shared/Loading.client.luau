local Players=game:GetService("Players")
local ReplicatedFirst=game:GetService("ReplicatedFirst")
local ContentProvider=game:GetService("ContentProvider")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
-- Keep the original art, layout and typography from the game's GUI template.
local gui=game.ReplicatedStorage:WaitForChild("GUI"):WaitForChild("Loading"):Clone()
gui.Name="RuRailsLoading";gui.Enabled=true;gui.ResetOnSpawn=false;gui.DisplayOrder=1000
local background=gui:WaitForChild("Frame")
local label=background:FindFirstChildWhichIsA("TextLabel",true)
label.Text="Loading..."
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
		completed+=#batch
		label.Text=string.format("Загрузка ресурсов: %d / %d",completed,total)
		task.wait()
	end
end)
player:SetAttribute("RR_LoadingFailedAssets",failed)
player:SetAttribute("RR_LoadingFetchFinished",ok)
player:SetAttribute("RR_LoadingComplete",true)
label.Text="Готово"
local fade=TweenService:Create(background,TweenInfo.new(0.25),{BackgroundTransparency=1})
label.Visible=false;fade:Play();fade.Completed:Wait();gui:Destroy()
