--!strict
--[[
	DomainWatch: makes the covers and rooms on this screen agree with what the server has, whatever messages were lost, came
	too early, or were sent before this client was there. The truth is workspace.Interiors: a folder "Slot<n>" for every
	domain that stands, with "Cover" (where it stands on the map), "Character" and, in a clash, "Against".

	The messages are quicker and know more, so a difference only counts once it has lasted for Config.Fight.Domain.DoubtSeconds.
]]

local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Interior = require("./Interior")
local ScenePlayer = require("./ScenePlayer")

local RULES = Config.Fight.Domain
local LOOK_EVERY = 0.25 -- seconds

local DomainWatch = {}

local doubts: { [string]: number } = {} -- what is wrong, and since when
local nextLook = 0

local function signOf(slot: number): Instance?
	local interiors = workspace:FindFirstChild("Interiors")
	return interiors and interiors:FindFirstChild(`Slot{slot}`)
end

-- The slot this player's own body is in, 0 for the map. nil without a body: nobody knows then.
local function ownSlot(): number?
	local own = Bodies.mine()
	local arena = own and own.Model:GetAttribute("Arena")
	return if type(arena) == "string" then tonumber(string.match(arena, "^Domain(%d+)$")) or 0 else nil
end

-- What is wrong with one slot, and what puts it right.
local function wrong(slot: number, room: Interior.Standing?, mine: number?): (string?, (() -> ())?)
	local sign = signOf(slot)
	local at, character = nil :: any, nil :: any
	if sign then
		at, character = sign:GetAttribute("Cover"), sign:GetAttribute("Character")
	end
	if room and room.Closing then
		return nil
	elseif room and not sign and not ScenePlayer.opens(slot) then
		return "Gone", function()
			Interior.ended({ Slot = slot, Reason = "Lost" })
		end
	elseif room and room.Entered and mine and mine ~= slot then
		return "Left", function()
			Interior.leaveAll()
		end
	elseif room and room.Covered and not at then
		return "Uncovered", function()
			Interior.show({ Slot = slot, Cue = "Uncovered" })
		end
	elseif not at or ScenePlayer.opens(slot) then
		return nil
	end
	local against: any = (sign :: Instance):GetAttribute("Against")
	if mine == slot and not (room and room.Entered) and not against then
		return "Outside", function()
			Interior.prepare(slot, character)
			Interior.enter(slot)
		end
	elseif mine ~= slot and not (room and (room.Covered or room.Entered)) then
		return "Bare",
			function()
				if against then
					Interior.clashShell(slot, { character, against }, at, 0)
				else
					Interior.cover(slot, character, at)
				end
			end
	end
	return nil
end

-- Every frame, by ScenesSystem.
function DomainWatch.step()
	local now = os.clock()
	if now < nextLook then
		return
	end
	nextLook = now + LOOK_EVERY
	local rooms: { [number]: Interior.Standing } = {}
	for _, room in Interior.standing() do
		rooms[room.Slot] = room
	end
	local mine = ownSlot()
	local still: { [string]: number } = {}
	for slot = 1, RULES.Slots do
		local what, mend = wrong(slot, rooms[slot], mine)
		if what and mend then
			local key = `{slot}{what}`
			local since = doubts[key] or now
			if now - since >= RULES.DoubtSeconds then
				mend()
			else
				still[key] = since
			end
		end
	end
	doubts = still
end

return DomainWatch
