--!strict
--[[
	Shake: how the picture trembles. Owner: CORE_FEEL. Place and roll only, never pitch or yaw: those would turn your aim.
	Numbers: Config.Feel.Shake.
]]

local GuiService = game:GetService("GuiService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")

type Tremor = { Amplitude: number, Frequency: number, Seconds: number, At: number, Seed: number }

local Rules: any = Config.Feel.Shake
local MOST = 1.6 -- studs, whatever comes together
local OWN_IN_FIRST_PERSON = 0.5

local Shake = {}

local tremors: { Tremor } = {}
local seed = 0

function Shake.add(kind: string, studsAway: number, mine: boolean)
	local rule = Rules[kind]
	assert(rule, `no shake called {kind}`)
	local size = rule.Amplitude * Settings.get("Shake")
	if not mine then
		size *= Rules.BystanderScale * math.clamp(1 - studsAway / Rules.BystanderRadius, 0, 1)
	end
	if size < 0.005 or GuiService.ReducedMotionEnabled then
		return
	end
	seed += 17.3
	table.insert(tremors, {
		Amplitude = size,
		Frequency = rule.Frequency,
		Seconds = rule.Seconds,
		At = os.clock(),
		Seed = seed,
	})
end

-- What to put on top of the camera in this frame.
function Shake.now(firstPerson: boolean): CFrame
	if #tremors == 0 then
		return CFrame.identity
	end
	local now = os.clock()
	local x, y, roll = 0, 0, 0
	for i = #tremors, 1, -1 do
		local tremor = tremors[i]
		local u = (now - tremor.At) / tremor.Seconds
		if u >= 1 then
			table.remove(tremors, i)
			continue
		end
		local size = tremor.Amplitude * (1 - u) * (1 - u)
		local t = (now - tremor.At) * tremor.Frequency
		-- The first frame already is a full jolt; from there it is noise.
		x += size * math.cos(t * 1.7 + tremor.Seed)
		y += size * math.cos(t * 2.3)
		roll += size * math.noise(t, tremor.Seed) * 2
	end
	local size = math.sqrt(x * x + y * y)
	local scale = (if size > MOST then MOST / size else 1) * (if firstPerson then OWN_IN_FIRST_PERSON else 1)
	return CFrame.new(x * scale, y * scale, 0) * CFrame.Angles(0, 0, math.rad(roll * scale * 10 * Rules.Roll))
end

return Shake
