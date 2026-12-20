local tweenService = game:GetService("TweenService")
local coreGui = game:GetService("CoreGui")

getgenv().key_system = false
getgenv().valid_key = true

local rawmetatable = getrawmetatable(game)
local namecall = rawmetatable.__namecall

setreadonly(rawmetatable, false)
rawmetatable.__namecall = newcclosure(function(p2, ...)
  if getnamecallmethod() == "UserOwnsGamePassAsync" then
    return true
  end

  return namecall(p2, ...)
end)
setreadonly(rawmetatable, true)

local javierBYPASS = Instance.new("ScreenGui")
local mainFrame = Instance.new("Frame")
local textLabel = Instance.new("TextLabel")
local uiCorner = Instance.new("UICorner")

javierBYPASS.Name = "JAVIER_BYPASS"
javierBYPASS.Parent = coreGui
javierBYPASS.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

mainFrame.Name = "MainFrame"
mainFrame.Parent = javierBYPASS
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.Position = UDim2.new(0.5, -125, 0.4, 0)
mainFrame.Size = UDim2.new(0, 250, 0, 60)
mainFrame.BackgroundTransparency = 1

uiCorner.Parent = mainFrame

textLabel.Parent = mainFrame
textLabel.BackgroundTransparency = 1
textLabel.Size = UDim2.new(1, 0, 1, 0)
textLabel.Font = Enum.Font.GothamBold
textLabel.Text = "MADE BY JAVIER"
textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
textLabel.TextSize = 18
textLabel.TextTransparency = 1

tweenService:Create(mainFrame, TweenInfo.new(1), { BackgroundTransparency = 0.2 }):Play()
tweenService:Create(textLabel, TweenInfo.new(1), { TextTransparency = 0 }):Play()

task.delay(4, function()
  tweenService:Create(mainFrame, TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()
  tweenService:Create(textLabel, TweenInfo.new(1), { TextTransparency = 1 }):Play()

  task.wait(1.1)
  javierBYPASS:Destroy()
end)

warn("ENJOOOY")
loadstring(
  game:HttpGet("https://raw.githubusercontent.com/tienkhanh11/spicy/refs/heads/main/GhostHub.lua")
)()
