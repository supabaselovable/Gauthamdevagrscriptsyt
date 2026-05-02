--// Services
local TweenService = game:GetService("TweenService")

--// Main ScreenGui
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)

--========================--
-- 🟦 SMALL LOADING SCREEN
--========================--
local LoadingFrame = Instance.new("Frame", ScreenGui)
LoadingFrame.Size = UDim2.new(0, 300, 0, 120)
LoadingFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
LoadingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
LoadingFrame.BackgroundColor3 = Color3.fromRGB(20,20,20)
LoadingFrame.BorderSizePixel = 0

Instance.new("UICorner", LoadingFrame).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", LoadingFrame)
Stroke.Thickness = 2
Stroke.Color = Color3.fromRGB(255,255,255)

local Title = Instance.new("TextLabel", LoadingFrame)
Title.Size = UDim2.new(1,0,1,0)
Title.BackgroundTransparency = 1
Title.Text = "Gautham Devagar Scripts"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.TextTransparency = 1

TweenService:Create(Title, TweenInfo.new(0.8), {
	TextTransparency = 0
}):Play()

task.wait(2)

TweenService:Create(LoadingFrame, TweenInfo.new(0.8), {
	BackgroundTransparency = 1
}):Play()

TweenService:Create(Title, TweenInfo.new(0.8), {
	TextTransparency = 1
}):Play()

task.wait(0.8)
LoadingFrame:Destroy()

--========================--
-- 🌈 MAIN GUI
--========================--

local Frame = Instance.new("Frame", ScreenGui)
local Button = Instance.new("TextButton", Frame)
local ToggleNotif = Instance.new("TextButton", Frame)
local ToggleAuto = Instance.new("TextButton", Frame)

local UIGradient = Instance.new("UIGradient", Frame)
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)

-- Frame setup (BRIGHT)
Frame.Size = UDim2.new(0, 230, 0, 180)
Frame.Position = UDim2.new(0.4, 0, 0.4, 0)
Frame.Active = true
Frame.Draggable = true
Frame.BackgroundColor3 = Color3.fromRGB(255,255,255)
Frame.BackgroundTransparency = 0.1

-- 🌈 Rainbow gradient
UIGradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255,0,0)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255,170,0)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255,255,0)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0,255,120)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0,170,255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(200,0,255))
}

task.spawn(function()
	while true do
		for i = 0, 360, 1 do
			UIGradient.Rotation = i
			task.wait(0.01)
		end
	end
end)

-- Button style
local function style(btn, text, y, sizeY)
	btn.Size = UDim2.new(0.8,0,sizeY,0)
	btn.Position = UDim2.new(0.1,0,y,0)
	btn.Text = text
	btn.TextScaled = true
	btn.BackgroundColor3 = Color3.fromRGB(20,20,20)
	btn.TextColor3 = Color3.new(1,1,1)
	Instance.new("UICorner", btn)
end

style(Button, "Claim Reward", 0.1, 0.25)
style(ToggleNotif, "Notif: ON", 0.4, 0.2)
style(ToggleAuto, "Auto: OFF", 0.65, 0.2)

-- 🔊 Sound
local ClickSound = Instance.new("Sound", Frame)
ClickSound.SoundId = "rbxassetid://140207837688369"
ClickSound.Volume = 1

-- Variables
local cooldown = false
local cooldownTime = 6
local notifications = true
local auto = false

-- Notify
local function notify(msg)
	if not notifications then return end
	pcall(function()
		game.StarterGui:SetCore("SendNotification", {
			Title = "Gautham GUI",
			Text = msg,
			Duration = 2
		})
	end)
end

-- Animation
local function animate(btn)
	local original = btn.Size
	local down = TweenService:Create(btn, TweenInfo.new(0.1), {
		Size = original - UDim2.new(0,5,0,5)
	})
	local up = TweenService:Create(btn, TweenInfo.new(0.1), {
		Size = original
	})
	down:Play()
	down.Completed:Wait()
	up:Play()
end

-- Claim function
local function claim()
	if cooldown then return end
	
	cooldown = true
	animate(Button)
	ClickSound:Play()
	
	pcall(function()
		game:GetService("ReplicatedStorage")
			:WaitForChild("Events")
			:WaitForChild("WinZone")
			:WaitForChild("ClaimReward")
			:FireServer()
	end)
	
	notify("Reward claimed!")
	
	for i = cooldownTime, 1, -1 do
		Button.Text = "Wait "..i.."s"
		task.wait(1)
	end
	
	Button.Text = "Claim Reward"
	cooldown = false
end

Button.MouseButton1Click:Connect(claim)

-- Toggle notifications
ToggleNotif.MouseButton1Click:Connect(function()
	notifications = not notifications
	ToggleNotif.Text = "Notif: "..(notifications and "ON" or "OFF")
	ClickSound:Play()
end)

-- Auto claim
ToggleAuto.MouseButton1Click:Connect(function()
	auto = not auto
	ToggleAuto.Text = "Auto: "..(auto and "ON" or "OFF")
	ClickSound:Play()
	
	if auto then
		notify("Auto Enabled")
		while auto do
			if not cooldown then
				claim()
			end
			task.wait(0.2)
		end
	else
		notify("Auto Disabled")
	end
end)
