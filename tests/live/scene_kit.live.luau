--[[
	The end of scenes and the signature cuts, watched frame by frame on the client of somebody in them: the view comes back
	to where it was without a jump and without flying through the sky, the doubles are gone, nothing is locked, a cut plays
	when it should and not again right away, and the calm setting shows no bright picture.
	SCENE_OWNER=<Character> runs one character's scenes.
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local ONLY = process.env.SCENE_OWNER
local STEP_STUDS = 9 -- a camera that isn't cutting moves less than this in a frame
local OFF_DEGREES = 12 -- the look afterwards against the look before

return function(T)
	local arena = Arena.new()
	local scenes = arena:get("Fight.Scenes")
	local cuts = arena:get("Fight.Cuts")
	local watcher = arena.stage:player()
	local screen = arena.stage:module(watcher, "ScenePlayer")
	local cast = Cast.find(arena.stage)

	local function camera(): any
		return watcher.client:service("Workspace").CurrentCamera
	end

	local function own(): any
		for _, fighter in arena.fighters.all() do
			if fighter.Player then
				return fighter
			end
		end
		error("nobody has joined")
	end

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			if not fighter.Player then
				arena:run(function()
					arena.fighters.remove(fighter)
				end)
			end
		end
		arena:run(function()
			arena.fighters.place(own(), CFrame.new(100, 0, 100))
			arena.fighters.endProtection(own())
		end)
		arena:frames(90)
	end

	-- Figures on the screen of the watcher that aren't fighters: the doubles of a scene that can be seen.
	local function doubles(): number
		local count = 0
		for _, thing in watcher.client:service("Workspace"):GetDescendants() do
			if thing.Name == "HumanoidRootPart" and thing.Parent and thing.Parent:FindFirstChild("Head") then
				local head = thing.Parent.Head
				local near = (head.Position - own().Root.Position).Magnitude < 80
				local fighter = false
				for _, f in arena.fighters.all() do
					fighter = fighter or f.Model.Name == thing.Parent.Name
				end
				if near and not fighter and head.Transparency < 1 and head.LocalTransparencyModifier < 1 then
					count += 1
				end
			end
		end
		return count
	end

	-- Plays the scene and says how the way back was: { Turn, Jump, High, Doubles }.
	local function watch(owner: string, name: string, people: { any }, seconds: number): any
		local before = camera().CFrame
		arena:run(function()
			assert(scenes.play(owner, name, people, arena.fighters.feet(people[1]), { Short = false }), "did not start")
		end)
		arena.stage:advance(math.max(0.2, seconds - 0.6))
		local seen = { Jump = 0, High = 0, Doubles = 0, Cuts = 0 }
		local last = camera().CFrame
		local over = 0
		for _ = 1, 240 do
			arena:frames(1)
			local now = camera().CFrame
			if not screen.isPlaying() then
				over += 1
				local step = (now.Position - last.Position).Magnitude
				if step > STEP_STUDS then
					seen.Cuts += 1
					seen.Jump = math.max(seen.Jump, step)
				end
				seen.High = math.max(seen.High, now.Position.Y - own().Root.Position.Y)
				if over > 1 then
					seen.Doubles = math.max(seen.Doubles, doubles())
				end
				if over > 60 then
					break
				end
			end
			last = now
		end
		assert(over > 0, "the scene never ended")
		seen.Turn = math.deg(math.acos(math.clamp(camera().CFrame.LookVector:Dot(before.LookVector), -1, 1)))
		return seen
	end

	-- Has to stay the first one: any other scene before it would hide what it looks for.
	T.it("a signature cut may be the first scene of somebody's life", function()
		cast:become(watcher, "Gotham")
		clear()
		local other = arena:fighter("Magnus", 100, 94, Vector3.new(100, 0, 100))
		arena:frames(20)
		local scene = arena:run(function()
			return cuts.play("Answer", own(), other)
		end)
		T.truthy(scene, "no cut")
		arena.stage:advance(arena:get("Shared.Characters.Gotham").Scenes.Answer.Full + 0.5)
		T.eq(scenes.isLocked(own()), false)
	end)

	T.it("every shot has its staging: without it one sees somebody stand there", function()
		local parts = arena.stage:module(watcher, "Client.Characters")
		for _, owner in { "Gotham", "Magnus", "Fischer", "Hikaru", "Witty", "Niemann" } do
			local shotsOf, stages = parts.part(owner, "Scenes"), parts.part(owner, "Stage")
			for name, scene in shotsOf do
				for _, shot in scene.Shots do
					local staged = stages[name] and stages[name][shot.Name]
					T.truthy(shot.Name == "Hand back" or staged, `{owner}.{name}: nobody stages "{shot.Name}"`)
				end
			end
		end
	end)

	T.describe("the way back", function()
		for _, owner in { "Shared", "Gotham", "Magnus", "Fischer", "Hikaru", "Witty", "Niemann", "Polgar", "Pigeon" } do
			if ONLY and ONLY ~= owner then
				continue
			end
			local character = if owner == "Shared" then "Gotham" else owner
			local timings = if owner == "Shared"
				then { Collide = arena:get("Shared.Config").Fight.Scenes.Shared.Collide }
				else arena:get(`Shared.Characters.{owner}`).Scenes
			for name, timing in timings do
				-- Domains are opened by their own code; tests/live/scenes.live.luau plays those.
				if name == "Domain" or name == "BreakIn" or name == "Round" then
					continue
				end
				T.it(`{owner}'s {name} gives the view back`, function()
					cast:become(watcher, character)
					arena:frames(30)
					clear()
					local people = { own() }
					if name ~= "Awakening" and name ~= "Victory" then
						people[2] = arena:fighter("Gotham", 100, 95, Vector3.new(100, 0, 100))
						arena:frames(20)
					end
					local seen = watch(owner, name, people, timing.Full)
					print(
						string.format(
							"    %s.%s: off by %.0f degrees, %d cuts (%.0f studs), %.1f studs above him at most, %d doubles",
							owner,
							name,
							seen.Turn,
							seen.Cuts,
							seen.Jump,
							seen.High,
							seen.Doubles
						)
					)
					T.truthy(seen.Turn < OFF_DEGREES, `the view is off by {seen.Turn} degrees`)
					T.truthy(seen.Cuts <= 1, `{seen.Cuts} jumps after the end`)
					T.truthy(seen.High < 20, `{seen.High} studs above the ground`)
					T.eq(seen.Doubles, 0)
					T.eq(scenes.isLocked(own()), false)
				end)
			end
		end
	end)

	if ONLY and ONLY ~= "Shared" then
		return
	end

	T.describe("signature cuts", function()
		local function two(): (any, any)
			cast:become(watcher, "Gotham")
			clear()
			local a = own()
			local b = arena:fighter("Magnus", 100, 95, Vector3.new(100, 0, 100))
			arena:frames(20)
			return a, b
		end

		T.it("two awakened fighters collide once, and are thrown apart", function()
			local a, b = two()
			arena:run(function()
				for _, fighter in { a, b } do
					arena:get("Fight.Awakenings").give(fighter)
				end
			end)
			arena:frames(20)
			assert(arena:cast(b, "M1_1", a))
			local clashed = false
			for _ = 1, 40 do
				arena:frames(1)
				clashed = arena:run(function()
					return cuts.clash(a, b, "M1_1")
				end)
				if clashed then
					break
				end
			end
			T.truthy(clashed, "no collision")
			T.eq(scenes.isLocked(a), true)
			arena.stage:advance(arena:get("Shared.Config").Fight.Scenes.Shared.Collide.Full + 0.5)
			T.eq(scenes.isLocked(a), false)
			T.truthy((a.Root.Position - b.Root.Position).Magnitude > 9, "they weren't thrown apart")
			local again = arena:run(function()
				return cuts.play("Collide", a, b) ~= nil
			end)
			T.eq(again, false)
		end)

		T.it("a third fighter close by means no cut", function()
			local a, b = two()
			arena.stage:advance(arena:get("Shared.Config").Fight.Cuts.SameEverySeconds)
			arena:fighter("Witty", 110, 95, Vector3.new(100, 0, 100))
			arena:frames(10)
			local played = arena:run(function()
				return cuts.play("Collide", a, b) ~= nil
			end)
			T.eq(played, false)
		end)
	end)

	-- The sheet of an impact frame: thin, glowing, wider than the view and right in front of the lens.
	local function paper(): any
		local eye = camera().CFrame.Position
		for _, thing in watcher.client:service("Workspace"):GetDescendants() do
			if
				thing:IsA("BasePart")
				and thing.Size.X > 4
				and thing.Size.Z < 0.01
				and (thing.Position - eye).Magnitude < 3
			then
				return thing
			end
		end
		return nil
	end

	-- Frames in which the caster of a parry's cut has opaque paper before them, and how bright the brightest was.
	local function papers(): (number, number)
		cast:become(watcher, "Gotham")
		clear()
		local other = arena:fighter("Magnus", 100, 95, Vector3.new(100, 0, 100))
		arena:frames(20)
		arena:run(function()
			local place = arena.fighters.feet(own())
			assert(scenes.play("Gotham", "Answer", { own(), other }, place, { Short = false }), "did not start")
		end)
		local count, brightest = 0, 0
		for _ = 1, 80 do
			arena:frames(1)
			local sheet = paper()
			if sheet and sheet.Transparency < 0.1 then
				count += 1
				brightest = math.max(brightest, sheet.Color.R, sheet.Color.G, sheet.Color.B)
			end
		end
		return count, brightest
	end

	T.it("impact frames stand long enough to be seen, and none with bright flashes off", function()
		local shown, brightest = papers()
		T.truthy(shown >= 12, `paper in {shown} frames`)
		T.truthy(brightest > 0.8, `the brightest is {brightest}`)
		local settings = arena.stage:module(watcher, "Modes.Settings")
		settings.set("Flashes", false)
		shown = papers()
		settings.set("Flashes", true)
		T.eq(shown, 0)
	end)

	T.it("a stranger in front of the camera is out of the picture, and back afterwards", function()
		cast:become(watcher, "Gotham")
		clear()
		local stranger = arena:fighter("Magnus", 100, 95.5, Vector3.new(100, 0, 100))
		arena:frames(20)
		local mine: any
		for _, thing in watcher.client:service("Workspace"):GetDescendants() do
			if thing.Name == stranger.Model.Name and thing:FindFirstChild("Head") then
				mine = thing
			end
		end
		assert(mine, "the stranger isn't on this client")
		T.eq(mine.Head.LocalTransparencyModifier, 0)
		arena:run(function()
			local place = arena.fighters.feet(own())
			assert(scenes.play("Gotham", "Awakening", { own() }, place, { Short = false }), "did not start")
		end)
		arena.stage:advance(0.4)
		T.eq(mine.Head.LocalTransparencyModifier, 1)
		arena.stage:advance(arena:get("Shared.Characters.Gotham").Scenes.Awakening.Full + 0.5)
		T.eq(mine.Head.LocalTransparencyModifier, 0)
	end)

	T.it("nothing went wrong on the way", function()
		T.eq(table.concat(arena:errors(), "\n"), "")
	end)
end
