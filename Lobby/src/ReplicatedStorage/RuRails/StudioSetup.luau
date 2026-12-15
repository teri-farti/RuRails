-- One-time Edit-mode setup. Existing StarterGui templates are never restyled,
-- so subsequent edits made by the creator stay intact.
local Setup={}
function Setup.Apply()
	assert(not game:GetService("RunService"):IsRunning(),"Run StudioSetup in Edit mode")
	local source
	for _,model in workspace.Spawn:GetChildren() do
		if model:FindFirstChild("TpGUi") then source=model;break end
	end
	assert(source,"Lobby queue templates missing")
	local created={}
	for _,name in {"TpGUi","exGUi"} do
		if not game.StarterGui:FindFirstChild(name) then
			local screen=source[name]:Clone()
			screen.Enabled=false;screen.ResetOnSpawn=false;screen.DisplayOrder=220
			for _,button in screen:GetDescendants() do
				if button:IsA("TextButton") then
					for _,effect in button:GetChildren() do
						if effect:IsA("UIGradient") or effect:IsA("UIStroke") then effect:Destroy() end
					end
					local primary=button.Name=="Start"
					button.BackgroundColor3=if primary then Color3.fromRGB(72,187,154) else Color3.fromRGB(37,49,63)
					button.BackgroundTransparency=0;button.BorderSizePixel=0;button.AutoButtonColor=false
					button.Font=Enum.Font.GothamMedium;button.TextScaled=true
					button.TextColor3=if primary then Color3.fromRGB(9,30,26) else Color3.fromRGB(235,241,247)
					local corner=button:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",button)
					corner.CornerRadius=UDim.new(0,10)
					local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=10;limit.MaxTextSize=18;limit.Parent=button
					local padding=Instance.new("UIPadding");padding.PaddingLeft=UDim.new(0,8);padding.PaddingRight=UDim.new(0,8);padding.Parent=button
				end
			end
			local count=screen:FindFirstChild("T",true)
			if count then
				count.Font=Enum.Font.GothamBold;count.TextColor3=Color3.new(1,1,1)
				count.TextStrokeColor3=Color3.fromRGB(15,22,30);count.TextStrokeTransparency=0.4
			end
			screen.Parent=game.StarterGui;table.insert(created,name)
		end
	end
	local loader=game.ReplicatedFirst:FindFirstChild("RuRailsLoading")
	if loader then loader:Destroy() end
	local clouds=game.Lighting:FindFirstChildOfClass("Clouds")
	if clouds then clouds.Parent=workspace.Terrain end
	return created
end
return Setup
