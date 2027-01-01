--[[
	What a scene's camera makes of the place it plays in and of the screen it is shown on: nobody is cut off, nothing stands in
	front of anybody, and the camera is never in somebody's clothes.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local deviceNamed = require("../../tools/viewer/lib/Devices")
local Stage = require("../../tools/viewer/lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local EVERY = 0.1 -- seconds between two looks
local HALF_BODY = 1.2 -- studs from the middle to the side
local AMONG_CLOTHES = 3 -- studs from the middle of somebody; the close-ups themselves go as near as 3.3

type Look = { t: number, camera: any, fov: number, aspect: number, people: { any }, hidden: { any } }

return function(T: any)
	--[[
		Plays an awakening as the one it belongs to sees it. things: { size, at }, solid, on the map, at being measured from
		where the scene begins. Gives what one sees every tenth of a second.
	]]
	local function watch(character: string, device: string, things: { { any } }?): ({ Look }, any, { any })
		local stage = Stage.new({ ping = 0, screen = deviceNamed(device), set = { "Place.Empty=true" } })
		local cast, player = Cast.find(stage), stage:player()
		local fighter = cast:become(player, character, CFrame.new(0, 0, 0))
		stage:advance(0.8)
		local feet = cast:feet(fighter)
		local made = {}
		for i, thing in things or {} do
			local model, part = stage.server.Instance.new("Model"), stage.server.Instance.new("Part")
			model.Name = `Statue{i}`
			part.Anchored, part.Size, part.CFrame = true, thing[1], feet * CFrame.new(thing[2])
			part.Parent = model
			model.Parent = stage.server:service("Workspace")
			made[i] = model.Name
		end
		stage:advance(0.3)
		local space = player.client:service("Workspace")
		local screens = stage:module(player, "ScenePlayer")
		cast:play(player, {
			Owner = character,
			Name = "Awakening",
			Fighters = { fighter },
			Viewer = "Caster",
			Short = false,
			direct = false,
		})
		local looks: { Look } = {}
		local parts = {}
		for i, name in made do
			parts[i] = space:FindFirstChild(name):GetChildren()[1]
		end
		for i = 0, 100 do
			stage:advance(EVERY)
			if not screens.canSkip() then
				break
			end
			local camera = space.CurrentCamera
			local people, hidden = {}, {}
			for _, item in space.Scenes:FindFirstChild(`{character}Awakening`):GetDescendants() do
				if item.Name == "HumanoidRootPart" then
					table.insert(people, item.Position)
				end
			end
			for k, part in parts do
				hidden[k] = part.LocalTransparencyModifier == 1
			end
			looks[i + 1] = {
				t = i * EVERY,
				camera = camera.CFrame,
				fov = camera.FieldOfView,
				aspect = camera.ViewportSize.X / camera.ViewportSize.Y,
				people = people,
				hidden = hidden,
			}
		end
		stage:advance(1)
		return looks, stage, parts
	end

	-- In the picture from shoulder to shoulder; and nil if they are nowhere near it.
	local function isIn(look: Look, at: any, half: number): boolean?
		local seen = look.camera:PointToObjectSpace(at)
		if seen.Magnitude > 60 or seen.Z > -1 then
			return nil
		end
		local wide = math.tan(math.rad(look.fov / 2)) * look.aspect * -seen.Z
		return math.abs(seen.X) + half <= wide
	end

	local function clothes(look: Look)
		for _, at in look.people do
			local away = (look.camera.Position - at).Magnitude
			T.truthy(away > AMONG_CLOTHES, `{math.round(away * 10) / 10} studs from somebody after {look.t} s`)
		end
	end

	T.describe("the camera of a scene", function()
		for _, device in { "1024x768", "portrait", "phone" } do
			for _, character in { "Botez", "Polgar" } do
				T.it(`{character} on {device}: whoever is in the picture on a wide screen is in it there`, function()
					local wide, narrow = watch(character, "1280x720"), watch(character, device)
					local seen = 0
					for i, look in wide do
						for k, at in look.people do
							local other = narrow[i]
							-- Somebody who has just come has a moment: the picture opens for them (SceneCamera, WIDENS).
							local before = wide[i - 1]
							local wasThere = before and before.people[k] and isIn(before, before.people[k], 0)
							if wasThere and other and other.people[k] and isIn(look, at, HALF_BODY + 0.3) then
								seen += 1
								T.truthy(isIn(other, other.people[k], HALF_BODY - 0.2), `cut off after {look.t} s`)
							end
						end
					end
					T.truthy(seen > 10, "nobody was in the picture at all")
				end)
			end
		end

		T.it("doesn't care about the street while it plays in a set of its own", function()
			-- Right behind her, between her back and the camera of the first shot.
			local looks = watch("Polgar", "1280x720", { { Vector3.new(9, 12, 2), Vector3.new(0, 6, 3) } })
			for _, look in looks do
				clothes(look)
			end
		end)

		for _, character in { "Botez", "Polgar" } do
			T.it(
				`{character}: a statue before the lens is passed or not drawn, never by going into her clothes`,
				function()
					local size = Vector3.new(3, 9, 3)
					-- On both sides, so that the other side is no way out either.
					local at = { Vector3.new(-1.2, 4.5, -3.8), Vector3.new(3, 4.5, -4.2) }
					local looks, _, parts = watch(character, "1280x720", { { size, at[1] }, { size, at[2] } })
					for _, look in looks do
						clothes(look)
						for _, person in look.people do
							if not isIn(look, person, HALF_BODY) then
								continue
							end
							for k, part in parts do
								-- Along the way from the lens to them, in the coordinates of the statue.
								local a = part.CFrame:PointToObjectSpace(look.camera.Position)
								local b = part.CFrame:PointToObjectSpace(person)
								for u = 0, 1, 0.02 do
									local p = a:Lerp(b, u)
									local within = math.abs(p.X) < size.X / 2 and math.abs(p.Y) < size.Y / 2
									local covers = within and math.abs(p.Z) < size.Z / 2 and not look.hidden[k]
									T.truthy(not covers, `statue {k} covers somebody after {look.t} s`)
								end
							end
						end
					end
					for _, part in parts do
						T.eq(part.LocalTransparencyModifier, 0)
					end
				end
			)
		end
	end)
end
