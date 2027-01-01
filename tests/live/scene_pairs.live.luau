--[[
	Cutscenes between everybody and everybody, seen by both players in them, one of them on a bad line: with people standing
	by, with a second scene beside it, with one of the two knocked out in the middle of each shot, and with two domains at
	once. Afterwards both must have everything back: camera, light, body, a place on the floor, their hands.
	SCENE_OWNER=<Character> plays one character's scenes; the whole file takes over an hour.
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local ONLY = process.env.SCENE_OWNER
local EVERYBODY = require("../Roster").Ids
local HERE = Vector3.new(100, 0, 100)
local STANDING = 3 -- of the root above the feet
local LOOSE = 0.6
local NEAR_CAMERA = 30 -- studs between a player's camera and their own body

return function(T)
	local arena = Arena.new({
		players = { { name = "Ann", ping = 0.06 }, { name = "Ben", ping = 0.2, jitter = 0.04, loss = 0.03 } },
		clientFps = 20,
		serverFps = 30,
	})
	arena:frames(40)
	local stage, fighters = arena.stage, arena.fighters
	local cast = Cast.find(stage)
	local ann, ben = stage:player("Ann"), stage:player("Ben")
	local scenes, domains = arena:get("Fight.Scenes"), arena:get("Fight.Domains")
	local awakenings, health = arena:get("Fight.Awakenings"), arena:get("Fight.Health")
	local config = arena:get("Shared.Config")
	arena:get("Fight.Rules").SceneSetting = function()
		return "Always" -- the second time as well: the times below are those of the full version
	end

	local function look(player: any): { [string]: any }
		local lighting = player.client:service("Lighting")
		local seen: { [string]: any } = {
			ClockTime = lighting.ClockTime,
			Brightness = lighting.Brightness,
			Fog = lighting.FogEnd,
			Effects = 0,
			Hidden = 0,
			Playing = stage:module(player, "ScenePlayer").isPlaying(),
		}
		for _, thing in lighting:GetDescendants() do
			seen.Effects += if thing:IsA("PostEffect") and thing.Enabled then 1 else 0
		end
		for _, part in player:character():GetDescendants() do
			if part:IsA("BasePart") and part.LocalTransparencyModifier > 0.5 then
				seen.Hidden += 1
			end
		end
		return seen
	end

	local function clear()
		for _, fighter in table.clone(fighters.all()) do
			if not fighter.Player then
				arena:run(function()
					fighters.remove(fighter)
				end)
			end
		end
	end

	-- Both players, facing each other. The first one is about to do something.
	local function pair(a: any, first: string, b: any, second: string): (any, any)
		clear()
		local one = cast:become(a, first, CFrame.lookAt(HERE, HERE - Vector3.zAxis))
		local two = cast:become(b, second, CFrame.lookAt(HERE - Vector3.zAxis * 7, HERE))
		arena:run(function()
			for _, fighter in { one, two } do
				fighters.endProtection(fighter)
			end
		end)
		arena:frames(40)
		return one, two
	end

	local function free(fighter: any): boolean
		return fighter.State.dead
			or (not scenes.isLocked(fighter) and not domains.of(fighter) and fighter.Arena == "Town")
	end

	-- Until nobody is in a scene or domain any more. Domains are cut short: their rules are tests/live/domains' business.
	local function settle(what: string, people: { any })
		for _ = 1, 400 do
			local done = true
			for _, fighter in people do
				done = done and free(fighter)
				local domain = domains.of(fighter)
				if domain and not scenes.isLocked(fighter) then
					arena:run(function()
						domain:Close("Test")
					end)
				end
			end
			if done then
				arena.stage:advance(1.6)
				return
			end
			arena:frames(6)
		end
		error(`{what}: somebody is still held after 40 seconds`, 2)
	end

	local function check(what: string, player: any, fighter: any, before: any)
		local function wrong(text: string)
			error(`{what}, {player.name}: {text}`, 3)
		end
		for name, value in look(player) do
			if value ~= before[name] then
				wrong(`{name} is {value}, it was {before[name]}`)
			end
		end
		local eye, body = player.client:service("Workspace").CurrentCamera.CFrame.Position, player:root().Position
		if (eye - body).Magnitude > NEAR_CAMERA then
			wrong(`the camera is {(eye - body).Magnitude} studs away`)
		elseif math.abs(fighter.Root.Position.Y - STANDING) > LOOSE then
			wrong(`stands at {fighter.Root.Position}`)
		elseif (fighter.Root.Position - body).Magnitude > 2 then
			wrong(`is at {body} on the own screen and at {fighter.Root.Position} on the server`)
		end
		local from = fighter.Root.Position
		player:script("0 W:0.5")
		arena:frames(45)
		if (fighter.Root.Position - from).Magnitude < 2 then
			wrong("can't walk")
		end
	end

	-- The scene as the game starts it. False: this character has none of this name.
	local function start(name: string, caster: any, victim: any)
		if name ~= "Domain" then
			arena:run(function()
				local owner = caster.Character.Id
				assert(scenes.play(owner, name, { caster, victim }, fighters.feet(caster), {}), "did not start")
			end)
			return
		end
		arena:run(function()
			caster.Eval.value, caster.Eval.domainRetryAt, caster.Eval.domainsOpened = config.Fight.Eval.Max, 0, 0
			awakenings.give(caster)
		end)
		assert(arena:cast(caster, "Domain", victim))
	end

	local function big(id: string): string -- what this character shows on the largest scale
		return if arena:get(`Shared.Characters.{id}`).Scenes.Domain then "Domain" else "Ultimate"
	end

	local function rest()
		arena:run(function()
			for _, fighter in fighters.all() do
				if awakenings.isAwake(fighter) then
					awakenings.stop(fighter)
				end
			end
		end)
		arena:frames(20)
	end

	for _, id in EVERYBODY do
		if ONLY and ONLY ~= id then
			continue
		end
		T.describe(id, function()
			local own = arena:get(`Shared.Characters.{id}`).Scenes
			T.it("with everybody, with people standing by and a second scene beside it", function()
				for i, other in EVERYBODY do
					for _, name in { "Finisher", big(id) } do
						-- By turns the one on the good line and the one on the bad line is the victim.
						local a, b = ann, ben
						if i % 2 == 0 then
							a, b = ben, ann
						end
						local one, two = pair(a, id, b, other)
						local before = { look(a), look(b) }
						local x, z = HERE.X, HERE.Z
						local near = arena:fighter("Dummy", x + 5, z - 4, HERE)
						local third = arena:fighter(other, x + 75, z, HERE)
						local fourth = arena:fighter(id, x + 75, z - 7, HERE)
						arena:frames(20)
						local stood = near.Root.Position
						local what = `{id}'s {name} on {other}`
						start(name, one, two)
						arena:run(function()
							scenes.play(other, "Finisher", { third, fourth }, fighters.feet(third), {})
						end)
						arena:frames(30)
						settle(what, { one, two, third, fourth, near })
						if name == "Finisher" and (near.Root.Position - stood).Magnitude > 1 then
							error(`{what}: the one standing by was moved to {near.Root.Position}`)
						end
						rest()
						check(what, a, one, before[1])
						check(what, b, two, before[2])
					end
				end
			end)
			T.it("one of the two is knocked out in the middle of any shot", function()
				local shots = stage:module(ann, `Characters.{id}.Scenes`)
				local round = 0
				for _, name in { "Finisher", big(id) } do
					local at, last = 0, own[name].Full
					for _, shot in shots[name].Shots do
						local when = at + shot.Seconds / 2
						at += shot.Seconds
						if when > last then
							break
						end
						round += 1
						local other = EVERYBODY[round % #EVERYBODY + 1]
						local one, two = pair(ann, id, ben, other)
						local before = { look(ann), look(ben) }
						local falls = if round % 2 == 0 then one else two
						local what =
							string.format("%s's %s on %s, %s falls after %.1f s", id, name, other, falls.Name, when)
						start(name, one, two)
						arena.stage:advance(when)
						arena:run(function()
							health.take(falls, math.huge, "Reset", true) -- as the game does it: nobody falls who is still alive
							health.fall(falls, nil, "Reset")
						end)
						arena:frames(30)
						settle(what, { one, two })
						rest()
						if falls == one then
							check(what, ben, two, before[2])
						else
							check(what, ann, one, before[1])
						end
					end
				end
				print(`    {id}: knocked out in {round} shots`)
			end)
			if own.Domain then
				T.it("against every other domain", function()
					for _, other in EVERYBODY do
						if not arena:get(`Shared.Characters.{other}`).Scenes.Domain then
							continue
						end
						for _, fought in { true, false } do
							local one, two = pair(ann, id, ben, other)
							local before = { look(ann), look(ben) }
							local what = `{id}'s domain against {other}'s{if fought then "" else ", nobody wins"}`
							cast:clash(one, two, fought)
							arena.stage:advance(if fought then 2 else 1)
							settle(what, { one, two })
							rest()
							check(what, ann, one, before[1])
							check(what, ben, two, before[2])
						end
					end
				end)
			end
		end)
	end

	T.it("nothing went wrong on the way", function()
		T.eq(table.concat(arena:errors(), "\n"), "")
	end)
end
