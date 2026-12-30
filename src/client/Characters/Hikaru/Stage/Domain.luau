--!strict
-- One Plus Zero, shot by shot. docs/v3/scenes/hikaru.md

local Bystanders = require("../../../Scenes/Bystanders")
local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Eye = require("./Eye")
local Fx = require("../../../Fx/Fx")
local Hall = require("../World/Hall")
local HeroHand = require("../../../Model/HeroHand")
local Impacts = require("./Impacts")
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

-- The sound of the world goes with the headphones, and the colour with it.
local function headphonesOff(stage: Stage)
	Bystanders.clear(stage)
	stage:Pose(1, "PhonesOff")
	stage:Sound("ScenePhones", 0.12)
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
	Fx.tint(DRAIN, { Saturation = -0.75, Brightness = 0.02 }, 0.5)
	stage.SceneMaid:Add(function()
		Fx.tint(DRAIN, nil, 0.05)
	end)
	stage:Each(function(t)
		Props.phones(own, (t - 0.13) / 0.27) -- as in the pose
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

local function theHand(stage: Stage)
	stage:Pose(1, if stage.Close then "Waits" else "HandFalls")
	stage:Sound("SceneHeart", 0.05)
	stage:Sound("SceneTick", 0.42)
	if not stage.Close then
		return
	end
	stage:World("Dark")
	stage:Twos(0, 0.5)
	stage:Rim(1, MINT, { Side = -1 })
	stage:Draw(0.5, 0.15, Marks.streaks(PAPER, -90, { Count = 22, Wide = 0.025, Layer = 0 }))
	Air.motes(
		stage,
		Vector3.new(0, 4, -3),
		Vector3.new(10, 8, 8),
		{ Count = 30, Size = 0.07, Color = MINT, Glow = true }
	)
	Fx.tint(DRAIN, nil, 0)
	local _, hand = clockAndHand(stage)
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
	stage:Each(function(t)
		if own then
			Props.phones(own, 1)
		end
		-- Hangs in the air, and then doesn't.
		local u = math.clamp(t / stage.Seconds, 0, 1)
		hand.Model:PivotTo(handAt(stage, 1.75 * (1 - u ^ 6) + 0.14 * math.sin(u * 5) + 0.1, 16 - 10 * u))
	end)
end

-- The slap as three drawn pictures: light on night, night on paper, night on mint with the dial of the clock.
type Slap = { Ground: Color3, Hand: Color3, Clock: Color3, Marks: Color3, Rays: Color3 }
local DEEP = Color3.fromRGB(16, 44, 48)
local SLAPS: { Slap } = {
	{ Ground = NIGHT, Hand = MINT, Clock = DEEP, Marks = PAPER, Rays = MINT },
	{ Ground = PAPER, Hand = NIGHT, Clock = MINT, Marks = NIGHT, Rays = NIGHT },
	{ Ground = MINT, Hand = NIGHT, Clock = PAPER, Marks = NIGHT, Rays = DEEP },
}

local function theSlap(stage: Stage)
	stage:Pose(1, "Slapped")
	stage:Sound("SceneSlap")
	if not stage.Close then
		return
	end
	stage:World("Void")
	stage:Shake(0, Vector3.new(0, -0.35, 0), 0.25, 3)
	local clock, hand = clockAndHand(stage)
	hand.Model:PivotTo(handAt(stage, -PRESS, 4))
	local middle = stage.Origin * CLOCK_AT * CFrame.new(BUTTON)
	local ground = Props.bar(NIGHT, stage.Folder, stage.Maid)
	ground.Size, ground.CFrame = Vector3.new(90, 60, 0.1), middle * CFrame.new(0, 0, 6)
	local random = Random.new(10)
	local rays: { BasePart } = {}
	for i = 1, 44 do
		local turn = i / 44 * math.pi * 2 + random:NextNumber(-0.05, 0.05)
		local long, from = random:NextNumber(3, 9), random:NextNumber(2.1, 3.4)
		local ray = Props.bar(MINT, stage.Folder, stage.Maid)
		ray.Size = Vector3.new(random:NextNumber(0.05, 0.26), long, 0.05)
		ray.CFrame = middle * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, 0, turn) * CFrame.new(0, from + long / 2, 0)
		rays[i] = ray
	end
	local dial = {}
	for i = 1, 12 do
		local mark = Props.bar(AMBER, stage.Folder, stage.Maid)
		mark.Size = Vector3.new(if i % 3 == 0 then 0.5 else 0.26, 1.1, 0.05)
		dial[i] = mark
	end
	local function show(index: number)
		local look = SLAPS[index]
		ground.Color = look.Ground
		Props.flat(clock, look.Clock)
		Props.flat(hand.Model, look.Hand)
		for _, name in { "Hour1", "Hour-1", "Hand1", "Hand-1", "Button1", "Button-1" } do
			local part = clock:FindFirstChild(name, true) :: BasePart?
			if part then
				part.Color = look.Marks
			end
		end
		for i, ray in rays do
			ray.Color = if i % 5 == 0 then look.Marks else look.Rays
		end
		for i, mark in dial do
			mark.CFrame = if index == 3
				then middle * CFrame.new(0, 0, 1) * CFrame.Angles(0, 0, -i * math.pi / 6) * CFrame.new(0, 3.5, 0)
				else AWAY
		end
	end
	-- Light papers count as a flash like any other: whoever wants none keeps the dark one.
	local lights = not Pictures.isCalm() and Screen.mayFlash()
	local shown = 0
	stage:Each(function(t)
		stage:Place(1, AWAY)
		local index = if lights then math.clamp(math.floor(t / stage.Seconds * #SLAPS) + 1, 1, #SLAPS) else 1
		if index ~= shown then
			shown = index
			show(index)
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Inside
------------------------------------------------------------------------------------------------

local function theEye(stage: Stage)
	stage:World("Dark")
	stage:Sound("SceneTick", 0.34)
	if stage.Close then
		Fx.tint(DRAIN, nil, 0)
		stage:Shake(0.3, Vector3.new(0, 0.02, 0), 0.2, 1.5)
		stage:Draw(0.05, 0.12, Marks.lines(MINT, { Inner = 1.25, Wide = 0.05, Count = 44 }))
		stage:Draw(0.5, 0.1, Marks.lines(PAPER, { Inner = 0.7, Wide = 0.06, Count = 50 }))
		Eye.open(stage, stage.Origin * CFrame.new(0, 4.6, 1))
	end
end

-- They fall into it: away from us, over and over, smaller and smaller.
local function everyLine(stage: Stage)
	stage:World("Void")
	local shown = victimIn(stage, AWAY)
	stage:Pose(shown, "Held", { Fade = 0 })
	stage:Face(shown, "Shock")
	stage:Rim(shown, MINT, { Side = 1, Width = 0.1 })
	stage:Draw(0, stage.Seconds, Marks.lines(Color3.fromRGB(46, 122, 120), { Inner = 1.15, Wide = 0.03, Count = 42 }))
	stage:Each(function(t)
		local u = t / stage.Seconds
		stage:Place(
			shown,
			CFrame.new(0.9 - 1.4 * u, 2.4 + 0.8 * u, -5 - 30 * u ^ 1.7)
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

local FLAG_TICKS = 0.6 -- seconds into the hall: the dial moves, and the water with it

-- The trees grow while we move away: it has been this big all the time.
local function theHall(stage: Stage)
	everyVictim(stage, "LookUp", { Speed = 0.8 })
	stage:Sound("SceneOrgan")
	stage:Sound("SceneTick", FLAG_TICKS)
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
		Hall.grow(hall, Props.over(0.15 + (t - FLAG_TICKS * 0.5) / (stage.Seconds * 0.45)))
	end)
end

-- What they could do: three beginnings, none of which gets anywhere.
local TRIES = {
	{ Pose = "Fists", At = Vector3.new(-3.3, 0, 0.8), From = 0.1 },
	{ Pose = "Escape", At = Vector3.new(3.3, 0, 0.8), From = 0.2 },
	{ Pose = "ThrowsArms", At = Vector3.new(1.2, 0, 3.4), From = 0.1 },
}
local GHOST = Color3.fromRGB(70, 150, 148)
local BREAKS_AT = 0.66 -- it is too much
local STREAM = 64 -- arrows into the head

local function tooManyMoves(stage: Stage)
	local shown = victimIn(stage, ALONE_FACING)
	stage:Impact(BREAKS_AT, Impacts.overload(shown))
	everyVictim(stage, "Trapped", { Speed = 0.6 })
	everyVictim(stage, "Shield", { At = BREAKS_AT, Fade = 0, From = 0.1, Speed = 0.6 })
	stage:Face(shown, "Shock")
	stage:Rim(shown, MINT, { Side = -1 })
	stage:Shake(BREAKS_AT, Vector3.new(0.15, 0.15, 0), 0.35, 5)
	stage:Grade({ Contrast = 0.15 })
	stage:Sound("SceneTicks")
	stage:Sound("SceneSlap", BREAKS_AT)
	local victim = stage.Cast[shown]
	if not (stage.Close and victim) then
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

local FLICK_AT = 0.75 -- the guaranteed hit (Marks.Rule) is this tick
local FLICKS_AFTER = 38 / 60 -- in his pose
local HANGS_AT = 6.95 -- height of the clock over them

local function yourMove(stage: Stage)
	-- With the hand that is away from the camera, so that we see his face.
	stage:Pose(1, "FlicksClock", { Speed = FLICKS_AFTER / FLICK_AT, Mirror = true })
	everyVictim(stage, "Frozen")
	stage:Impact(FLICK_AT, Impacts.flick())
	stage:Rim(1, MINT, { Side = -1 })
	stage:Shake(FLICK_AT, Vector3.new(0.12, 0.12, 0), 0.3, -4)
	stage:Smear(1, "LeftHand", FLICK_AT - 0.06, 0.12, MINT)
	stage:Smear(1, "RightHand", FLICK_AT - 0.06, 0.12, MINT)
	stage:Sound("SceneStep", 0.1)
	stage:Sound("SceneStep", 0.42)
	stage:Sound("SceneTick", FLICK_AT)
	stage:Sound("SceneBeat", FLICK_AT + 0.05)
	if not stage.Close then
		return
	end
	stage:Rim(victimIn(stage, ALONE_FACING), PAPER, { Side = 1 })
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
		local walked = Props.smooth(t / 0.62)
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
	["The hand"] = theHand,
	["The slap"] = theSlap,
	["The eye"] = theEye,
	["Every line"] = everyLine,
	["The hall of moves"] = theHall,
	["Too many moves"] = tooManyMoves,
	["Your move"] = yourMove,
}
