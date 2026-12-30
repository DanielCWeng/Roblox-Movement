--[[
	Posing: finds the game's poses and animations and freezes a body in one of them, through the game's own animation
	code. It knows both layouts the repo has had:
	  v3       client/Characters/<Id>/Poses, a SharedPoses module, Animator.apply(model, character, pose, time);
	           moves in shared/Characters/<Id>, matched by name, with Hits[].Shape.  Names read "Gotham/M1_1".
	  before   Poses + Library + AnimPlayer, moves built by MoveDefs, matched by their Animation field.

	Posing.find(stage, player, character?) -> {
	  names       every still pose (in v3, where every pose is an animation, the same names as clips)
	  clips       name -> { Length }
	  hold(model, name, seconds)   without seconds: the still pose, or the middle of the animation in v3
	  hit(name, frame) -> phase ("startup", "ACTIVE", "recovery" or ""), hitbox { Size, Offset } or nil
	  reach(name) -> how far in front of the body the move's hitbox extends
	}
]]
local Instances = require("./Instances")

local Posing = {}

local F = Instances.Fields
local HOLD_SECONDS = 1000
local SETTLE_SECONDS = 0.1

local function modulesNamed(machine: any, service: string, name: string): { any }
	local out = {}
	Instances.eachDescendant(machine:service(service), function(d)
		if d[F.info].name == "ModuleScript" and d.Name == name then
			table.insert(out, d)
		end
	end)
	return out
end

local function load(machine: any, module: any): any
	local value
	machine.scheduler:spawn(function()
		value = machine:require(module, module)
	end)
	return value
end

local function phaseOf(move: any, frame: number): string
	if not move or not move.Startup then
		return ""
	elseif frame < move.Startup then
		return "startup"
	end
	return if frame < move.Startup + (move.Active or 0) then "ACTIVE" else "recovery"
end

local function reachOf(box: any): number
	return if box then math.max(0, box.Size[3] / 2 - box.Offset[3]) else 0
end

------------------------------------------------------------------------------------------------
-- Before v3
------------------------------------------------------------------------------------------------

-- Every move that names an animation, from the character modules: animation -> move.
local function movesByAnimation(stage: any): { [string]: any }
	local out = {}
	local config, defs = stage:module("server", "Config"), stage:module("server", "MoveDefs")
	local folder = stage.server:service("ReplicatedStorage"):FindFirstChild("Characters", true)
	for _, m in if folder then folder:GetChildren() else {} do
		local character = if m:IsA("ModuleScript") then stage:module("server", m.Name) else nil
		if type(character) == "table" and type(character.build) == "function" then
			local ok, built = pcall(character.build, config, defs)
			for _, move in if ok and type(built) == "table" then built.Moves or {} else {} do
				if move.Animation and not out[move.Animation] then
					out[move.Animation] = move
				end
			end
		end
	end
	return out
end

local function before(stage: any, player: any, poses: any, anim: any): any
	local TEMPORARY = "\1viewer"
	local moves = movesByAnimation(stage)
	local names = {}
	for name in poses do
		table.insert(names, name)
	end
	table.sort(names)
	local function box(name: string): any
		local move = moves[name]
		return move and move.Hit and move.Hit.Hitbox
	end
	return {
		names = names,
		clips = anim.library,
		hold = function(model: any, name: string, seconds: number?)
			-- A pose and an animation may share a name.
			local clip = seconds and anim.library[name] or { Length = 0, Keyframes = { { T = 0, Pose = poses[name] } } }
			local t = seconds or 0
			anim.library[TEMPORARY] =
				{ Name = TEMPORARY, Length = clip.Length + HOLD_SECONDS, Looped = false, Keyframes = clip.Keyframes }
			player.client.scheduler:spawn(function()
				anim.stop(model, nil, 0)
				anim.play(
					model,
					TEMPORARY,
					{ Priority = 100, FadeIn = 0, StartAt = math.max(t, 1e-4), HoldAt = 0, HoldFor = HOLD_SECONDS }
				)
			end)
			stage:advance(SETTLE_SECONDS)
			anim.library[TEMPORARY] = nil
		end,
		hit = function(name: string, frame: number): (string, any)
			local phase = phaseOf(moves[name], frame)
			return phase, if phase == "ACTIVE" then box(name) else nil
		end,
		reach = function(name: string): number
			return reachOf(box(name))
		end,
	}
end

------------------------------------------------------------------------------------------------
-- v3
------------------------------------------------------------------------------------------------

local function shapeBox(shape: any): any
	if not shape then
		return nil
	end
	local offset = shape.Offset or { 0, 0, 0 }
	if shape.Size then
		return { Size = shape.Size, Offset = offset }
	end
	local r = shape.Radius
	return if r then { Size = { r * 2, shape.Height or r * 2, r * 2 }, Offset = offset } else nil
end

-- The hit that is live `frame` frames into the move, or its first one when frame is nil.
local function liveBox(move: any, frame: number?): any
	local shape = move and (move.Shape or (move.Hits and move.Hits[1] and move.Hits[1].Shape))
	for _, hit in if move and frame then move.Hits or {} else {} do
		if hit.Shape and move.Startup + (hit.At or 0) <= (frame :: number) then
			shape = hit.Shape
		end
	end
	return shapeBox(shape)
end

local function v3(stage: any, player: any, animator: any, character: string?): any
	local machine = player.client
	local clips, owners = {}, {}
	for _, moduleName in { "SharedPoses", "Poses" } do
		for _, module in modulesNamed(machine, "Players", moduleName) do
			local id = if moduleName == "SharedPoses" then "Shared" else module.Parent.Name
			if character == nil or id == "Shared" or id == character then
				for name, clip in load(machine, module) or {} do
					if type(clip) == "table" and clip.Keyframes then
						local full = `{id}/{name}`
						clips[full] = clip
						owners[full] = { id = id, name = name }
					end
				end
			end
		end
	end
	local names = {}
	for full in clips do
		table.insert(names, full)
	end
	table.sort(names)
	local data = {}
	for _, module in modulesNamed(machine, "ReplicatedStorage", "Characters") do
		for _, child in module:GetChildren() do
			data[child.Name] = load(machine, child)
		end
	end
	local function moveOf(name: string): any
		local owner = owners[name]
		local kit = data[owner.id]
		return kit and kit.Moves and kit.Moves[owner.name]
	end
	return {
		names = names,
		clips = clips,
		hold = function(model: any, name: string, seconds: number?)
			local owner = owners[name]
			local t = seconds or clips[name].Length / 2
			local id = if owner.id == "Shared" then character or next(data) else owner.id
			machine.scheduler:spawn(animator.apply, model, id, owner.name, t)
			stage:advance(1 / 60)
			machine.scheduler:spawn(animator.apply, model, id, owner.name, t)
			require("./Parts").solve(machine, 0)
		end,
		hit = function(name: string, frame: number): (string, any)
			local move = moveOf(name)
			local phase = phaseOf(move, frame)
			return phase, if phase == "ACTIVE" then liveBox(move, frame) else nil
		end,
		reach = function(name: string): number
			return reachOf(liveBox(moveOf(name)))
		end,
	}
end

function Posing.find(stage: any, player: any, character: string?): any
	local animator = stage:module(player, "Animator")
	if type(animator) == "table" and type(animator.apply) == "function" then
		return v3(stage, player, animator, character)
	end
	local poses, anim = stage:module(player, "Poses"), stage:module(player, "AnimPlayer")
	if not poses or not anim then
		error("the game has neither Animator.apply nor Poses and AnimPlayer", 0)
	end
	return before(stage, player, poses, anim)
end

return Posing
