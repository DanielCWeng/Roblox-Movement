--[[
	Cast: puts fighters of a chosen character on the map and starts scenes, through the game's own server modules
	(Fight.Fighters, Fight.Scenes, Fight.Domains, Fight.Awakenings; see docs/v3/ARCHITECTURE.md).

	Cast.find(stage) returns nil when the game has no Fighters module, as before v3.
]]
local roblox = require("@lune/roblox")

local Instances = require("./Instances")

local PROPS = Instances.Fields.props
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local Cast = {}
Cast.__index = Cast

function Cast.find(stage: any): any?
	local fighters = stage:module("server", "Fight.Fighters")
	if type(fighters) ~= "table" or type(fighters.spawn) ~= "function" then
		return nil
	end
	return setmetatable({ stage = stage, fighters = fighters }, Cast)
end

-- Runs on the server, as the game's own code would. Errors are reported like any script's.
function Cast:onServer(fn: (...any) -> any, ...: any): any
	local result
	local arguments = table.pack(...)
	self.stage.server.scheduler:spawn(function()
		result = fn(table.unpack(arguments, 1, arguments.n))
	end)
	return result
end

function Cast:spawn(settings: { [string]: any }): any
	settings.SafeSeconds = 0
	return self:onServer(self.fighters.spawn, settings) or error("Fighters.spawn gave nobody back, see above", 0)
end

function Cast:of(player: any): any
	return self:onServer(self.fighters.ofPlayer, player.client.serverPlayer)
end

-- Where a fighter's feet are, looking the way they look.
function Cast:feet(fighter: any): any
	local root = fighter.Root[PROPS].CFrame
	local height = fighter.Humanoid.HipHeight + fighter.Root.Size.Y / 2
	return root * CFrame.new(0, -height, 0)
end

-- Past the title and "Who do you want to play first?": nobody is there to answer it.
local function play(self: any, player: any)
	local sessions = self.stage:module("server", "Modes.Sessions")
	if sessions then
		self:onServer(function()
			local session = sessions.of(player.client.serverPlayer)
			if session and session.Phase ~= "Playing" then
				sessions.setPhase(session, "Playing")
			end
		end)
	end
end

-- The player's fighter, as this character. Without one it stays who it is.
function Cast:become(player: any, character: string?, at: any?): any
	play(self, player)
	local current = self:of(player)
	if current and not at and (character == nil or current.Character.Id == character) then
		return current
	end
	return self:spawn({
		Player = player.client.serverPlayer,
		Character = character or (current and current.Character.Id) or error(`{player.name} needs a --character`, 0),
		At = at or self:feet(current),
	})
end

-- Somebody to hit: a fighter without a player, `studs` in front of these feet and facing them.
function Cast:opponent(feet: any, studs: number, character: string, name: string?): any
	return self:spawn({
		Character = character,
		Name = name or "Dummy",
		At = feet * CFrame.new(0, 0, -studs) * CFrame.Angles(0, math.pi, 0),
	})
end

function Cast:fillMeter(fighter: any)
	local config = self.stage:module("server", "Shared.Config")
	local full = config and config.Fight and config.Fight.Eval and config.Fight.Eval.Max or 100
	fighter.Eval.value = full
	if fighter.Character.Meter == "Score" then
		fighter.Score = fighter.Character.Passive.Params.PointsToAwaken
	end
	fighter.Model:SetAttribute("Eval", full)
	-- Their own screen refuses G until it has heard of it.
	self:onServer(self.stage:module("server", "Fight.Awakenings").tell, fighter)
end

function Cast:awaken(fighter: any)
	self:onServer(self.stage:module("server", "Fight.Awakenings").give, fighter)
end

-- Two domains meet, as they do when two people press at the same time. With `fought`, the first one has already won.
function Cast:clash(first: any, second: any, fought: boolean)
	self:onServer(function()
		local room = self.stage:module("server", "Fight.Interiors").open()
		self.stage:module("server", "Fight.Domains").Meet(first, second, room)
	end)
	if not fought then
		return
	end
	local rules = self.stage:module("server", "Shared.Config").Fight.Clash
	local clash = self.stage:module("server", "Fight.Clash")
	self.stage:advance(6) -- the opening, and the hands are free again
	for _ = 1, rules.HitsToWin do
		if clash.of(first) then
			self:onServer(function()
				self.stage:module("server", "Events").HitLanded:Fire({
					Attacker = first,
					Victim = second,
					MoveId = "M1_1",
					Outcome = "Hit",
					Damage = 0,
					Hit = {},
					Move = {},
				})
			end)
		end
	end
end

--[[
	Plays a scene and returns the server time at which it began. `viewer` is who the camera belongs to: "Caster",
	"Victim" or "Watcher". The server's own way in is tried first; when nothing plays on the player's screen, or when
	`direct` is set, the clients get the message they would have got, which shows the pictures but moves nobody.
]]
function Cast:play(
	player: any,
	scene: {
		Owner: string,
		Name: string,
		Fighters: { any },
		Viewer: string,
		Short: boolean,
		direct: boolean,
	}
): number
	local caster = scene.Fighters[1]
	local origin = self:feet(caster)
	local screen = self.stage:module(player, "ScenePlayer")
	local began = self.stage:now()
	local town = self.stage:module("server", "Modes.Town")
	if town then
		town.Forbids.Offer = nil -- nobody here answers whether they want the lesson, and until then nobody may touch them
	end
	for _, fighter in scene.Fighters do -- a body that has just appeared can't be drawn into anything
		self:onServer(self.fighters.protect, fighter, 0)
	end
	self.stage:advance(1 / 60)
	if not scene.direct then
		if scene.Name == "Domain" then
			local awakenings = self.stage:module("server", "Fight.Awakenings")
			self:fillMeter(caster)
			self:onServer(awakenings.give, caster)
			self:onServer(awakenings.press, caster)
		elseif scene.Name == "Awakening" then
			self:fillMeter(caster)
			self:onServer(self.stage:module("server", "Fight.Awakenings").press, caster)
		elseif scene.Owner == "Shared" and string.find(scene.Name, "^Clash") then
			self:clash(caster, scene.Fighters[2], scene.Name == "ClashEnd")
			began = self.stage:now()
		else
			local scenes = self.stage:module("server", "Fight.Scenes")
			self:onServer(scenes.play, scene.Owner, scene.Name, scene.Fighters, origin)
		end
		-- The caster sees it at once, everybody else only when the world changes.
		for _ = 1, if scene.Name == "Domain" and scene.Viewer ~= "Caster" then 90 else 2 do
			self.stage:advance(1 / 60)
			if screen and screen.isPlaying() then
				return began
			end
		end
		if scene.Viewer == "Watcher" then
			return began -- nothing takes a watcher's screen
		end
		print("the server did not start this scene; showing the clients' half of it")
	end
	local ids = {}
	for i, fighter in scene.Fighters do
		ids[i] = fighter.Id
	end
	began = self.stage:now()
	self:onServer(self.stage:module("server", "Shared.Net").tell, "Scene", { player.client.serverPlayer }, {
		Kind = "Play",
		Scene = 1000,
		Owner = scene.Owner,
		Name = scene.Name,
		Cast = ids,
		Origin = origin,
		At = self.stage.server:service("Workspace"):GetServerTimeNow(),
		Short = scene.Short,
		Viewer = scene.Viewer,
		Domain = if scene.Name == "Domain" then 1 else nil,
	})
	return began
end

-- Marks on the circle where victims stand: the first straight ahead, the others beside it.
function Cast.mark(feet: any, index: number, count: number, radius: number): any
	local side = if index % 2 == 0 then 1 else -1
	local angle = if count > 1 then math.rad(22) * (index // 2) * side else 0
	local at = feet * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -radius)
	return CFrame.lookAt(at.Position, Vector3.new(feet.X, at.Y, feet.Z))
end

return Cast
