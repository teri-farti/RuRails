local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local gui=Players.LocalPlayer:WaitForChild("PlayerGui")
local action=game.ReplicatedStorage:WaitForChild("RuRails"):WaitForChild("QueueAction")
local bound=setmetatable({},{__mode="k"})
local function bind(screen)
 if bound[screen] or not screen:IsA("ScreenGui") or (screen.Name~="TpGUi" and screen.Name~="exGUi") then return end
 bound[screen]=true
 -- Appearance and layout belong to the editable StarterGui templates.
 for _,button in screen:GetDescendants() do
  if button:IsA("GuiButton") then
   button.Activated:Connect(function() action:FireServer(button.Name) end)
   local color=button.BackgroundColor3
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
gui.ChildAdded:Connect(function(screen) task.defer(bind,screen) end)
for _,screen in gui:GetChildren() do task.defer(bind,screen) end
