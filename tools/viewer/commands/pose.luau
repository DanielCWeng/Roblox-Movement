--[[
	viewer pose <name>    a still pose from a few sides, or an animation as a frame strip, played on the real rig by the
	game's own animation code. The hitbox of the move that uses the animation is drawn on its active frames.
	viewer pose all       every still pose on one sheet;  viewer pose animations   every animation, one row each
	--character Gotham    whose poses (and, once there are costumes, whose body);  --on TrainingDummy   somebody in Workspace
]]
local roblox = require("@lune/roblox")

local Export = require("../lib/Export")
local Instances = require("../lib/Instances")
local Posing = require("../lib/Posing")
local Rig = require("../lib/Rig")
local Stage = require("../lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local FPS = 60 -- the game counts moves in frames of this length
local STILL = 0.5 -- studs; when no limb ever gets further than this from hanging down, the animation code isn't reaching the joints

local CAMERAS: { [string]: any } = {
	quarter = CFrame.lookAt(Vector3.new(5.6, 2.2, -7.4), Vector3.new(0, -0.6, -0.2)),
	front = CFrame.lookAt(Vector3.new(0, 0.6, -9.4), Vector3.new(0, -0.35, 0)),
	side = CFrame.lookAt(Vector3.new(9.6, 0.4, -0.8), Vector3.new(0, -0.35, -0.8)),
	left = CFrame.lookAt(Vector3.new(-9.6, 0.4, -0.8), Vector3.new(0, -0.35, -0.8)),
	back = CFrame.lookAt(Vector3.new(3, 2.6, 9.5), Vector3.new(0, -0.35, -1)),
}

local function sortedKeys(t: any): { string }
	local out = {}
	for key in t do
		table.insert(out, key)
	end
	table.sort(out)
	return out
end

-- The body to pose: somebody in Workspace, a dressed mannequin if the game can make one, or the player.
local function bodyFor(stage: any, player: any, on: string?, character: string?): any
	if on then
		local found = stage:model(on) or error(`nobody called {on} in Workspace`, 0)
		return player.client.byId[found[Instances.Fields.id]]
	end
	local costumes = if character then stage:module(player, "Costumes") else nil
	if costumes and costumes.mannequin then
		local made
		player.client.scheduler:spawn(function()
			made = costumes.mannequin(character)
		end)
		if made and made:FindFirstChild("HumanoidRootPart") then
			made.Parent = player.client:service("Workspace")
			return made
		end
	end
	local own = player:character()
	if own then
		return own
	end
	-- Nobody spawns yet: a plain body will do.
	local plain = Rig.build(player.client, "Plain", Rig.PlayerLook)
	plain:PivotTo(CFrame.new(0, 200, 0))
	plain.HumanoidRootPart.Anchored = true
	plain.Parent = player.client:service("Workspace")
	return plain
end

-- Where every limb is, seen from the root.
local function limbs(model: any): { [string]: any }
	local out = {}
	for _, part in model:GetChildren() do
		if Instances.isA(part, "BasePart") then
			out[part.Name] = model.HumanoidRootPart.CFrame:PointToObjectSpace(part.Position)
		end
	end
	return out
end

return function(args: any)
	local name = args.words[1] or error("which pose? e.g. viewer pose JabHit, or: viewer pose all", 0)
	local stage = Stage.new(args:stage())
	local player = stage:player()
	local character = args:text("character")
	local posing = Posing.find(stage, player, character)
	local model = bodyFor(stage, player, args.options.on, character)
	local root = model.HumanoidRootPart
	local cells = {}
	local hanging, furthest = limbs(Rig.build(player.client, "Hanging", Rig.PlayerLook)), 0

	local function hold(which: string, seconds: number?)
		posing.hold(model, which, seconds)
		for limb, at in limbs(model) do
			furthest = math.max(furthest, (at - (hanging[limb] or at)).Magnitude)
		end
	end

	-- reach: studs the move's hitbox extends in front, so that the camera steps back far enough to show all of it.
	local function picture(view: string, label: string, hitbox: any, reach: number)
		local camera = CAMERAS[view] or error(`unknown view "{view}"`, 0)
		local frame = Export.frame(stage.renderer, player.client, {
			camera = {
				cf = root.CFrame * CFrame.new(0, 0, -reach / 3) * camera * CFrame.new(0, 0, reach * 0.8),
				fov = 48,
			},
			only = { model },
			gui = false,
			width = 360,
			height = 360,
		})
		if hitbox then
			local s, o = hitbox.Size, hitbox.Offset
			Export.wireBox(
				frame,
				root.CFrame * CFrame.new(o[1], o[2], o[3]),
				Vector3.new(s[1], s[2], s[3]),
				Stage.HITBOX,
				{ fill = 0.12 }
			)
		end
		table.insert(cells, { frame = frame, label = label })
	end

	local function strip(clipName: string, view: string, frames: number)
		local length = posing.clips[clipName].Length
		for i = 0, frames - 1 do
			local t = length * i / math.max(1, frames - 1)
			local frame = math.floor(t * FPS + 0.5)
			hold(clipName, t)
			local phase, box = posing.hit(clipName, frame)
			picture(view, `{clipName}  f{frame}  {phase}`, box, posing.reach(clipName))
		end
	end

	local columns, title = args:number("frames", 8), name
	local clip = if posing.clips[name] then name else nil
	for _, full in if clip then {} else sortedKeys(posing.clips) do
		if not clip and string.match(full, "/(.+)$") == name then
			clip = full
		end
	end
	if name == "all" then
		local views = args:list("views", { "quarter", "side" })
		for _, n in posing.names do
			hold(n)
			for _, v in views do
				picture(v, n, nil, 0)
			end
		end
		columns = #views * 3
		title = `Every pose ({#posing.names})`
	elseif name == "animations" then
		for _, n in sortedKeys(posing.clips) do
			strip(n, args:list("views", { "quarter" })[1], columns)
		end
		title = "Every animation"
	elseif clip then
		for _, v in args:list("views", { "quarter", "side" }) do
			strip(clip, v, columns)
		end
	elseif table.find(posing.names, name) then
		hold(name)
		local views = args:list("views", { "quarter", "front", "side", "left", "back" })
		for _, v in views do
			picture(v, v, nil, 0)
		end
		columns = #views
	else
		error(`no pose or animation called {name}; see viewer list`, 0)
	end
	if #cells == 0 then
		error("the game has none of those yet", 0)
	end
	stage:sheet(
		args:text("out", `out/pose-{string.gsub(name, "/", "-")}.png`),
		cells,
		{ columns = args:number("columns", columns), cellWidth = args:number("width", 240), title = title }
	)
	stage:draw()
	if furthest < STILL then
		print(
			"no limb moved to speak of: does the game's animation code find the joints? Players have AnimationConstraints now;"
		)
		print("--joints motor6d shows what the poses look like on the Motor6Ds from before May 2026")
	end
	stage:report()
end
