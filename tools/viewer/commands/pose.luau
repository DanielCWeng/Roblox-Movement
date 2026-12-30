--[[
	viewer pose <name>    a pose from Poses.luau, or an animation from Library.luau as a frame strip, played on the
	real rig by the game's own AnimPlayer. The hitbox of the move that uses the animation is drawn on its active frames.
	viewer pose all       every pose on one sheet;  viewer pose animations   every animation, one row each
]]
local roblox = require("@lune/roblox")

local Export = require("../lib/Export")
local Stage = require("../lib/Stage")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local TEMPORARY = "\1viewer"

local CAMERAS: { [string]: any } = {
	quarter = CFrame.lookAt(Vector3.new(5.6, 2.2, -7.4), Vector3.new(0, -0.6, -0.2)),
	front = CFrame.lookAt(Vector3.new(0, 0.6, -9.4), Vector3.new(0, -0.35, 0)),
	side = CFrame.lookAt(Vector3.new(9.6, 0.4, -0.8), Vector3.new(0, -0.35, -0.8)),
	left = CFrame.lookAt(Vector3.new(-9.6, 0.4, -0.8), Vector3.new(0, -0.35, -0.8)),
	back = CFrame.lookAt(Vector3.new(3, 2.6, 9.5), Vector3.new(0, -0.35, -1)),
}

-- Every move that names an animation, from the character modules: animation -> move.
local function movesByAnimation(stage: any, config: any): { [string]: any }
	local out = {}
	local defs = stage:module("server", "MoveDefs")
	local folder = stage.server:service("ReplicatedStorage"):FindFirstChild("Characters", true)
	for _, m in if folder then folder:GetChildren() else {} do
		local character = if m:IsA("ModuleScript") then stage:module("server", m.Name) else nil
		if type(character) == "table" and type(character.build) == "function" then
			local ok, built = pcall(character.build, config, defs)
			if ok and type(built) == "table" then
				for _, move in built.Moves or {} do
					if move.Animation and not out[move.Animation] then
						out[move.Animation] = move
					end
				end
			end
		end
	end
	return out
end

return function(args: any)
	local name = args.words[1] or error("which pose? e.g. viewer pose JabHit, or: viewer pose all", 0)
	local stage = Stage.new(args:stage())
	local player = stage:player()
	local config, poses, anim = stage:module(player, "Config"), stage:module(player, "Poses"), stage:module(player, "AnimPlayer")
	if not poses or not anim then
		error("the game has no Poses or AnimPlayer module", 0)
	end
	local fps = config and config.FPS or 60
	local moves = movesByAnimation(stage, config)
	local model = if args.options.on then stage:model(args.options.on) else nil
	model = if model then player.client.byId[model[require("../lib/Instances").Fields.id]] else player:character()
	local root = model.HumanoidRootPart
	local views = args:list("views", { "quarter", "side" })
	local cells = {}

	-- reach: studs the move's hitbox extends in front, so that the camera steps back far enough to show all of it.
	local function picture(label: string, hitbox: any, reach: number)
		for _, v in views do
			local camera = CAMERAS[v] or error(`unknown view "{v}"`, 0)
			local frame = Export.frame(stage.renderer, player.client, {
				camera = { cf = root.CFrame * CFrame.new(0, 0, -reach / 3) * camera * CFrame.new(0, 0, reach * 0.8), fov = 48 }, only = { model }, gui = false, width = 360, height = 360,
			})
			if hitbox then
				local s, o = hitbox.Size, hitbox.Offset
				Export.wireBox(frame, root.CFrame * CFrame.new(o[1], o[2], o[3]), Vector3.new(s[1], s[2], s[3]), Stage.HITBOX, { fill = 0.12 })
			end
			table.insert(cells, { frame = frame, label = label })
		end
	end

	-- Plays an animation at a frozen moment through AnimPlayer itself.
	local function hold(animation: any, t: number)
		anim.library[TEMPORARY] = { Name = TEMPORARY, Length = math.max(animation.Length, 1e-3) + 100, Looped = false, Keyframes = animation.Keyframes }
		player.client.scheduler:spawn(function()
			anim.stop(model, nil, 0)
			anim.play(model, TEMPORARY, { Priority = 100, FadeIn = 0, StartAt = math.max(t, 1e-4), HoldAt = 0, HoldFor = 1000 })
		end)
		stage:advance(0.1)
	end

	local function strip(animationName: string, frames: number)
		local animation = anim.library[animationName]
		local move = moves[animationName]
		local box = move and move.Hit and move.Hit.Hitbox
		local reach = if box then box.Size[3] / 2 - box.Offset[3] else 0
		for i = 0, frames - 1 do
			local t = animation.Length * i / math.max(1, frames - 1)
			local frame = math.floor(t * fps + 0.5)
			local active = move and frame >= move.Startup and frame < move.Startup + move.Active
			hold(animation, t)
			local phase = if not move then "" elseif frame < move.Startup then "  startup" elseif active then "  ACTIVE" else "  recovery"
			picture(`{animationName}  f{frame}{phase}`, if active then box else nil, reach)
		end
	end

	local columns = #views * 3
	local title = name
	if name == "all" then
		local names = {}
		for n in poses do
			table.insert(names, n)
		end
		table.sort(names)
		for _, n in names do
			hold({ Length = 1, Keyframes = { { T = 0, Pose = poses[n] } } }, 0)
			picture(n, nil, 0)
		end
		title = `Every pose in Poses.luau ({#names})`
	elseif name == "animations" then
		local names = {}
		for n in anim.library do
			table.insert(names, n)
		end
		table.sort(names)
		views = args:list("views", { "quarter" })
		columns = args:number("frames", 8)
		for _, n in names do
			strip(n, columns)
		end
	elseif poses[name] then
		hold({ Length = 1, Keyframes = { { T = 0, Pose = poses[name] } } }, 0)
		views = args:list("views", { "quarter", "front", "side", "left", "back" })
		columns = #views
		for _, v in views do
			local all = views
			views = { v }
			picture(v, nil, 0)
			views = all
		end
	elseif anim.library[name] then
		local frames = args:number("frames", 8)
		views = args:list("views", { "quarter", "side" })
		strip(name, frames)
		-- One row per view reads better than view beside view.
		local rows = {}
		for v = 1, #views do
			for i = v, #cells, #views do
				table.insert(rows, cells[i])
			end
		end
		cells = rows
		columns = frames
	else
		error(`no pose or animation called {name}`, 0)
	end
	stage:sheet(args:text("out", `out/pose-{name}.png`), cells, { columns = args:number("columns", columns), cellWidth = args:number("width", 240), title = title })
	stage:draw()
	stage:report()
end
