--[[
	Scenes that are broken off: somebody leaves or is knocked out in the middle of any shot, and the player who is still
	there must get everything back: camera, light, body, hands. Then a full server, all fighting at once.
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Roster = require("../Roster")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local STEP = tonumber(process.env.SCENE_STEP) or 0.9 -- seconds between two places to break it off
local ONLY = process.env.SCENE_OWNER -- one character at a time: the whole file takes over an hour

return function(T)
	local arena = Arena.new()
	local scenes = arena:get("Fight.Scenes")
	local watcher = arena.stage:player()
	local screen = arena.stage:module(watcher, "ScenePlayer")
	local lighting = watcher.client:service("Lighting")

	arena:get("Fight.Rules").SceneSetting = function()
		return "Always" -- the second time as well: a short version has fewer places to break it off, a cut has none
	end

	local function own(): any
		for _, fighter in arena.fighters.all() do
			if fighter.Player then
				return fighter
			end
		end
		error("nobody has joined")
	end

	local function become(character: string)
		Cast.find(arena.stage):become(watcher, character)
		arena:frames(30)
	end

	local function remove(fighter: any)
		arena:run(function()
			arena.fighters.remove(fighter)
		end)
	end

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			if not fighter.Player then
				remove(fighter)
			end
		end
		arena:run(function()
			arena.fighters.place(own(), CFrame.new(100, 0, 100))
			arena.fighters.endProtection(own())
		end)
		arena:frames(150)
	end

	-- What a scene changes on the screen of whoever is in it.
	local function look(): { [string]: any }
		local seen: { [string]: any } = {
			ClockTime = lighting.ClockTime,
			Brightness = lighting.Brightness,
			Ambient = tostring(lighting.OutdoorAmbient),
			Fog = lighting.FogEnd,
			Effects = 0,
			Hidden = 0,
			Playing = screen.isPlaying(),
			Locked = scenes.isLocked(own()),
			Arena = own().Arena,
		}
		for _, thing in lighting:GetDescendants() do
			seen.Effects += if thing:IsA("PostEffect") and thing.Enabled then 1 else 0
		end
		for _, part in watcher:character():GetDescendants() do
			if part:IsA("BasePart") and part.LocalTransparencyModifier > 0.5 then
				seen.Hidden += 1
			end
		end
		return seen
	end

	local function same(before: any, what: string)
		for name, value in look() do
			if value ~= before[name] then
				error(`{what}: {name} is {value}, it was {before[name]}`, 2)
			end
		end
	end

	local function start(scene: any, caster: any, victim: any)
		if scene.Name == "Domain" then
			arena:run(function()
				arena:get("Fight.Awakenings").give(caster)
			end)
			assert(arena:cast(caster, "Domain", victim))
			return
		end
		arena:run(function()
			local cast = if scene.Alone then { caster } else { caster, victim }
			local options = { Short = scene.Short }
			assert(scenes.play(scene.Owner, scene.Name, cast, arena.fighters.feet(caster), options), "did not start")
		end)
	end

	T.describe("live scenes", function()
		for _, scene in
			{
				{ Owner = "Gotham", Name = "Finisher" },
				{ Owner = "Gotham", Name = "Awakening", Alone = true },
				{ Owner = "Shared", Name = "DoubleKingWalk" },
				{ Owner = "Shared", Name = "Collide" },
				{ Owner = "Gotham", Name = "Strike" },
				{ Owner = "Gotham", Name = "LastHit" },
				{ Owner = "Magnus", Name = "LastHit" },
				{ Owner = "Fischer", Name = "LastHit" },
				{ Owner = "Fischer", Name = "Strike" },
				{ Owner = "Gotham", Name = "Domain" },
				{ Owner = "Fischer", Name = "Ultimate" },
				{ Owner = "Fischer", Name = "Awakening", Alone = true },
				{ Owner = "Fischer", Name = "BreakIn" },
				{ Owner = "Fischer", Name = "Finisher" },
				{ Owner = "Hikaru", Name = "Finisher" },
				{ Owner = "Hikaru", Name = "Awakening", Alone = true },
				{ Owner = "Hikaru", Name = "Domain" },
				{ Owner = "Witty", Name = "Finisher" },
				{ Owner = "Witty", Name = "Awakening", Alone = true },
				{ Owner = "Witty", Name = "Domain" },
				{ Owner = "Niemann", Name = "Finisher" },
				{ Owner = "Niemann", Name = "Round" },
				{ Owner = "Niemann", Name = "Awakening" },
				{ Owner = "Niemann", Name = "Domain" },
				{ Owner = "Magnus", Name = "Finisher" },
				{ Owner = "Magnus", Name = "Awakening", Alone = true },
				{ Owner = "Magnus", Name = "Domain" },
				{ Owner = "Polgar", Name = "Finisher" },
				{ Owner = "Polgar", Name = "Twelve" },
				{ Owner = "Polgar", Name = "Awakening", Alone = true },
				{ Owner = "Polgar", Name = "Domain" },
				{ Owner = "Tal", Name = "Finisher" },
				{ Owner = "Tal", Name = "Awakening", Alone = true },
				{ Owner = "Tal", Name = "Domain" },
				{ Owner = "Gukesh", Name = "Finisher" },
				{ Owner = "Gukesh", Name = "Awakening", Alone = true },
				{ Owner = "Gukesh", Name = "Domain" },
				{ Owner = "Botez", Name = "Finisher" },
				{ Owner = "Botez", Name = "InTurns" },
				{ Owner = "Botez", Name = "Awakening", Alone = true },
				{ Owner = "Botez", Name = "Domain" },
				{ Owner = "Anna", Name = "Finisher" },
				{ Owner = "Anna", Name = "Awakening", Alone = true },
				{ Owner = "Anna", Name = "Strike" },
				{ Owner = "Anna", Name = "Domain" },
				{ Owner = "Pigeon", Name = "Finisher" },
				{ Owner = "Pigeon", Name = "Awakening", Alone = true },
				{ Owner = "Pigeon", Name = "Domain" },
			} :: { any }
		do
			if ONLY and scene.Owner ~= ONLY then
				continue
			end
			local timings: any = if scene.Owner == "Shared"
				then arena:get("Shared.Config").Fight.Scenes.Shared
				else arena:get(`Shared.Characters.{scene.Owner}`).Scenes
			scene.Seconds = timings[scene.Name].Full
			T.it(`{scene.Owner}'s {scene.Name} can be broken off anywhere`, function()
				local character = if scene.Owner == "Shared" then "Gotham" else scene.Owner
				become(character)
				clear()
				local before = look()
				local round = 0
				local at = 0.3
				while at < scene.Seconds do
					for _, role in if scene.Alone then { "Watcher" } else { "Caster", "Victim" } do
						round += 1
						local other = arena:fighter(character, 100, 92, Vector3.new(100, 0, 100))
						arena:frames(20)
						local caster, victim = own(), other
						if role ~= "Caster" then
							caster, victim = other, own()
						end
						start(scene, caster, victim)
						arena.stage:advance(at)
						remove(other)
						arena.stage:advance(1.5)
						-- A domain without a victim runs on alone: its scene has to end first.
						for _ = 1, 60 do
							local domain = arena:get("Fight.Domains").of(own())
							if domain and not scenes.isLocked(own()) then
								arena:run(function()
									domain:Close("Test")
								end)
							elseif not domain and not scenes.isLocked(own()) and own().Arena == "Town" then
								break
							end
							arena:frames(12)
						end
						arena:run(function()
							if arena:get("Fight.Awakenings").isAwake(own()) then
								arena:get("Fight.Awakenings").stop(own())
							end
							arena.fighters.place(own(), CFrame.new(100, 0, 100))
							arena.fighters.endProtection(own())
						end)
						arena.stage:advance(1.2)
						same(before, string.format("%s, the other one gone after %.1f s", role, at))
					end
					at += STEP
				end
				print(`    {scene.Owner}'s {scene.Name}: broken off {round} times`)
				T.truthy(round >= 1)
			end)
		end

		for _, character in Roster.Ids do
			if ONLY and character ~= ONLY then
				continue
			end
			T.it(`twenty of {character} fighting stay inside the limits for effects`, function()
				become(character)
				clear()
				local limits = arena:get("Shared.Config").Art.Limits.High
				local pool, paper = arena.stage:module(watcher, "Fx.Pool"), arena.stage:module(watcher, "Fx.Paper")
				local scars = arena.stage:module(watcher, "World.Scars")
				local rubble = arena.stage:module(watcher, "World.Rubble")
				local all = {}
				for i = 1, 20 do
					local angle = i / 20 * math.pi * 2
					local at = Vector3.new(100 + math.cos(angle) * 14, 0, 100 + math.sin(angle) * 14)
					all[i] = arena:fighter(character, at.X, at.Z, Vector3.new(100, 0, 100))
				end
				arena:frames(30)
				local mostParts, mostPaper, mostMap = 0, 0, 0
				for round = 1, 12 do
					for i, fighter in all do
						arena:run(function()
							fighter.State.hp = fighter.State.maxHp
						end)
						if not fighter.Cast then
							arena:cast(fighter, fighter.Slots[(i + round) % 4 + 1], all[(i + 9) % 20 + 1])
						end
					end
					for _ = 1, 10 do
						arena:frames(3)
						-- Craters, cracks and rubble are drawn with the same parts and have limits of their own (docs/v3/ART.md).
						local map = scars.count() + rubble.count()
						mostMap = math.max(mostMap, map)
						mostParts = math.max(mostParts, pool.used() - map)
						mostPaper = math.max(mostPaper, paper.count())
					end
				end
				print(
					`    most at once: {mostParts} parts for effects, {mostPaper} squares of paper, {mostMap} pieces of the map`
				)
				T.truthy(mostPaper <= limits.LooseSquares, `{mostPaper} squares`)
				-- Everybody at the same moment: new effects are small by then, the first ones are not.
				T.truthy(mostParts <= limits.Parts * 2, `{mostParts} parts`)
				clear()
				arena.stage:advance(4)
				-- Craters and cracks stay longer.
				local left = pool.used() - scars.count()
				T.truthy(left < 20, `{left} parts never came back`)
			end)
		end

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end
