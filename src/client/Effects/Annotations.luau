--[[
	Annotations: chess-annotation pop-ups above a character (Config.Annotations):
	  !! Brilliant (teal)  ! Good (green)  ?! Dubious (yellow)  ? Mistake (orange)  ?? Blunder (red)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Vec = require(Shared.Util.Vec)

local Annotations = {}

function Annotations.show(model: Instance?, kind: string, holdSeconds: number?)
	local A = Config.Annotations
	local spec = A[kind]
	if not spec or not model then
		return
	end
	local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	if not head or not head:IsA("BasePart") then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "Annotation"
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.Size = UDim2.fromScale(A.SizeStuds, A.SizeStuds)
	bb.StudsOffsetWorldSpace = Vector3.new(1.6, 2.2, 0)
	bb.LightInfluence = 0
	local circle = Instance.new("Frame")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.Size = UDim2.fromScale(0.2, 0.2)
	circle.BackgroundColor3 = Vec.color(spec.Color)
	circle.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = circle
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = 2
	stroke.Parent = circle
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = spec.Text
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = circle
	circle.Parent = bb
	bb.Parent = head

	local hold = holdSeconds or A.PopSeconds
	TweenService:Create(circle, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(0.62, 0.62),
	}):Play()
	TweenService:Create(bb, TweenInfo.new(hold, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		StudsOffsetWorldSpace = Vector3.new(1.6, 2.2 + A.RiseStuds, 0),
	}):Play()
	task.delay(hold * 0.75, function()
		local fade = TweenInfo.new(hold * 0.25)
		TweenService:Create(circle, fade, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(label, fade, { TextTransparency = 1 }):Play()
		TweenService:Create(stroke, fade, { Transparency = 1 }):Play()
	end)
	task.delay(hold + 0.05, function()
		bb:Destroy()
	end)
end

return Annotations
