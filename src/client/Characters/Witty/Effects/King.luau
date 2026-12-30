--!strict
-- The Big King in the fight: how he walks, hops, sweeps, picks somebody up, and falls over.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Camera = require("../../../View/Camera")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Giant = require("../Giant")
local Glow = require("../Glow")
local KingBar = require("../KingBar")
local Paint = require("../Paint")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local ROCKS_BACK = 0.35 -- share of a hop before he is off the floor; the server's own number
local SWAY = 5 -- degrees he rolls from rim to rim as he walks
local BAR_AT = 0.4 -- of his height
local STOUT = 3.6 -- studs from his middle that a line of sight has to keep away
local SEE_THROUGH = 0.75
local OWN_CAMERA = 40 -- farther off the camera is in a scene, not behind the player
local rest = Giant.Rest

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
end

local function step(at: Vector3, shake: string, dust: number)
	Fx.dust(at, dust)
	Camera.shake(shake, at)
end

-- The king is as wide as a door and stands next to his friend. Whoever has somebody that stout between the camera and their
-- own fighter looks through him.
local function isInFront(feet: Vector3): boolean
	local own = Bodies.mine()
	if not own then
		return false
	end
	local flat = Vector3.new(1, 0, 1)
	local eye = workspace.CurrentCamera.CFrame.Position * flat
	local way = own.Root.Position * flat - eye
	local far = way.Magnitude
	if far < 0.1 or far > OWN_CAMERA then
		return false
	end
	local along = math.clamp((feet * flat - eye):Dot(way.Unit), 0, far)
	return along < far and (eye + way.Unit * along - feet * flat).Magnitude < STOUT
end

------------------------------------------------------------------------------------------------
-- What he does with his hands, by the frame
------------------------------------------------------------------------------------------------

local function at(x: number, y: number, z: number, pitch: number, yaw: number, roll: number): CFrame
	return CFrame.new(x, y, z) * Build.turn(pitch, yaw, roll)
end

-- Cross off like a hat, round at knee height, back on, a little crooked.
local HAT = at(0.1, 0.99, 0, 0, 0, -90)
local BEHIND = at(0.36, 0.12, 0.2, 0, -70, -80)
local THROUGH = at(-0.34, 0.09, -0.2, 0, 115, -80)
local function sweeping(frame: number, windUp: number, active: number, after: number): Giant.Stance
	local hand: CFrame
	local turn, lean, off = 0, 0, true
	if frame < windUp * 0.45 then
		local u = Paint.smooth(frame / (windUp * 0.4))
		hand, lean, off = rest.Right:Lerp(HAT, u), -4 * u, false
	elseif frame < windUp then
		local u = Paint.smooth((frame - windUp * 0.45) / (windUp * 0.5))
		hand, turn, lean = HAT:Lerp(BEHIND, u), -30 * u, -4 + 12 * u
	elseif frame < windUp + active then
		local u = (frame - windUp) / active
		-- Round in front of him, not through him.
		local angle = math.rad(-120 + 250 * u)
		local out = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.1, -0.42)
		hand = CFrame.new(out.Position) * CFrame.Angles(0, angle, 0) * Build.turn(-84, 0, 0)
		turn, lean = -30 + 75 * u, 8
	else
		local u = Paint.smooth((frame - windUp - active) / (after * 0.7))
		hand = if u < 0.75 then THROUGH:Lerp(HAT, u / 0.75) else HAT:Lerp(rest.Right, (u - 0.75) / 0.25)
		turn, lean, off = 45 * (1 - u), 8 * (1 - u), u < 0.75
	end
	return {
		Turn = turn,
		Lean = lean,
		RightHand = hand,
		LeftHand = rest.Left * CFrame.new(-0.04, 0.03, 0),
		Cross = if off then hand * CFrame.new(0, 0.07, 0) else nil,
		Crooked = if frame > windUp + active then 14 else 0,
		Eyes = 1,
		Look = { 0, -1 },
	}
end

-- Down to him with an open hand, up behind the shoulder, and away.
local function throwing(frame: number, pick: number, throw: number): Giant.Stance
	local low = at(-0.33, 0.06, -0.12, 0, 0, 80)
	local high = at(-0.3, 0.78, 0.2, 40, 0, 40)
	local gone = at(-0.22, 0.6, -0.5, -70, 0, 10)
	local hand: CFrame
	local lean = 0
	if frame < pick then
		local u = Paint.smooth(frame / pick)
		hand, lean = rest.Left:Lerp(low, u), 16 * u
	elseif frame < throw then
		local u = Paint.smooth((frame - pick) / (throw - pick))
		hand, lean = low:Lerp(high, u), 16 - 30 * u
	else
		local u = math.clamp((frame - throw) / 5, 0, 1)
		local home = Paint.smooth((frame - throw - 12) / 14)
		hand = high:Lerp(gone, u):Lerp(rest.Left, home)
		lean = (-14 + 34 * u) * (1 - home)
	end
	return { Lean = lean, LeftHand = hand, Look = { -0.8, -1 }, Eyes = 1 }
end

------------------------------------------------------------------------------------------------
-- The body in the world
------------------------------------------------------------------------------------------------

type Act = { Name: string, At: number, Data: any }

local function bigKing(cue: Cue)
	local height = cue.Data.Height or 15
	local king = Giant.new(height)
	cue.Maid:Add(king.Model)
	local bar = KingBar.on(king.Model, cue.Body)
	cue.Maid:Add(bar.Gui)
	local age, foot = 0, 1
	local last, walked = cue.At.Position, 0
	local act: Act = { Name = "KingArrives", At = 0, Data = {} }
	local hop: Act? = nil
	local hurt, landed, stepped, crooked = -1, -1, -1, 0
	local blink = 2
	cue.Data.Said(function(name: string, data: any)
		if name == "KingHurt" then
			hurt = age
			bar.Set(data.Share, data.Dull)
			sound(if data.Dull then "KingClonk" else "KingHurt", last)
		elseif name == "KingHop" then
			hop = { Name = name, At = age, Data = data } :: Act
			sound("KingCreaks", last)
		elseif name == "KingStep" then
			foot, stepped = -foot, age
			sound("KingStep", last)
			step(last, "Light", 3)
		else
			act = { Name = name, At = age, Data = data }
			if name == "KingSweep" then
				crooked = 14
				sound("KingHat", last)
			end
		end
	end)
	cue.Data.Each(function(where: CFrame, dt: number)
		age += dt
		walked += ((where.Position - last) * Vector3.new(1, 0, 1)).Magnitude
		last = where.Position
		local feet = where
		local frame = (age - act.At) * 60
		local stance: Giant.Stance
		if act.Name == "KingSweep" and frame < act.Data.Frames + act.Data.Active + act.Data.After then
			stance = sweeping(frame, act.Data.Frames, act.Data.Active, act.Data.After * 0.7)
			feet = CFrame.lookAlong(feet.Position, Paint.flat(act.Data.Look))
		elseif act.Name == "KingPicksUp" and frame < act.Data.Throw + 28 then
			stance = throwing(frame, act.Data.Frames, act.Data.Throw)
			feet = CFrame.lookAlong(feet.Position, Paint.flat(act.Data.Look))
		else
			-- From one rim to the other, like a wardrobe being moved.
			local roll = SWAY * foot * math.max(0, 1 - (age - stepped) * 1.5)
			local breath = math.sin(age * 1.7)
			stance = {
				Roll = roll,
				LeftHand = rest.Left * CFrame.new(0, 0.008 * breath - 0.0025 * roll, 0),
				RightHand = rest.Right * CFrame.new(0, 0.008 * breath + 0.0025 * roll, 0),
				Look = { math.sin(age * 0.6), -0.6 },
				Eyes = 1,
				Crooked = crooked,
			}
		end
		local squash = 1
		if act.Name == "KingArrives" and frame < 30 then
			-- Squeezed down to fit the board, with a cork-pop.
			squash = 1
				+ 0.5 * math.max(0, 1 - frame / 6)
				- 0.22 * math.sin(math.clamp((frame - 6) / 14, 0, 1) * math.pi)
		elseif act.Name == "KingCastled" and frame < 16 then
			squash = 1 - 0.2 * math.sin(frame / 16 * math.pi)
		end
		if hop then
			local frames, high = hop.Data.Frames, hop.Data.Height
			local u = (age - hop.At) * 60 / frames
			if u < ROCKS_BACK then
				local back = Paint.smooth(u / ROCKS_BACK)
				stance.Lean = (stance.Lean or 0) - 13 * back * math.min(1, high / 6)
				squash = 1 - 0.09 * back
			elseif u < 1 then
				local v = (u - ROCKS_BACK) / (1 - ROCKS_BACK)
				-- Up fast, hangs, and down like a piano.
				stance.Lift = high * (1 - (2 * v - 1) ^ 2) ^ 0.8
				stance.Lean = (-13 + 26 * v) * math.min(1, high / 6) * (1 - v)
				squash = 1 + 0.07 * math.sin(v * math.pi)
				if high > 6 then
					stance.LeftHand = rest.Left * CFrame.new(-0.08, 0.2 * math.sin(v * math.pi), 0)
					stance.RightHand = rest.Right * CFrame.new(0.08, 0.2 * math.sin(v * math.pi), 0)
				end
			else
				landed = age
				if high > 0.8 and high < 6 then
					step(feet.Position, "Light", 5)
					sound("KingStep", feet.Position)
				end
				hop = nil
			end
		end
		if landed >= 0 and age - landed < 0.3 then
			squash = 1 - 0.13 * math.sin((age - landed) / 0.3 * math.pi)
		end
		if age > blink then
			stance.Eyes = 0.1
			if age > blink + 0.12 then
				blink = age + 2.6
			end
		end
		stance.Squash = squash
		bar.Place(feet.Position + Vector3.new(0, BAR_AT * height + (stance.Lift or 0), 0))
		-- A scene of his friend's is his friend's.
		local isOff = Doubles.isCovered(cue.Body)
		local blocks = isInFront(feet.Position)
		bar.Gui.Enabled = not isOff and not blocks
		king:Fade(if isOff then 1 elseif blocks then SEE_THROUGH else 0)
		king:Tint(if age - hurt < 0.09 and hurt >= 0 then 0.7 else 0)
		king:Pose(feet, stance)
	end)
	local floor = cue.At.Position
	Fx.dust(floor, 9)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.4, 0)), 26, 0.35, Paint.Green)
	Fx.squares(CFrame.lookAlong(floor, Vector3.yAxis), 24, 26, Paint.Green)
	Camera.shake("Medium", floor)
	sound("KingPops", floor)
end

-- Beaten he goes over like a felled tree; otherwise he sinks, waving with one hand.
local function bigKingEnd(cue: Cue)
	local height = 15
	local king = Giant.new(height)
	local feet = cue.At
	local beaten = cue.Data.Reason == "Beaten"
	local hit = false
	local seconds = if beaten then 2.1 else 1.1
	sound(if beaten then "KingFalls" else "KingSinks", feet.Position)
	Timeline.add(seconds, function(t)
		local now = t * seconds
		if beaten then
			local u = math.clamp((now - 0.15) / 0.75, 0, 1) ^ 2.6
			local sinks = Paint.smooth((now - 1.5) / 0.6)
			king:Pose(feet * CFrame.new(0, -5 * sinks, 0), {
				Roll = 86 * u - 4 * math.sin(math.clamp((now - 0.9) / 0.25, 0, 1) * math.pi),
				Eyes = math.max(0, 1 - now * 1.1),
				Crooked = 20,
				LeftHand = rest.Left * CFrame.new(-0.1, 0.25 * u, 0),
				RightHand = rest.Right:Lerp(at(0.7, 0.05, 0, 0, 0, 80), u),
			})
			if u >= 1 and not hit then
				hit = true
				local middle = (feet * CFrame.new(height * 0.55, 0, 0)).Position
				Fx.dust(middle, 12)
				Fx.crack(middle, 9, 3)
				Fx.debris(middle, 14, 20, Color3.fromRGB(94, 82, 140))
				Camera.shake("Heavy", middle)
				sound("KingThud", middle)
			end
		else
			local wave = math.sin(now * 16)
			king:Pose(feet * CFrame.new(0, -height * 1.08 * Paint.smooth((t - 0.15) / 0.85), 0), {
				RightHand = at(0.24, 0.9, -0.05, 180, 0, 20 * wave),
				Eyes = 1,
			})
		end
	end, function()
		king.Model:Destroy()
		if beaten then
			Fx.squares(CFrame.lookAlong((feet * CFrame.new(8, 1, 0)).Position, Vector3.yAxis), 22, 18, Paint.Green)
		else
			Glow.cropCircle(feet.Position, 4, 1.2)
		end
	end)
end

return {
	BigKing = bigKing,
	BigKingEnd = bigKingEnd,
}
