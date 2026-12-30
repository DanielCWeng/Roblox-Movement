--!strict
-- One Plus Zero, shot by shot. docs/v3/scenes/hikaru.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Hall = require("../World/Hall")
local HeroHand = require("../../../Model/HeroHand")
local Look = require("../Look")
local Marks = require("../../../Scenes/Marks")
local Pictures = require("../../../Scenes/Pictures")
local Props = require("./Props")
local Quality = require("../../../Fx/Quality")
local Rush = require("./Rush")
local Screen = require("../../../Fx/Screen")
local Shades = require("../Shades")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local MINT, AMBER, PAPER, NIGHT = Look.Mint, Look.Amber, Look.Paper, Look.Night
local SKIN = Color3.fromRGB(236, 196, 160)
local SLEEVE = Color3.fromRGB(24, 28, 38)
local DRAIN = "Scene"
local AWAY = CFrame.new(0, -60, 0)
local ALONE = CFrame.new(0, 0, -16) -- where the victim stands in the shots about them
local ALONE_FACING = ALONE * CFrame.Angles(0, math.pi, 0)

local function everyVictim(stage: Stage, pose: string, options: ClientTypes.PoseOptions?)
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			stage:Pose(index, pose, options)
		end
	end
end

-- Of several victims each sees themselves in the middle: whoever is watching takes the place of the first one.
-- Returns their number in the cast.
local function victimIn(stage: Stage, spot: CFrame): number
	local shown = 2
	for index, body in stage.Cast :: { [number]: Body } do
		if index > 2 and body.IsLocal then
			shown = index
		end
	end
	if shown > 2 then
		stage:Each(function()
			stage:Place(2, AWAY)
			stage:Place(shown, spot)
		end)
	end
	return shown
end

local PULL = 0.5 -- speed of the gesture

-- The sound of the world goes with the headphones, and the colour with it. Then he looks up.
local function headphonesOff(stage: Stage)
	stage:Pose(1, "PhonesOff", { Speed = PULL })
	stage:Sound("ScenePhones", 0.12 / PULL)
	if stage.Short then
		stage:Sound("SceneSlap", stage.Seconds - 0.02) -- the hand itself is only in the full version
	end
	stage:Rim(1, MINT, { Side = 1 })
	stage:Grade({ Contrast = 0.25, Brightness = -0.1 })
	stage:Focus(3.6, 1.6, 0.6)
	Air.motes(stage, Vector3.new(0, 4.6, -0.5), Vector3.new(6, 4, 6), { Count = 24, Size = 0.05, Color = PAPER })
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	Props.plain(own)
	Props.plainEyes(own)
	Costume.show(own.Costume.Can, false)
	Fx.tint(DRAIN, { Saturation = -0.75, Brightness = 0.02 }, 0.8)
	stage.SceneMaid:Add(function()
		Fx.tint(DRAIN, nil, 0.05)
	end)
	stage:Each(function(t)
		Props.phones(own, (t * PULL - 0.13) / 0.27) -- as in the pose
	end)
end

------------------------------------------------------------------------------------------------
-- The clock and the hand
------------------------------------------------------------------------------------------------

local CLOCK, CLOCK_AT = 3.4, CFrame.new(-0.55, 1.9, -3.2) -- how wide, and where it hangs; its faces look at the camera
local BUTTON = Vector3.new(0.85, 0.53 * CLOCK, 0) -- from its foot: the one that is up
local PRESS = 0.12 -- how far the button goes down

local function clockAndHand(stage: Stage): (Model, HeroHand.Hand)
	local clock = Props.clock(CLOCK, stage.Folder, stage.Maid)
	clock:PivotTo(stage.Origin * CLOCK_AT)
	local hand = HeroHand.new(SKIN, SLEEVE)
	hand.Model:ScaleTo(1.5)
	hand.Model.Parent = stage.Folder
	stage.Maid:Add(hand.Model)
	hand:Pose("Open", 1)
	return clock, hand
end

-- high: studs between the palm and the button.
local function handAt(stage: Stage, high: number, tip: number): CFrame
	return stage.Origin
		* CLOCK_AT
		* CFrame.new(BUTTON + Vector3.new(0, 0.28 + high, 0))
		* Build.turn(-tip, 0, 0)
		* CFrame.new(0.05, 0, 0.75)
end

-- The slap as three drawn pictures: light on night, night on paper, night on mint with the dial of the clock.
type Slap = { Ground: Color3, Hand: Color3, Clock: Color3, Marks: Color3, Rays: Color3, At: number }
local DEEP = Color3.fromRGB(16, 44, 48)
local FALLS, HITS = 0.64, 0.78 -- seconds: the hand hangs there until then, and then it doesn't
local SLAPS: { Slap } = {
	{ Ground = NIGHT, Hand = MINT, Clock = DEEP, Marks = PAPER, Rays = MINT, At = HITS },
	{ Ground = PAPER, Hand = NIGHT, Clock = MINT, Marks = NIGHT, Rays = NIGHT, At = HITS + 0.09 },
	{ Ground = MINT, Hand = NIGHT, Clock = PAPER, Marks = NIGHT, Rays = DEEP, At = HITS + 0.18 }, -- and this one stays
}

-- Draws the picture with this number over the whole view.
local function slapPictures(stage: Stage, clock: Model, hand: Model): (index: number) -> ()
	local middle = stage.Origin * CLOCK_AT * CFrame.new(BUTTON)
	local ground = Props.bar(NIGHT, stage.Folder, stage.Maid)
	ground.CFrame = AWAY
	local random = Random.new(10)
	local rays: { { Part: BasePart, At: CFrame } } = {}
	for i = 1, 44 do
		local turn = i / 44 * math.pi * 2 + random:NextNumber(-0.05, 0.05)
		local long, from = random:NextNumber(3, 9), random:NextNumber(2.1, 3.4)
		local ray = Props.bar(MINT, stage.Folder, stage.Maid)
		ray.Size = Vector3.new(random:NextNumber(0.05, 0.26), long, 0.05)
		ray.CFrame = AWAY
		rays[i] = {
			Part = ray,
			At = middle * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, 0, turn) * CFrame.new(0, from + long / 2, 0),
		}
	end
	local dial = {}
	for i = 1, 12 do
		local mark = Props.bar(AMBER, stage.Folder, stage.Maid)
		mark.Size = Vector3.new(if i % 3 == 0 then 0.5 else 0.26, 1.1, 0.05)
		mark.CFrame = AWAY
		dial[i] = mark
	end
	return function(index)
		local look = SLAPS[index]
		ground.Size, ground.CFrame = Vector3.new(90, 60, 0.1), middle * CFrame.new(0, 0, 6)
		ground.Color = look.Ground
		Props.flat(clock, look.Clock)
		Props.flat(hand, look.Hand)
		for _, name in { "Hour1", "Hour-1", "Hand1", "Hand-1", "Button1", "Button-1" } do
			local part = clock:FindFirstChild(name, true) :: BasePart?
			if part then
				part.Color = look.Marks
			end
		end
		for i, ray in rays do
			ray.Part.CFrame = ray.At
			ray.Part.Color = if i % 5 == 0 then look.Marks else look.Rays
		end
		for i, mark in dial do
			mark.CFrame = if index == 3
				then middle * CFrame.new(0, 0, 1) * CFrame.Angles(0, 0, -i * math.pi / 6) * CFrame.new(0, 3.5, 0)
				else AWAY
		end
	end
end

-- A hand as big as he is hangs over the clock, one tick, and then the only blow of this scene: from here on it is his time.
local function theSlap(stage: Stage)
	stage:Pose(1, if stage.Close then "Waits" else "HandFalls")
	stage:Swell(0.05, FALLS - 0.04)
	stage:Sound("SceneTick", FALLS - 0.02)
	stage:Blow("SceneSlap", HITS)
	if not stage.Close then
		return
	end
	stage:World("Dark")
	stage:Rim(1, MINT, { Side = -1, To = HITS })
	stage:Shake(HITS, Vector3.new(0, -0.35, 0), 0.25, 3)
	stage:Draw(FALLS, HITS - FALLS, Marks.streaks(PAPER, -90, { Count = 22, Wide = 0.025, Layer = 0 }))
	Air.motes(
		stage,
		Vector3.new(0, 4, -3),
		Vector3.new(10, 8, 8),
		{ Count = 30, Size = 0.07, Color = MINT, Glow = true }
	)
	Fx.tint(DRAIN, nil, 0)
	local clock, hand = clockAndHand(stage)
	local own = stage.Cast[1]
	if own then
		Props.plainEyes(own)
	end
	-- Something faint to stand out against.
	for i = 1, 3 do
		local glow = Build.part(
			"Cylinder",
			Vector3.new(0.1, 5 + i * 3, 5 + i * 3),
			stage.Origin * CFrame.new(1.4, 4.6, 5 + i) * Build.turn(0, 90, 0),
			Color3.fromRGB(34, 66, 70):Lerp(NIGHT, (i - 1) * 0.34),
			{ Material = Enum.Material.Neon, Anchored = true, Shadow = false }
		)
		glow.Parent = stage.Folder
		stage.Maid:Add(glow)
	end
	local draw = slapPictures(stage, clock, hand.Model)
	local lights, shown = false, 0
	stage:Each(function(t)
		if t < HITS then
			if own then
				Props.phones(own, 1)
			end
			local fallen = Props.falls((t - FALLS) / (HITS - FALLS))
			local breathes = 0.1 * math.sin(t * 6)
			hand.Model:PivotTo(handAt(stage, (1.9 + breathes) * (1 - fallen) - PRESS * fallen, 16 - 12 * fallen))
			return
		end
		stage:Place(1, AWAY)
		if shown == 0 then
			hand.Model:PivotTo(handAt(stage, -PRESS, 4))
			-- Light papers count as a flash like any other: whoever wants none keeps the dark one.
			lights = not Pictures.isCalm() and Screen.mayFlash()
		end
		local index = 1
		for i, slap in SLAPS do
			if lights and t >= slap.At - 1e-3 then
				index = i
			end
		end
		if index ~= shown then
			shown = index
			draw(index)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Inside
------------------------------------------------------------------------------------------------

-- They fall into it: away from us, over and over, smaller and smaller.
local function everyLine(stage: Stage)
	stage:World("Void")
	local shown = victimIn(stage, AWAY)
	stage:Pose(shown, "Held", { Fade = 0 })
	stage:Face(shown, "Shock")
	stage:Rim(shown, PAPER, { Side = 1, Width = 0.14 })
	local body = stage.Cast[shown]
	if body then
		local light = Instance.new("PointLight") -- nothing else down here shines on them
		light.Brightness, light.Range, light.Color, light.Shadows = 3, 12, PAPER, false
		light.Parent = body.Root
		stage.Maid:Add(light)
	end
	stage:Draw(0, stage.Seconds, Marks.lines(Color3.fromRGB(46, 122, 120), { Inner = 1.15, Wide = 0.03, Count = 42 }))
	stage:Each(function(t)
		local u = t / stage.Seconds
		stage:Place(
			shown,
			CFrame.new(0.9 - 1.2 * u, 1.8 + 0.6 * u, -4.5 - 26 * u ^ 2.6)
				* CFrame.new(0, 3, 0)
				* CFrame.Angles(math.rad(-40 - 200 * u), math.pi + 0.5 + u, 0.4 * u)
				* CFrame.new(0, -3, 0)
		)
	end)
	stage:Sound("SceneRush")
	stage:Sound("SceneWhisper", 0.1)
	if stage.Close then
		Rush.fall(stage, stage.Origin * CFrame.new(0, 4.6, 0))
	end
end

local FLAG_TICKS = 0.9 -- seconds into the hall: the dial moves, and the water with it

-- The trees grow while we move away: it has been this big all the time.
local function theHall(stage: Stage)
	everyVictim(stage, "LookUp", { Speed = 0.8 })
	stage:Sound("SceneOrgan")
	stage:Blow("SceneTick", FLAG_TICKS)
	local shown = victimIn(stage, ALONE)
	stage:Rim(shown, MINT, { Side = 1, Width = 0.09 })
	stage:Shake(FLAG_TICKS, Vector3.new(0, 0.5, 0), 0.5, 1.5)
	Air.shock(stage, 0.05, ALONE.Position + Vector3.new(0, 0.1, 0), 26, MINT, 0.8)
	Air.shock(stage, FLAG_TICKS, ALONE.Position + Vector3.new(0, 0.1, 0), 60, PAPER, 0.7)
	Air.motes(
		stage,
		Vector3.new(0, 7, -18),
		Vector3.new(44, 16, 40),
		{ Color = MINT, Glow = true, Count = 60, Size = 0.16, Wind = Vector3.new(0, 2.2, 0) }
	)
	local hall = Hall.at(stage.Origin.Position)
	if not (stage.Close and hall) then
		return
	end
	stage.SceneMaid:Add(function()
		Hall.grow(hall, 1)
	end)
	stage:Each(function(t)
		Hall.grow(hall, Props.over(0.15 + (t - 0.35) / (stage.Seconds * 0.45)))
	end)
end

-- What they could do: beginnings, none of which gets anywhere.
local TRIES = {
	{ Pose = "Escape", At = Vector3.new(3.3, 0, 0.8), From = 0.2 },
	{ Pose = "ThrowsArms", At = Vector3.new(1.2, 0, 3.4), From = 0.1 },
}
local GHOST = Color3.fromRGB(70, 150, 148)
local STREAM = 64 -- arrows into the head

-- Draws every move they could make until `t` says that it is over.
local function everyMove(stage: Stage, shown: number, over: number)
	local victim = stage.Cast[shown]
	if not victim then
		return
	end
	local feet = stage.Origin * ALONE_FACING
	local root = feet * CFrame.new(0, 3, 0)
	local shades = {}
	for i in TRIES do
		local shade = Shades.take(victim, GHOST, 1)
		stage.Maid:Add(shade.Give)
		shades[i] = shade
	end
	local head = (feet * CFrame.new(0, 5, 0)).Position
	local random = Random.new(16)
	local arrows = {}
	for i = 1, math.ceil(STREAM * Quality.limits().Detail) do
		local arrow = Look.arrow(if i % 7 == 0 then AMBER elseif i % 3 == 0 then PAPER else MINT)
		stage.Maid:Add(arrow.Give)
		-- From everywhere but from the camera.
		local turn, rise = random:NextNumber(-2.2, 2.2), random:NextNumber(-0.15, 1.1)
		local way = (feet * CFrame.Angles(0, math.pi + turn, 0) * CFrame.Angles(rise, 0, 0)).LookVector
		arrows[i] = { Arrow = arrow, Way = way, Born = random:NextNumber(-0.2, 1), Long = random:NextNumber(1.6, 3.6) }
	end
	stage:Each(function(t)
		if t >= over then
			for _, shade in shades do
				shade.Fade(1)
			end
			for _, one in arrows do
				one.Arrow.Hide()
			end
			return
		end
		for i, try in TRIES do
			-- Steps out of them, begins, stops, and begins again.
			local own = (t * 1.6 + i * 0.31) % 1
			local out = Props.smooth(own * 2.2)
			shades[i].Show(root * CFrame.new(try.At * out), try.Pose, try.From + math.min(own, 0.45) * 0.7)
			shades[i].Fade(if own < 0.2 or own > 0.74 then 1 else 0.5)
		end
		for _, one in arrows do
			local own = ((t - one.Born) * 1.9) % 1
			if t < one.Born then
				one.Arrow.Hide()
			else
				local far = 13 * (1 - own) ^ 1.4 + 1.1
				one.Arrow.Place(
					head + one.Way * (far + one.Long),
					head + one.Way * far,
					0.13 * math.min(1, own * 5, (1 - own) * 6)
				)
			end
		end
	end)
end

local FLICK_AT = 1 -- the guaranteed hit (Marks.Rule) is this tick
local FLICKS_AFTER = 38 / 60 -- in his pose
local HANGS_AT = 6.95 -- height of the clock over them

-- They could do anything, and all of it at once. He strolls in, touches a clock, and it is quiet: one move is left.
local function yourMove(stage: Stage)
	-- With the hand that is away from the camera, so that we see his face.
	stage:Pose(1, "FlicksClock", { Speed = FLICKS_AFTER / FLICK_AT, Mirror = true })
	everyVictim(stage, "Trapped", { Speed = 0.6 })
	everyVictim(stage, "Frozen", { At = FLICK_AT, Fade = 0.06 })
	local shown = victimIn(stage, ALONE_FACING)
	stage:Face(shown, "Shock")
	stage:Slow(FLICK_AT + 0.02, 0.25, 0.15)
	stage:Rim(1, MINT, { Side = -1 })
	stage:Shake(FLICK_AT, Vector3.new(0.12, 0.12, 0), 0.3, -4)
	stage:Smear(1, "LeftHand", FLICK_AT - 0.06, 0.12, MINT)
	stage:Smear(1, "RightHand", FLICK_AT - 0.06, 0.12, MINT)
	stage:Sound("SceneStep", 0.1)
	stage:Sound("SceneStep", 0.5)
	stage:Sound("SceneTicks")
	stage:Swell(0.2, FLICK_AT - 0.06) -- and all of it stops
	stage:Blow("SceneTick", FLICK_AT)
	stage:Sound("SceneBeat", FLICK_AT + 0.3)
	if not stage.Close then
		return
	end
	stage:Rim(shown, PAPER, { Side = 1 })
	everyMove(stage, shown, FLICK_AT)
	Air.motes(
		stage,
		Vector3.new(0, 5, -16),
		Vector3.new(14, 9, 10),
		{ Color = MINT, Glow = true, Count = 26, Size = 0.09 }
	)
	local timer = Props.timer(4, 1, stage.Folder, stage.Maid, Color3.fromRGB(16, 26, 34))
	local rim = Props.bar(PAPER, stage.Folder, stage.Maid)
	local at = stage.Origin * CFrame.new(0.9, HANGS_AT, -16) * CFrame.Angles(0, math.pi + 0.35, 0)
	local flicked = false
	local own = stage.Cast[1]
	if own then
		Props.plain(own)
	end
	stage:Each(function(t)
		-- He walks past them and is standing when his finger gets there.
		local walked = Props.smooth(t / (FLICK_AT - 0.12))
		stage:Place(1, CFrame.new(5.8 - 3.5 * walked, 0, -13.6 - 1.3 * walked) * Build.turn(0, 78 + 30 * walked, 0))
		local since = t - FLICK_AT
		local swing = if since > 0 then math.exp(-6 * since) * math.sin(since * 30) * 0.3 else 0
		local here = at * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, swing) * CFrame.new(0, -0.9, 0)
		local left = if since > 0 then 60 - math.ceil(since * 6) else 60
		timer.Show(here, left // 60, left % 60)
		timer.Tint(if since > 0 and since < 0.08 then MINT else PAPER)
		rim.Size = Vector3.new(3.4, 0.12, 0.3)
		rim.CFrame = here * CFrame.new(0, -0.86, 0)
		if since > 0 and not flicked then
			flicked = true
			Fx.star((at * CFrame.new(-1.7, -0.6, -0.4)).Position, 1.3, MINT)
			Fx.ring(at * CFrame.new(0, 0, 0.3), 9, 0.3, MINT)
		end
	end)
end

return {
	["Headphones off"] = headphonesOff,
	["The slap"] = theSlap,
	["Every line"] = everyLine,
	["The hall of moves"] = theHall,
	["Your move"] = yourMove,
}
