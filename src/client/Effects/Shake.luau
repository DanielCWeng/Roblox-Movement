--[[
	Shake: screen shake in three tiers (Config.Shake: Light for M1s, Medium for skills, Heavy for the domain).
	Applied on top of whatever the camera is doing, so it works during cutscenes too.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local Shake = {}

local active: { { amp: number, freq: number, t0: number, dur: number, seed: number } } = {}

function Shake.add(tier: string, scale: number?)
	local s = Config.Shake[tier]
	if not s then
		return
	end
	table.insert(active, {
		amp = s.Amplitude * (scale or 1),
		freq = s.Frequency,
		t0 = os.clock(),
		dur = s.Seconds,
		seed = math.random() * 100,
	})
end

local function step()
	if #active == 0 then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local now = os.clock()
	local x, y, r = 0, 0, 0
	for i = #active, 1, -1 do
		local s = active[i]
		local t = now - s.t0
		if t >= s.dur then
			table.remove(active, i)
		else
			local decay = 1 - t / s.dur
			local a = s.amp * decay * decay
			x += math.noise(s.seed, t * s.freq) * a
			y += math.noise(s.seed + 31, t * s.freq) * a
			r += math.noise(s.seed + 67, t * s.freq) * a * 0.03
		end
	end
	cam.CFrame = cam.CFrame * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, r)
end

function Shake.init()
	RunService:BindToRenderStep("ChessShake", Enum.RenderPriority.Camera.Value + 2, step)
end

return Shake
