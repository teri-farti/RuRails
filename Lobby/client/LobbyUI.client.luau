local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local gui=Players.LocalPlayer:WaitForChild("PlayerGui")
local action=game.ReplicatedStorage:WaitForChild("RuRails"):WaitForChild("QueueAction")
local styled=setmetatable({},{__mode="k"})
local function style(screen)
 if styled[screen] or not screen:IsA("ScreenGui") or (screen.Name~="TpGUi" and screen.Name~="exGUi") then return end
 styled[screen]=true
 screen.DisplayOrder=220
 local count=screen:FindFirstChild("T",true)
 if count and count:IsA("TextLabel") then
  count.Font=Enum.Font.GothamBold;count.TextColor3=Color3.new(1,1,1)
  count.TextStrokeColor3=Color3.fromRGB(15,22,30);count.TextStrokeTransparency=0.4
 end
 -- Keep every original Position, Size, AnchorPoint and parent intact.
 for _,button in screen:GetDescendants() do
  if button:IsA("TextButton") then
   button.Activated:Connect(function() action:FireServer(button.Name) end)
   for _,effect in button:GetChildren() do
    if effect:IsA("UIGradient") or effect:IsA("UIStroke") then effect:Destroy() end
   end
   local primary=button.Name=="Start"
   local color=if primary then Color3.fromRGB(72,187,154) else Color3.fromRGB(37,49,63)
   button.BackgroundColor3=color;button.BackgroundTransparency=0
   button.BorderSizePixel=0;button.AutoButtonColor=false
   button.Font=Enum.Font.GothamMedium;button.TextScaled=true
   button.TextColor3=if primary then Color3.fromRGB(9,30,26) else Color3.fromRGB(235,241,247)
   local corner=button:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",button)
   corner.CornerRadius=UDim.new(0,10)
   local limit=button:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint",button)
   limit.MinTextSize=10;limit.MaxTextSize=18
   local padding=button:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding",button)
   padding.PaddingLeft=UDim.new(0,8);padding.PaddingRight=UDim.new(0,8)
   local links={}
   local function tint(hover)
    TweenService:Create(button,TweenInfo.new(0.14),{BackgroundColor3=if hover then color:Lerp(Color3.new(1,1,1),0.12) else color}):Play()
   end
   table.insert(links,button.MouseEnter:Connect(function() tint(true) end))
   table.insert(links,button.MouseLeave:Connect(function() tint(false) end))
   button.Destroying:Once(function() for _,link in links do link:Disconnect() end end)
  end
 end
end
gui.ChildAdded:Connect(function(screen) task.defer(style,screen) end)
for _,screen in gui:GetChildren() do task.defer(style,screen) end
