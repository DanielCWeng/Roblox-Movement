--!strict
--[[
	Interior: what a domain looks like, from inside and from outside: builds the owner's World where the server has put its
	invisible room, lights it, and takes it down again.
]]

local Bodies = require("../Bodies")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Light = require("./Light")
local PlainWorld = require("./PlainWorld")
local RunService = game:GetService("RunService")
local Sounds = require("../Sound/Sounds")
local TwoShells = require("./TwoShells")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type World = ClientTypes.World
type Room = {
	Slot: number,
	Character: string?, -- whose world is built here
	Folder: Folder,
	Maid: ClientTypes.Maid,
	Entered: boolean,
	Stands: boolean, -- the server has said so. A scene goes in by the clock, and may be there before it hears that nothing opens
	Shell: { Maid: ClientTypes.Maid, Struck: ((number) -> ())?, Two: TwoShells.Shells? }?,
	Sides: { (number) -> () }?, -- a clash: both halves want to know where the seam is
	Two: TwoShells.Shells?, -- a clash: the roof and the seam
	Characters: { string }?, -- of a clash, seen from outside
	Drums: (() -> ())?, -- a clash: ends them
	Closing: boolean,
}
export type Standing = { Slot: number, Entered: boolean, Covered: boolean, Closing: boolean }

local PLAN = Config.Place.DomainSlots
local RULES = Config.Fight.Domain
local DRUMS_PRIORITY = 10 -- over the music of the two who are awakened

local Interior = {}

local rooms: { [number]: Room } = {}

local home = Instance.new("Folder")
home.Name = "Domains"
home.Parent = workspace

function Interior.center(slot: number): CFrame
	return CFrame.new(PLAN.First[1] + PLAN.Apart * (slot - 1), PLAN.First[2], PLAN.First[3])
end

-- Where the owner's feet are: the origin of every scene that plays inside.
function Interior.origin(slot: number): CFrame
	return Interior.center(slot) * CFrame.new(0, 0, RULES.MarkDistance / 2)
end

local function worldOf(character: string?): World?
	return if character then Characters.part(character, "World") or PlainWorld.of(character) else nil
end

-- One plug-in's mistake must not leave somebody in the dark: warn and go on.
local function try(what: string, f: any, ...: any): any
	local ok, result = pcall(f, ...)
	if not ok then
		warn(`[Domains] {what}: {result}`)
		return nil
	end
	return result
end

local function uncover(room: Room)
	local shell = room.Shell
	if shell then
		room.Shell = nil
		shell.Maid:Clean()
	end
end

local function destroy(room: Room)
	if room.Entered then
		room.Entered = false
		Light.pop("Domain")
	end
	if room.Drums then
		room.Drums()
	end
	uncover(room)
	room.Maid:Clean()
	room.Folder:Destroy()
	if rooms[room.Slot] == room then
		rooms[room.Slot] = nil
	end
end

local function roomOf(slot: number): Room
	local room = rooms[slot]
	if room and room.Closing then
		destroy(room)
		room = nil :: any
	end
	if not room then
		local folder = Instance.new("Folder")
		folder.Name = `Room{slot}`
		folder.Parent = home
		room = {
			Slot = slot,
			Character = nil,
			Folder = folder,
			Maid = Trove.new() :: any,
			Entered = false,
			Stands = false,
			Shell = nil,
			Sides = nil,
			Closing = false,
		}
		rooms[slot] = room
	end
	return room
end

-- Starts building the owner's world, a few parts per frame, while the gesture still runs.
function Interior.prepare(slot: number, character: string)
	local room = roomOf(slot)
	if room.Character == character then
		return
	end
	-- What stood here, a clash for example, stays until the new world is whole: nobody may look into nothing.
	local oldMaid, oldFolder = room.Maid, room.Folder
	local isGone = false
	local function clearOld()
		if not isGone then
			isGone = true
			oldMaid:Clean()
			oldFolder:Destroy()
		end
	end
	room.Folder, room.Maid = Instance.new("Folder"), Trove.new() :: any
	room.Folder.Name = oldFolder.Name
	room.Folder.Parent = home
	room.Maid:Add(clearOld)
	room.Character, room.Sides, room.Two = character, nil, nil
	local world = worldOf(character)
	if world then
		if room.Entered then
			Light.push("Domain", world.Lighting) -- a clash is over, and we are already in there
		end
		task.spawn(function()
			try(`{character}.World.Build`, world.Build, room.Folder, Interior.center(slot), room.Maid)
			clearOld()
		end)
	else
		clearOld()
	end
end

-- A clash is decided. Those inside get the winner's world, those outside see the winner's colours take the whole shell.
function Interior.won(slot: number, character: string)
	local room = rooms[slot]
	if not room or room.Closing then
		return
	elseif room.Entered then
		if room.Drums then
			room.Drums()
		end
		Interior.prepare(slot, character)
	elseif room.Shell and room.Shell.Two then
		local isFirst = room.Characters ~= nil and room.Characters[1] == character
		room.Shell.Two.Struck(RULES.FloorRadius * (if isFirst then 1 else -1))
	end
end

-- The local player is in there from now on.
function Interior.enter(slot: number)
	local room = rooms[slot]
	if room and not room.Entered then
		room.Entered = true
		local world = worldOf(room.Character)
		if world then
			Light.push("Domain", world.Lighting)
		end
		uncover(room)
		Events.RegionEntered:Fire("Domain")
	end
end

-- The world inside isn't for us: the gesture came to nothing, even if we have gone in already, or it took only others along.
-- A cover stays.
function Interior.drop(slot: number)
	local room = rooms[slot]
	if not room or (room.Entered and room.Stands) then
		return
	elseif room.Shell then
		room.Maid:Clean()
		room.Folder:ClearAllChildren()
		room.Character = nil
	else
		destroy(room)
	end
end

local function isIn(message: any): boolean
	local own = Bodies.mine()
	return own ~= nil and (message.Fighter == own.Id or table.find(message.Inside, own.Id) ~= nil)
end

-- What stands on the map for everybody who isn't inside.
function Interior.cover(slot: number, character: string, at: CFrame)
	local room = roomOf(slot)
	local world = worldOf(character)
	if room.Shell and room.Shell.Two then
		uncover(room) -- a clash is over
	end
	if not room.Shell and world then
		local maid = Trove.new() :: any
		local folder = Instance.new("Folder")
		folder.Name = `Shell{slot}`
		folder.Parent = home
		maid:Add(folder)
		local struck = try(`{character}.World.Shell`, world.Shell, folder, at, RULES.ShellRadius, maid)
		room.Shell = { Maid = maid, Struck = struck }
	end
end

-- The server says that a domain stands, and who is inside.
function Interior.opened(message: any)
	if isIn(message) then
		Interior.prepare(message.Slot, message.Character)
		roomOf(message.Slot).Stands = true
	else
		Interior.cover(message.Slot, message.Character, message.Shell)
	end
end

-- Whoever is inside when the domain is live, however they got there: with a scene or without.
function Interior.live(message: any)
	if isIn(message) and rooms[message.Slot] then
		Interior.enter(message.Slot)
	end
end

function Interior.show(message: any)
	local room = rooms[message.Slot]
	if not room then
		return
	end
	if message.Cue == "Uncovered" then
		uncover(room)
	elseif message.Cue == "ShellHit" and room.Shell and room.Shell.Struck then
		try("Shell", room.Shell.Struck, message.Data.Share)
	end
	local world = worldOf(room.Character)
	local cue = world and world.Cues[message.Cue]
	if cue and room.Entered then
		task.spawn(
			try,
			`{room.Character}.World.{message.Cue}`,
			cue,
			Interior.center(room.Slot),
			room.Folder,
			message.Data or {}
		)
	end
end

function Interior.ended(message: any)
	local room = rooms[message.Slot]
	if not room or room.Closing then
		return
	end
	room.Closing = true
	if room.Two then
		room.Two.Fall()
	end
	local wasSeen = room.Entered or room.Shell ~= nil
	if room.Shell and room.Shell.Two then
		room.Shell.Two.Fall()
	else
		uncover(room) -- it has its own way to fall
	end
	if message.Reason == "Adjourned" and wasSeen then
		Events.Titled:Fire("ADJOURNED", nil)
	end
	local world = worldOf(room.Character)
	if room.Entered and world and world.Break then
		task.spawn(try, `{room.Character}.World.Break`, world.Break, room.Folder)
	end
	task.delay(RULES.CloseSeconds, function()
		if rooms[room.Slot] == room then
			destroy(room)
		end
	end)
end

-- Two worlds in one room, each behind its owner. seam: studs from the middle towards the second owner.
function Interior.clash(slot: number, characters: { string }, seam: number, endsAt: number)
	local room = roomOf(slot)
	room.Stands = true
	if not room.Sides then
		room.Maid:Clean()
		room.Folder:ClearAllChildren()
		room.Character = nil
		local sides: { (number) -> () } = {}
		room.Sides = sides
		room.Two = TwoShells.room(room.Folder, Interior.center(slot), characters, room.Maid)
		for i, character in characters do
			local world = worldOf(character)
			world = if world and world.Side then world else PlainWorld.of(character)
			if world and world.Side then
				task.spawn(function()
					local moved = try(
						`{character}.World.Side`,
						world.Side,
						room.Folder,
						Interior.center(slot),
						if i == 1 then 1 else -1,
						room.Maid
					)
					if moved then
						table.insert(sides, moved)
						moved(-seam)
					end
				end)
			end
		end
	end
	room.Folder:SetAttribute("EndsAt", endsAt)
	if room.Two then
		room.Two.Struck(seam)
	end
	for _, moved in room.Sides :: { (number) -> () } do
		try("Side", moved, -seam) -- the second owner stands towards -z
	end
end

-- What everybody else sees of a clash: one box in two halves, and the seam where the score is.
function Interior.clashShell(slot: number, characters: { string }, at: CFrame, seam: number)
	local room = roomOf(slot)
	if not room.Shell then
		local maid = Trove.new() :: any
		local folder = Instance.new("Folder")
		folder.Name = `Shell{slot}`
		folder.Parent = home
		maid:Add(folder)
		room.Shell = { Maid = maid, Two = TwoShells.build(folder, at, characters, maid) }
		room.Characters = characters
	end
	local shell = room.Shell
	if shell and shell.Two then
		shell.Two.Struck(seam)
	end
end

-- The last seconds are played twice as fast.
local function drums(room: Room)
	local final = Config.Fight.Clash.FinalSeconds
	Sounds.music("Clash", "Clash", DRUMS_PRIORITY)
	local link = RunService.Heartbeat:Connect(function()
		local ends = room.Folder:GetAttribute("EndsAt") :: number?
		if ends and ends - workspace:GetServerTimeNow() <= final then
			Sounds.music("Clash", "ClashEnd", DRUMS_PRIORITY)
		end
	end)
	room.Drums = function()
		room.Drums = nil
		link:Disconnect()
		Sounds.music("Clash")
	end
end

-- The light of a clash is nobody's: neutral and clear, so that both halves show their own colours.
function Interior.enterClash(slot: number)
	local room = rooms[slot]
	if room and not room.Entered then
		room.Entered = true
		Light.push("Domain", {
			Ambient = Color3.fromRGB(120, 116, 126),
			OutdoorAmbient = Color3.fromRGB(120, 116, 126),
			Brightness = 1.6,
			ClockTime = 14,
			Atmosphere = false,
		})
		Events.RegionEntered:Fire("Domain")
		drums(room)
	end
end

-- What this client has standing, for DomainWatch.
function Interior.standing(): { Standing }
	local list = {}
	for slot, room in rooms do
		table.insert(list, { Slot = slot, Entered = room.Entered, Covered = room.Shell ~= nil, Closing = room.Closing })
	end
	return list
end

-- Everything of ours goes, whatever has happened: for a new body.
function Interior.leaveAll()
	for _, room in table.clone(rooms) do
		if room.Entered then
			destroy(room)
		end
	end
end

return Interior
