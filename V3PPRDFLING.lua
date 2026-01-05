--====================================================
-- PPRD FLING V3 (FULLLLLL FINAL - DELTA ANDROID)
-- NO FLOAT BALL | SIZE FIX | AUTO UNSIT | WORKING FLING
--====================================================

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- VARIABLES
local TargetedPlayer
local ViewConnection, FlingConnection
local SavedCFrame
local flingSpin
local ViewOn = false
local FlingOn = false

--====================================================
-- DRAG FUNCTION (ANDROID)
--====================================================
local function Drag(gui)
	local dragging, startPos, startGuiPos
	gui.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch
		or i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			startPos = i.Position
			startGuiPos = gui.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	gui.InputChanged:Connect(function(i)
		if dragging and i.Position then
			gui.Position = UDim2.new(
				startGuiPos.X.Scale,
				startGuiPos.X.Offset + (i.Position.X - startPos.X),
				startGuiPos.Y.Scale,
				startGuiPos.Y.Offset + (i.Position.Y - startPos.Y)
			)
		end
	end)
end

--====================================================
-- GUI
--====================================================
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "PPRD_FLING_V3"

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,495,0,405) -- DIKECILIN DIKIT
main.Position = UDim2.new(0.15,0,0.15,0)
main.BackgroundColor3 = Color3.fromRGB(255,255,255)
main.Active = true
Drag(main)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1,0,0,38)
title.Text = "PPRD FLING V3 - FULLLLLL"
title.TextScaled = true
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(0,0,0)

--====================================================
-- TARGET INPUT
--====================================================
local inputBox = Instance.new("TextBox", main)
inputBox.PlaceholderText = "Username target..."
inputBox.Position = UDim2.new(0,10,0,45)
inputBox.Size = UDim2.new(0,280,0,32)

local setBtn = Instance.new("TextButton", main)
setBtn.Text = "SET"
setBtn.Position = UDim2.new(0,300,0,45)
setBtn.Size = UDim2.new(0,180,0,32)
setBtn.BackgroundColor3 = Color3.fromRGB(255,0,0)

setBtn.MouseButton1Click:Connect(function()
	for _,p in pairs(Players:GetPlayers()) do
		if p.Name:lower():find(inputBox.Text:lower()) then
			TargetedPlayer = p
			break
		end
	end
end)

--====================================================
-- BUTTON MAKER
--====================================================
local function Btn(text,y)
	local b = Instance.new("TextButton", main)
	b.Text = text
	b.Position = UDim2.new(0,260,0,y)
	b.Size = UDim2.new(0,220,0,38)
	b.BackgroundColor3 = Color3.fromRGB(255,0,0)
	return b
end

local viewBtn  = Btn("VIEW TARGET",95)
local tpBtn    = Btn("TELEPORT",140)
local flingBtn = Btn("FLING",185)
local stopBtn  = Btn("STOP / RESET",230)

--====================================================
-- VIEW TARGET
--====================================================
viewBtn.MouseButton1Click:Connect(function()
	if not TargetedPlayer or not TargetedPlayer.Character then return end
	ViewOn = not ViewOn

	if ViewOn then
		ViewConnection = RunService.RenderStepped:Connect(function()
			Camera.CameraSubject =
				TargetedPlayer.Character:FindFirstChildOfClass("Humanoid")
		end)
	else
		if ViewConnection then ViewConnection:Disconnect() end
		Camera.CameraSubject =
			LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	end
end)

--====================================================
-- TELEPORT
--====================================================
tpBtn.MouseButton1Click:Connect(function()
	if TargetedPlayer and TargetedPlayer.Character then
		LocalPlayer.Character.HumanoidRootPart.CFrame =
			TargetedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
	end
end)

--====================================================
-- FLING (BODYANGULAR + AUTO UNSIT)
--====================================================
flingBtn.MouseButton1Click:Connect(function()
	if not TargetedPlayer then return end
	if not LocalPlayer.Character or not TargetedPlayer.Character then return end

	FlingOn = not FlingOn

	local char = LocalPlayer.Character
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	local targetHum = TargetedPlayer.Character:FindFirstChildOfClass("Humanoid")
	local targetHRP = TargetedPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hum or not targetHRP then return end

	if FlingOn then
		SavedCFrame = hrp.CFrame

		-- AUTO UNSIT TARGET
		if targetHum and targetHum.Sit then
			targetHum.Sit = false
		end

		hum:ChangeState(Enum.HumanoidStateType.Physics)

		if flingSpin then flingSpin:Destroy() end
		flingSpin = Instance.new("BodyAngularVelocity")
		flingSpin.AngularVelocity = Vector3.new(0,500000,0)
		flingSpin.MaxTorque = Vector3.new(9e9,9e9,9e9)
		flingSpin.P = 100000
		flingSpin.Parent = hrp

		FlingConnection = RunService.Stepped:Connect(function()
			hrp.CFrame = targetHRP.CFrame * CFrame.new(0,0,-1.5)
		end)
	else
		if FlingConnection then FlingConnection:Disconnect() end
		if flingSpin then flingSpin:Destroy() flingSpin=nil end
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		hrp.CFrame = SavedCFrame
	end
end)

--====================================================
-- STOP
--====================================================
stopBtn.MouseButton1Click:Connect(function()
	if ViewConnection then ViewConnection:Disconnect() end
	if FlingConnection then FlingConnection:Disconnect() end
	if flingSpin then flingSpin:Destroy() flingSpin=nil end
	ViewOn=false
	FlingOn=false
	Camera.CameraSubject =
		LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
end)
