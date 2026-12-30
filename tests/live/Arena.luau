--[[
	A fight without players, for the live tests: the real server and one watching client, run by tools/viewer.
	Fighters stand on the empty map; the test starts their moves itself. map = true builds the whole town, which takes longer.

	Most of the time goes into the pictures of the client. On a busy machine LIVE_FPS=15 in front of `lune run` makes it draw
	fewer; the server keeps its sixty steps a second. Much slower and the client's body falls through the floor.
]]

local process = require("@lune/process")

local roblox = require("@lune/roblox")

local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local Arena = {}
Arena.__index = Arena

function Arena.new(options: { [string]: any }?): any
	local o = table.clone(
		options or { players = { { name = "Watcher", fps = tonumber(process.env.LIVE_FPS) } }, ping = 0.05 }
	)
	o.set = o.set or if o.map then {} else { "Place.Empty=true" }
	local stage = Stage.new(o)
	local self = setmetatable({ stage = stage, server = stage.server }, Arena)
	self.fighters = self:get("Fight.Fighters")
	self.moves = self:get("Fight.Moves")
	return self
end

-- The server's own copy of a module.
function Arena:get(name: string): any
	local module = self.stage:module("server", name)
	assert(module, `the server has no module {name}`)
	return module
end

-- Runs code as if it stood in a server script. Returns what it returns; it must not wait.
function Arena:run(fn: () -> ...any): ...any
	local results: { any }, problem = {}, nil
	self.server.scheduler:spawn(function()
		local all = table.pack(pcall(fn))
		if all[1] then
			results = { table.unpack(all, 2, all.n) }
		else
			problem = all[2]
		end
	end)
	if problem then
		error(problem, 2)
	end
	return table.unpack(results)
end

-- x, z: where the feet stand. They look along -z unless `toward` says otherwise.
function Arena:fighter(character: string, x: number, z: number, toward: any?): any
	local at = Vector3.new(x, self.floor or 0, z)
	local look = toward or at - Vector3.zAxis
	if toward and Vector3.new(toward.X - x, 0, toward.Z - z).Magnitude < 1 then
		look = Vector3.new(toward.X, at.Y, toward.Z) -- looking up at somebody this close means lying in the floor
	end
	return self:run(function()
		return self.fighters.spawn({ Character = character, At = CFrame.lookAt(at, look), Name = "Test" })
	end)
end

-- Starts a move at once, looking at `target` or straight ahead. Returns ok and the reason if not.
function Arena:cast(fighter: any, moveId: string, target: any?): (boolean, string?)
	return self:run(function()
		local from = fighter.Root.Position
		local look = fighter.Root.CFrame.LookVector
		if target then
			local to = target.Root.Position - from
			look = Vector3.new(to.X, 0, to.Z).Unit
		end
		fighter.Aim = { Look = look, Point = from + look * 60, Move = Vector3.zero, Locked = false, Target = target }
		return self.moves.start(fighter, moveId, fighter.Aim)
	end)
end

function Arena:frames(count: number)
	self.stage:advance(count / 60)
end

-- Runs until the fighter has nothing left to do, at most so many frames. Returns how many it took.
function Arena:finish(fighter: any, most: number?): number
	for frame = 1, most or 600 do
		if not fighter.Cast then
			return frame - 1
		end
		self:frames(1)
	end
	error(`{fighter.Cast.MoveId} never ended`, 2)
end

-- Every script error so far, on any machine.
function Arena:errors(): { string }
	local list = {}
	local machines = { self.server }
	for _, player in self.stage.players do
		table.insert(machines, player.client)
	end
	for _, machine in machines do
		for _, entry in machine.logs do
			if entry.level == "error" or entry.level == "warn" then
				table.insert(list, `[{machine.name}] {entry.text}`)
			end
		end
	end
	return list
end

return Arena
