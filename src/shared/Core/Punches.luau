--!strict
--[[
	Punches: the M1 string and the front dash strike as ordinary moves, so that the runner, the prediction, the poses
	and the hit boxes treat them like any skill.

	Ids: M1_1 to M1_4, M1_Uppercut, M1_Downslam, DashStrike. A character with styles (Fischer's two pieces) adds them
	after a colon: "M1_2:Rook". Poses, effects and sounds are looked up by the full id first, then without the style.
	Numbers: Config.Feel.M1 and Dash.Front.Strike, changed by M1 and Styles in the character's data. Pure module.
]]

local Feel = require("../Config/Feel")
local Types = require("../Types")

local Punches = {}

local cache: { [string]: { [string]: Types.Move } } = {}

-- A step forward; for the downslam a hop, and then down with the blow.
local function motions(finish: any, startup: number): { Types.Motion }
	local hop, dive = finish.Hop, finish.Dive
	if not hop then
		return { { Kind = "Step", At = 1, Frames = Feel.M1.StepFrames, Distance = Feel.M1.StepStuds } }
	end
	return {
		{ Kind = "Leap", At = 1, Frames = hop.Frames, Distance = hop.Distance, Height = hop.Height },
		{ Kind = "Dive", At = startup + 1, Speed = dive.Speed, Forward = dive.Forward },
	}
end

local function build(character: any, style: string?): { [string]: Types.Move }
	local base, own = Feel.M1, character.M1 or {}
	local change = if style then character.Styles[style].M1 else {}
	local shape = change.Shape or own.Shape or base.Shape
	local suffix = if style then `:{style}` else ""
	local moves: { [string]: any } = {}

	local function punch(id: string, index: number, finisher: any?)
		local numbers = table.clone(base.Hits[index]) :: any
		for key, value in (own.Hits and own.Hits[index]) or {} do
			numbers[key] = value
		end
		local finish = finisher or {}
		local isLastOnTheGround = finisher == base.Finishers.Launcher
		moves[id .. suffix] = {
			Name = "Punch",
			Hint = own.Hint or "",
			Kind = "M1",
			Startup = numbers.Startup + (change.StartupAdd or 0),
			Active = finish.Active or numbers.Active,
			Recovery = finish.Recovery or numbers.Recovery,
			Speed = {
				Startup = Feel.SpeedDuring.M1,
				Active = Feel.SpeedDuring.M1,
				Recovery = Feel.SpeedDuring.Recovery,
			},
			Motion = motions(finish, numbers.Startup + (change.StartupAdd or 0)),
			AirJump = finisher == nil,
			Hit = {
				Damage = numbers.Damage + (change.DamageAdd or 0),
				Stun = if finisher then nil else numbers.Stun,
				Stop = finish.Stop or numbers.Stop,
				Guard = if index == #base.Hits then numbers.Guard else change.Guard or numbers.Guard,
				Launch = finish.Launch,
				Down = finish.Down,
				BreaksGuard = finish.BreaksGuard,
				Grounded = finish.Grounded,
				KeepsString = true,
				Shape = if isLastOnTheGround then change.LastShape or shape else shape,
				Shake = if finisher then "Light" else "Tiny",
			},
			Params = { Index = index, Rise = finish.Rise },
		}
	end

	local last = #base.Hits
	for index = 1, last - 1 do
		punch(`M1_{index}`, index)
	end
	punch(`M1_{last}`, last, base.Finishers.Launcher)
	punch("M1_Uppercut", last, base.Finishers.Uppercut)
	punch("M1_Downslam", last, base.Finishers.Downslam)

	-- The dash itself is a motion of the body; this is what happens when it arrives.
	local strike = Feel.Dash.Front.Strike
	moves["DashStrike" .. suffix] = {
		Name = "Front dash",
		Hint = "",
		Kind = "FrontDash",
		Startup = 0,
		Active = strike.Active,
		Recovery = strike.Recovery,
		Facing = { Active = "Target", Recovery = "Locked" },
		Hit = {
			Damage = strike.Damage,
			Stun = strike.Stun,
			Stop = strike.Stop,
			Guard = strike.Guard,
			Shape = strike.Shape,
			Shake = "Light",
		},
		Params = { WhiffRecovery = strike.WhiffRecovery, BlockedStun = strike.BlockedStun },
	}
	return moves
end

-- All punches of a character, by id. Built once.
function Punches.of(character: Types.Character, style: string?): { [string]: Types.Move }
	local key = `{character.Id}:{style or ""}`
	local moves = cache[key]
	if not moves then
		moves = build(character, style)
		cache[key] = moves
	end
	return moves
end

-- One punch by its id, or nil if the id isn't one.
function Punches.get(character: Types.Character, id: string): Types.Move?
	local style = string.match(id, ":(.+)$")
	if style and not (character.Styles and character.Styles[style]) then
		return nil
	end
	return Punches.of(character, style)[id]
end

-- "M1_2:Rook" -> "M1_2", for looks that don't differ between styles.
function Punches.plain(id: string): string
	return (string.gsub(id, ":.+$", ""))
end

return Punches
