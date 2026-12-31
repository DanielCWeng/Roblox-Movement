--!strict
-- Fischer's emotes: the pose, the furniture and the sound by the emote's id. The poses are in Poses/Gestures.

local Case = require("./Case")
local Chair = require("./Chair")
local ClientTypes = require("../../ClientTypes")
local Furniture = require("./Furniture")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Pool = require("../../Fx/Pool")
local SitsDown = require("./SitsDown")
local Sounds = require("../../Sound/Sounds")

type Cue = ClientTypes.Cue

local ALWAYS = 60 * 60 * 5 -- frames: until somebody ends it

local function effects(): Instance
	return workspace:FindFirstChild("Effects") :: Instance
end

local function floorOf(cue: Cue): CFrame
	return CFrame.lookAlong(Hands.feet(cue.Body), Look.flat(cue.At.LookVector))
end

local function sound(name: string, at: Vector3, volume: number?)
	Sounds.play(name, at, { Character = "Fischer", Volume = volume })
end

-- Runs each of these once when its frame has come. Frames count on in a loop of `loop`.
local function once(times: { number }, act: (index: number) -> ()): (frame: number) -> ()
	local next = 1
	return function(frame)
		while times[next] and frame >= times[next] do
			act(next)
			next += 1
		end
	end
end

-- The Good Chair: it turns with his hips.
local function chairSpin(cue: Cue)
	local body = cue.Body
	Case.empty(body, cue.Maid)
	local floor = floorOf(cue)
	local chair = Chair.new(effects(), cue.Maid)
	local turns = 0
	cue.Maid:Add(Hands.draw(body, ALWAYS, function(frame)
		local hips = Look.flat(Hands.limb(body, "LowerTorso").CFrame.LookVector)
		local own = floor:VectorToObjectSpace(hips)
		chair.Place(floor * CFrame.new(0, -3.4 * (1 - Look.smooth(frame / 9)), 0), math.atan2(-own.X, -own.Z))
		if frame > turns * 36 + 18 then
			turns += 1
			sound("ChairTurns", floor.Position)
		end
	end))
	cue:Wait(ALWAYS)
end

-- Move the Cameras: three of them, and every time he pushes the air they stand farther away.
local PUSHES = { 18, 53, 89 }
local WAYS = { 2.2, 5, 9 } -- studs they have gone after each
local function moveCameras(cue: Cue)
	Case.empty(cue.Body, cue.Maid, true)
	local floor = floorOf(cue)
	local cameras = {}
	for i = -1, 1 do
		local model = Furniture.camera(effects())
		cue.Maid:Add(model)
		table.insert(cameras, { Model = model, Turn = CFrame.Angles(0, math.rad(-24 * i), 0) })
	end
	local heard = once(PUSHES, function()
		sound("CameraMoves", (floor * CFrame.new(0, 0, -6)).Position)
	end)
	cue.Maid:Add(Hands.draw(cue.Body, 150, function(frame)
		heard(frame)
		local gone, before = 0, 0
		for i, from in PUSHES do
			gone += (WAYS[i] - before) * Look.smooth(Look.share(frame, from, from + 14))
			before = WAYS[i]
		end
		local up = Look.smooth(frame / 8) - Look.smooth(Look.share(frame, 136, 149))
		for i, camera in cameras do
			local late = math.sin(math.clamp(frame - i * 2, 0, 200) * 0.7) * 0.03
			camera.Model:PivotTo(
				floor * camera.Turn * CFrame.new(0, -6 * (1 - up), -5.6 - gone) * CFrame.Angles(late, math.pi, 0)
			)
		end
	end))
	cue:Wait(150)
end

-- Three Glasses, in a row.
local function orangeJuice(cue: Cue)
	local body = cue.Body
	Case.empty(body, cue.Maid)
	local floor = floorOf(cue)
	local side = Furniture.table(effects(), 2.5, 2.3)
	cue.Maid:Add(side)
	local glasses = {}
	for i = 1, 3 do
		local glass = Furniture.glass(effects())
		cue.Maid:Add(glass.Remove)
		glasses[i] = glass
	end
	local heard = once({ 25, 58, 71, 104, 117, 150 }, function()
		sound("Glass", floor.Position + Vector3.new(0, 3, 0))
	end)
	cue.Maid:Add(Hands.draw(body, 190, function(frame)
		heard(frame)
		local up = Look.smooth(frame / 8) - Look.smooth(Look.share(frame, 178, 189))
		local middle = floor * CFrame.new(2.35, -3.6 * (1 - up), -1.0)
		side:PivotTo(middle)
		local hand = Hands.limb(body, "RightHand").CFrame
		for i, glass in glasses do
			local takes = 12 + (i - 1) * 46
			local puts = if i < 3 then takes + 44 else 150
			local place = middle * CFrame.Angles(0, i / 3 * math.pi * 2, 0) * CFrame.new(0, 2.5, -0.62)
			local full = 1 - Look.share(frame, takes + 14, takes + 28)
			if frame >= takes and frame < puts then
				-- It tips with his head, not with his wrist.
				local tip = math.rad(74) * Look.smooth(Look.share(frame, takes + 8, takes + 20))
				tip *= 1 - Look.smooth(Look.share(frame, takes + 29, takes + 38))
				glass.Place(
					CFrame.new(hand.Position) * floor.Rotation * CFrame.Angles(tip, 0, 0) * CFrame.new(0, -0.45, -0.42),
					full
				)
			else
				glass.Place(if up < 0.02 then Pool.Away else place, full)
			end
		end
	end))
	cue:Wait(190)
end

-- Too Bright: he looks at a lamp, and it goes out.
local LAMPS = {
	{ At = Vector3.new(-4.2, 0, -3.6), Off = 50 },
	{ At = Vector3.new(4.2, 0, -3.6), Off = 98 },
	{ At = Vector3.new(0, 0, -3), Off = 158 },
}
local function checkLights(cue: Cue)
	Case.empty(cue.Body, cue.Maid, true)
	local floor = floorOf(cue)
	local lamps = {}
	for i, one in LAMPS do
		lamps[i] = Furniture.hangingLamp(effects(), 3, 1.9)
		cue.Maid:Add(lamps[i])
	end
	local heard = once({ LAMPS[1].Off, LAMPS[2].Off, LAMPS[3].Off }, function(i)
		Furniture.switch(lamps[i], "Bulb", false)
		sound("LampOff", (floor * CFrame.new(LAMPS[i].At)).Position)
	end)
	cue.Maid:Add(Hands.draw(cue.Body, 200, function(frame)
		heard(frame)
		local down = Look.smooth(frame / 12) - Look.smooth(Look.share(frame, 184, 199))
		for i, one in LAMPS do
			local swing = math.sin(frame * 0.09 + i * 2) * 0.05
			lamps[i]:PivotTo(
				floor * CFrame.new(one.At + Vector3.new(0, 11.4 + 9 * (1 - down), 0)) * CFrame.Angles(swing, 0, swing)
			)
		end
	end))
	cue:Wait(200)
end

-- After a win: hands free for a handshake that nobody takes. The latches click on frame 66.
local function win(cue: Cue)
	local body = cue.Body
	Case.empty(body, cue.Maid, true)
	cue.Maid:Add(Case.open(body, 2, 66))
	cue:Wait(66)
	sound("Latch", Hands.at(body, "Left"))
	cue:Wait(34)
	sound("LampOff", body.Root.Position)
end

return {
	Blackboard = SitsDown.Blackboard,
	Lose = SitsDown.Lose, -- after the last round of a duel, by whoever has lost it
	Portrait = SitsDown.Portrait, -- now and then in the character select
	ChairSpin = { Pose = "ChairSpin", Loop = true, Effect = chairSpin },
	MoveCameras = { Pose = "MoveCameras", Effect = moveCameras },
	OrangeJuice = { Pose = "OrangeJuice", Effect = orangeJuice },
	CheckLights = { Pose = "CheckLights", Effect = checkLights },
	Win = { Pose = "Win", Effect = win }, -- played by whoever shows the winner
} :: ClientTypes.Emotes
