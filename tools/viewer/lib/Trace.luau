--[[
	Trace: writes down what every machine believes about every fighter, step by step, and sums it up: where they were,
	how fast, in which state, what they pressed, how far the machines disagree, and every sudden correction of a player's own character.
]]

local fs = require("@lune/fs")

local Instances = require("./Instances")

local F = Instances.Fields
local PROPS, DATA, ID, ATTRIBUTES = F.props, F.data, F.id, F.attributes

local Trace = {}
Trace.__index = Trace

local JUMP_STUDS = 1.2 -- further than this in one frame, beyond what the speed explains, is a correction
local STEP_SECONDS = 1 / 60
local HEALTH = { HP = true, Health = true } -- the fighter's own attributes, before v3 and since

-- models: { name = server model }
function Trace.start(stage: any, models: { [string]: any }): any
	local self = setmetatable(
		{ stage = stage, models = models, rows = {}, events = {}, last = {}, began = stage:now(), views = {} },
		Trace
	)
	stage.tracer = function(machine)
		self:step(machine)
	end
	for _, player in stage.players do
		player.client.onInput = function(name, down)
			if down then
				local t = stage:now() - self.began
				table.insert(
					self.events,
					{ t = t, view = player.name, who = player.name, kind = "input", text = `presses {name}` }
				)
			end
		end
	end
	return self
end

function Trace:stop()
	self.stage.tracer = nil
	for _, player in self.stage.players do
		player.client.onInput = nil
	end
end

local function seen(machine: any, model: any): any
	local copy = if machine.kind == "server" then model else machine.byId[model[ID]]
	return copy and copy:FindFirstChild("HumanoidRootPart"), copy
end

function Trace:step(machine: any)
	local t = self.stage:now() - self.began
	for name, model in self.models do
		local root, copy = seen(machine, model)
		if not root then
			continue
		end
		local key = machine.name .. "/" .. name
		local cf = root[PROPS].CFrame
		local velocity = root.AssemblyLinearVelocity
		local humanoid = copy:FindFirstChildOfClass("Humanoid")
		local state = if humanoid then humanoid[DATA].state.Name else ""
		local last = self.last[key]
		local movedAt = if last then last.movedAt else t
		if last then
			local moved = (cf.Position - last.position).Magnitude
			if moved > 0 then
				movedAt = t
			end
			-- Other machines hear about a fighter 20 times a second, so their steps span more than one frame.
			local dt = math.max(t - last.movedAt, STEP_SECONDS)
			local explained = math.max(velocity.Magnitude, last.speed) * dt
			if moved > explained + JUMP_STUDS then
				table.insert(self.events, {
					t = t,
					view = machine.name,
					who = name,
					kind = "jump",
					text = string.format("put %.2f studs away at once (its speed explains %.2f)", moved, explained),
					size = moved - explained,
				})
			end
			if state ~= last.state then
				table.insert(
					self.events,
					{ t = t, view = machine.name, who = name, kind = "state", text = `{last.state} -> {state}` }
				)
			end
			if machine.kind == "server" then
				for attribute, value in copy[ATTRIBUTES] do
					local before = last.attributes[attribute]
					if before ~= value and type(value) ~= "number" then
						table.insert(self.events, {
							t = t,
							view = "server",
							who = name,
							kind = "attribute",
							text = `{attribute}: {before} -> {value}`,
						})
					elseif HEALTH[attribute] and before ~= value then
						table.insert(
							self.events,
							{ t = t, view = "server", who = name, kind = "damage", text = `HP {before} -> {value}` }
						)
					end
				end
			end
		end
		self.last[key] = {
			movedAt = movedAt,
			position = cf.Position,
			speed = velocity.Magnitude,
			state = state,
			attributes = if machine.kind == "server" then table.clone(copy[ATTRIBUTES]) else {},
		}
		local list = self.views[key]
		if not list then
			list = {}
			self.views[key] = list
		end
		local look = cf.LookVector
		table.insert(list, { t = t, position = cf.Position, speed = velocity.Magnitude, state = state })
		table.insert(
			self.rows,
			string.format(
				"%.4f,%s,%s,%.3f,%.3f,%.3f,%.1f,%.2f,%.2f,%.2f,%.2f,%s",
				t,
				machine.name,
				name,
				cf.X,
				cf.Y,
				cf.Z,
				math.deg(math.atan2(-look.X, -look.Z)),
				velocity.X,
				velocity.Y,
				velocity.Z,
				velocity.Magnitude,
				state
			)
		)
	end
end

function Trace:write(path: string)
	fs.writeFile(path, "t,seen_by,who,x,y,z,facing,vx,vy,vz,speed,state\n" .. table.concat(self.rows, "\n") .. "\n")
	print("wrote " .. path)
end

local function at(list: { any }, t: number): any
	-- The rows are in time order; binary search for the last one not after t.
	local lo, hi = 1, #list
	while lo < hi do
		local mid = (lo + hi + 1) // 2
		if list[mid].t <= t then
			lo = mid
		else
			hi = mid - 1
		end
	end
	return list[lo]
end
Trace.at = at

-- A readable account of what happened.
function Trace:summary(): string
	local out = {}
	table.sort(self.events, function(a, b)
		return a.t < b.t
	end)
	table.insert(out, "Events (what each presses; server state and damage; sudden corrections on every machine):")
	for _, e in self.events do
		if e.kind ~= "state" or e.view == "server" then
			table.insert(out, string.format("  %6.3f  %-8s %-14s %s", e.t, e.view, e.who, e.text))
		end
	end
	table.insert(out, "")
	table.insert(
		out,
		"How far each machine's picture of a fighter is from the machine that controls it, at the same moment:"
	)
	for name, model in self.models do
		local owner = "server"
		for _, p in self.stage.players do
			if p.client.serverPlayer.Character == model then
				owner = p.name
			end
		end
		local truth = self.views[owner .. "/" .. name]
		for key, list in self.views do
			local viewer, who = string.match(key, "^(.-)/(.+)$")
			if who == name and viewer ~= owner and truth then
				local worst, total = { d = 0, t = 0 }, 0
				for _, row in list do
					local d = (row.position - at(truth, row.t).position).Magnitude
					total += d
					if d > worst.d then
						worst = { d = d, t = row.t }
					end
				end
				table.insert(
					out,
					string.format(
						"  %-14s seen by %-8s mean %5.2f studs, worst %5.2f at %.2f s",
						name,
						viewer,
						total / #list,
						worst.d,
						worst.t
					)
				)
			end
		end
	end
	table.insert(out, "")
	table.insert(out, "Fastest each fighter moved, on the machine that controls it:")
	for name, model in self.models do
		local owner = "server"
		for _, p in self.stage.players do
			if p.client.serverPlayer.Character == model then
				owner = p.name
			end
		end
		local best = { speed = 0, t = 0 }
		for _, row in self.views[owner .. "/" .. name] or {} do
			if row.speed > best.speed then
				best = row
			end
		end
		table.insert(out, string.format("  %-14s %.1f studs/s at %.2f s", name, best.speed, best.t))
	end
	return table.concat(out, "\n") .. "\n"
end

-- A chart of the distance between two fighters as each machine sees it, and of their speeds.
function Trace:chart(a: string, b: string): any
	local w, h, left, top = 1280, 560, 60, 40
	local ops = {}
	local last = 0
	for _, list in self.views do
		last = math.max(last, list[#list].t)
	end
	local function box(x: number, y: number, bw: number, bh: number, c: { number })
		table.insert(ops, { k = "rect", x = x, y = y, w = bw, h = bh, c = c })
	end
	local function label(text: string, x: number, y: number, c: { number })
		table.insert(
			ops,
			{ k = "text", runs = { { x = x, y = y, w = 0, t = text, f = "Montserrat-SemiBold", s = 16, c = c } } }
		)
	end
	local palette = { { 0.95, 0.75, 0.3, 1 }, { 0.4, 0.8, 1, 1 }, { 0.95, 0.45, 0.45, 1 }, { 0.6, 0.95, 0.5, 1 } }
	local function panel(y0: number, height: number, title: string, series: { any })
		local most = 1
		for _, s in series do
			for _, p in s.points do
				most = math.max(most, p[2])
			end
		end
		most = math.ceil(most / 10) * 10
		box(left, y0 + height, w - left - 20, 1, { 0.5, 0.5, 0.5, 1 })
		for i = 0, 4 do
			local y = y0 + height * (1 - i / 4)
			box(left, y, w - left - 20, 1, { 0.32, 0.32, 0.34, 1 })
			label(string.format("%.0f", most * i / 4), 14, y + 5, { 0.7, 0.7, 0.7, 1 })
		end
		label(title, left, y0 - 10, { 0.92, 0.92, 0.92, 1 })
		for i, s in series do
			local c = palette[(i - 1) % #palette + 1]
			label(s.name, left + 330 + (i - 1) * 220, y0 - 10, c)
			local px, py
			for _, p in s.points do
				local x, y = left + p[1] / last * (w - left - 20), y0 + height * (1 - p[2] / most)
				if px then
					-- Short steep pieces are drawn as columns, flat ones as dashes.
					box(px, math.min(py, y), math.max(1.5, x - px), math.max(2, math.abs(y - py)), c)
				end
				px, py = x, y
			end
		end
	end
	local gaps, speeds = {}, {}
	local machines = { self.stage.server }
	for _, p in self.stage.players do
		table.insert(machines, p.client)
	end
	for _, m in machines do
		local va, vb = self.views[m.name .. "/" .. a], self.views[m.name .. "/" .. b]
		if va and vb then
			local points = {}
			for _, row in va do
				table.insert(points, { row.t, (row.position - at(vb, row.t).position).Magnitude })
			end
			table.insert(gaps, { name = "seen by " .. m.name, points = points })
		end
	end
	for _, name in { a, b } do
		local list = self.views[name .. "/" .. name] or self.views["server/" .. name]
		local points = {}
		for _, row in list or {} do
			table.insert(points, { row.t, row.speed })
		end
		table.insert(speeds, { name = name, points = points })
	end
	panel(top + 10, 200, `Distance {a} - {b} (studs)`, gaps)
	panel(top + 290, 170, "Speed (studs/s)", speeds)
	for i = 0, 10 do
		label(string.format("%.1f s", last * i / 10), left + (w - left - 60) * i / 10, h - 14, { 0.7, 0.7, 0.7, 1 })
	end
	return { w = w, h = h, flat = 1, gui = ops }
end

return Trace
