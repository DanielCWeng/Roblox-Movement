--!strict
--[[
	Boards: Folding Boards and, awakened, Curtain Call.
	The two boards rise where he aims and shut on whoever is there. If nobody is, they stay standing like an open book: solid,
	so that pawns bounce off them and he can jump at them to be thrown back; others can break them. There is one pair at a time.
]]

local ComboSettings = require("@game/ReplicatedStorage/Shared/Config").Feel
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Minions = require("../../Fight/Minions")
local Moves = require("../../Fight/Moves")
local Push = require("../../Body/Push")
local Spot = require("./Spot")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter
type Standing = {
	Minion: Minions.Minion,
	Parts: { BasePart },
	At: CFrame, -- the hinge, on the floor; looks away from him
	Arena: string,
	Until: number, -- his own time
	Params: { [string]: any },
	BouncedAt: number,
}

local AIM_FRAMES = 6 -- of the wind-up in which he still chooses the place
local MIDDLE = Vector3.new(0, 3, 0) -- of a body that stands there
local BOARD = Vector3.new(5, 6.4, 0.5) -- one half
local OPEN = math.rad(26) -- each half is turned towards him by this much
local TOUCH = 2.6 -- studs from the hinge line at which he bounces off
local BOUNCE_EVERY = 0.7 -- seconds

local Boards = {}

------------------------------------------------------------------------------------------------
-- The pair that stands
------------------------------------------------------------------------------------------------

local function of(fighter: Fighter): Standing?
	return fighter.Memory.Boards
end

local function clear(fighter: Fighter, reason: string)
	local standing = of(fighter)
	if standing then
		fighter.Memory.Boards = nil
		for _, part in standing.Parts do
			part:Destroy()
		end
		standing.Minion:Remove(reason)
	end
end

-- What is solid about them. The drawing is the client's (Effects: StandingBoards).
local function solid(fighter: Fighter, at: CFrame): { BasePart }
	local parts: { BasePart } = {}
	for side = -1, 1, 2 do
		local part = Instance.new("Part")
		part.Name = "ShowBoard"
		part.Anchored = true
		part.Transparency = 1
		part.CastShadow = false
		part.Size = BOARD
		part.CFrame = at * CFrame.Angles(0, -side * OPEN, 0) * CFrame.new(side * BOARD.X / 2, BOARD.Y / 2, 0)
		part.Parent = workspace
		fighter.Maid:Add(part)
		table.insert(parts, part)
	end
	return parts
end

local function stand(cast: Cast, at: CFrame)
	local fighter, params = cast.Fighter, cast.Params
	clear(fighter, "Replaced")
	local minion = Minions.add(fighter, {
		Look = "StandingBoards",
		At = at,
		Health = params.Health,
		Radius = BOARD.X * 0.7,
		Height = BOARD.Y,
		Seconds = params.StaySeconds + 1, -- we take them down ourselves
		Think = function() end,
		Hurt = function(minion, _, amount)
			minion.Health -= amount
			minion:Say("Hurt", { Share = math.max(0, minion.Health / params.Health) })
			if minion.Health <= 0 then
				clear(fighter, "Beaten")
			end
		end,
	})
	if minion then
		fighter.Memory.Boards = {
			Minion = minion,
			Parts = solid(fighter, at),
			At = at,
			Arena = fighter.Arena,
			Until = Fighters.time(fighter) + params.StaySeconds,
			Params = params,
			BouncedAt = -math.huge,
		} :: Standing
	end
end

-- He jumps at them and flies on where he looks, or straight back if he looks into the boards.
local function bounce(fighter: Fighter, standing: Standing)
	local now = Fighters.time(fighter)
	local root = fighter.Root.Position
	local seen = standing.At:PointToObjectSpace(root)
	local touches = math.abs(seen.Z) < TOUCH and math.abs(seen.X) < BOARD.X and seen.Y < BOARD.Y + 3
	if
		not touches
		or fighter.Cast
		or now - standing.BouncedAt < BOUNCE_EVERY
		or not Moves.canAct(fighter)
		or not Moves.isAirborne(fighter)
	then
		return
	end
	standing.BouncedAt = now
	local away = standing.At.LookVector * (if seen.Z > 0 then -1 else 1)
	local wish = if fighter.Aim.Move.Magnitude > 0.3 then fighter.Aim.Move else away
	local direction = if wish:Dot(away) > 0.1 then wish.Unit else away
	local height, speed = standing.Params.BounceHeight, standing.Params.BounceSpeed
	local seconds = 2 * math.sqrt(2 * height / workspace.Gravity)
	Push.launch(fighter, direction, { Distance = speed * seconds, Height = height }, 0)
	standing.Minion:Say("Bounce", {})
end

function Boards.step(fighter: Fighter)
	local standing = of(fighter)
	if not standing then
		return
	elseif Fighters.time(fighter) >= standing.Until then
		clear(fighter, "Time")
	elseif fighter.Arena ~= standing.Arena then
		clear(fighter, "Owner")
	else
		bounce(fighter, standing)
	end
end

-- He is about to kick through them: they must not stop him, whatever the network does meanwhile.
function Boards.open(cast: Cast)
	local standing = of(cast.Fighter)
	if standing then
		for _, part in standing.Parts do
			part.CanCollide = false
		end
		cast.Maid:Add(function()
			if of(cast.Fighter) == standing then
				for _, part in standing.Parts do
					part.CanCollide = true
				end
			end
		end)
	end
end

-- Studs until he comes through his boards, if they are on this way at all.
function Boards.ahead(fighter: Fighter, from: CFrame, range: number): number?
	local standing = of(fighter)
	if not standing or standing.Arena ~= fighter.Arena then
		return nil
	end
	local hinge = from:PointToObjectSpace(standing.At.Position)
	local along = -hinge.Z
	return if along > -TOUCH and along <= range and math.abs(hinge.X) <= BOARD.X * 0.8 then math.max(0, along) else nil
end

function Boards.burst(fighter: Fighter)
	clear(fighter, "Burst")
end

------------------------------------------------------------------------------------------------
-- The moves
------------------------------------------------------------------------------------------------

-- The next punch is this one of the string. His own client does the same when it sees the hit (Effects: FoldingBoardsHit).
local function setString(fighter: Fighter, index: number, frames: number)
	local chain = fighter.Chain
	chain.lastIndex = index - 1
	chain.chainDeadline = Fighters.time(fighter) + frames / ComboSettings.FPS
	chain.stringLockedUntil = -math.huge
end

local function choose(cast: Cast, cue: string): CFrame
	cast:Wait(AIM_FRAMES)
	local at = Spot.aimed(cast, cast.Params.Range)
	cast:Show(cue, { At = at, Frames = cast.Move.Startup - AIM_FRAMES })
	cast:Startup()
	return at
end

function Boards.fold(cast: Cast)
	local at = choose(cast, "BoardsRise")
	local struck = cast:Strike(nil, at + MIDDLE)
	local isMissed = true
	for _, outcome in cast.Landed do
		isMissed = isMissed and outcome == "Dodged"
	end
	if #struck > 0 then
		setString(cast.Fighter, cast.Params.SetsStringTo, (cast.Move.Hit :: any).Stun)
	elseif isMissed then
		stand(cast, at)
	end
	cast:Show("BoardsShut", { At = at, Missed = isMissed })
	cast:Recover()
end

function Boards.curtain(cast: Cast)
	local first, last = (cast.Move.Hits :: any)[1], (cast.Move.Hits :: any)[2]
	local at = choose(cast, "CurtainRise")
	cast:Strike(first, at + MIDDLE)
	cast:Show("CurtainShut", { At = at, Frames = last.At })
	cast:Wait(last.At)
	cast:Strike(last)
	cast:Show("CurtainBow", { At = at })
	cast:Recover()
end

return Boards
