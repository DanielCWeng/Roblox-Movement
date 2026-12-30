--[[
	Walking, sprinting, jumping and dashing on two machines (docs/v3/FEEL.md, sections 2, 3 and 12): what the player's own screen
	does, and what the other one sees of it. Every dash is made at 0, 80 and 200 ms, with the shift lock on and off.
]]

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local GAP = 2.4 -- seconds between two dashes: the side dash's cooldown and a little

-- What to press, which dash it is, and where it goes as seen from the camera (degrees to the left of forward).
local DASHES = {
	{ Keys = "Q+D", Kind = "Side", Way = -90 },
	{ Keys = "Q+S", Kind = "Back", Way = 180 },
	{ Keys = "Q+A", Kind = "Side", Way = 90 },
	{ Keys = "Q+W", Kind = "Front", Way = 0 },
}

local function script(): string
	local lines = {}
	for i, dash in DASHES do
		table.insert(lines, `{(i - 1) * GAP + 0.2} {dash.Keys}`)
	end
	return table.concat(lines, ", ")
end

-- The part of a list in which the own body was dashing: index of the frame before it, and of its last frame.
local function span(side: any, kind: string, after: number): (number?, number?)
	local first, last
	for i, one in side.own do
		if one.t >= after and one.kind == "Dash" .. kind then
			first = first or i - 1
			last = i + 1 -- a frame that finishes a dash has already forgotten it
		elseif first then
			break
		end
	end
	return first, last
end

local function flat(way: any): number
	return math.sqrt(way.X * way.X + way.Z * way.Z)
end

return function(T: any)
	T.describe("dashes", function()
		for _, ping in { 0, 0.08, 0.2 } do
			for _, lock in { false, true } do
				local name = `{ping * 1000} ms, lock {if lock then "on" else "off"}`
				local duel = Duel.new({ ping = ping, lock = lock, distance = 90 })
				local a = duel.a
				a:script(script())
				duel:run(#DASHES * GAP)

				for i, dash in DASHES do
					local pressed = (i - 1) * GAP + 0.2
					local data = (Feel.Dash :: any)[dash.Kind]
					local title = `{dash.Keys}, {name}`
					local first, last = span(a, dash.Kind, pressed)
					T.it(`{title}: starts on the frame of the press`, function()
						T.truthy(first, "no dash")
						T.truthy(a.own[first + 1].t - pressed <= 1.6 * FRAME, `after {a.own[first + 1].t - pressed} s`)
					end)
					if not (first and last) then
						continue
					end
					T.it(`{title}: covers its distance and goes where it should`, function()
						local way = a.own[last].at - a.own[first].at
						T.near(flat(way), data.Distance, 0.5)
						T.near(Duel.turn(math.deg(math.atan2(-way.X, -way.Z)), dash.Way), 0, 5, "direction")
					end)
					T.it(`{title}: only ever gets slower, down to walking or sprinting`, function()
						local before = math.huge
						for k = first + 1, last do
							local speed = flat(a.own[k].at - a.own[k - 1].at) / (a.own[k].t - a.own[k - 1].t)
							T.truthy(speed <= before * 1.02, `frame {k - first}: from {before} to {speed}`)
							before = speed
						end
						T.near(before, data.ExitSpeed, 4)
					end)
					T.it(`{title}: the body keeps looking at them`, function()
						for k = first + 8, last do
							T.near(Duel.turn(a.own[k].yaw, 0), 0, 5, `frame {k - first}`)
						end
					end)
					T.it(`{title}: the other screen shows the same dash, smoothly`, function()
						local from = a.own[first].t + ping + Feel.Network.SmoothingSeconds
						T.near(
							a:covered("seen", a.own[first].t, from + 1),
							a:covered("own", a.own[first].t, from + 1),
							1
						)
						local old, begins
						for _, step in a:speeds("seen", a.own[first].t, from + 1) do
							begins = begins or (if step.speed > 1 then step.t else nil)
							-- In its first frames the picture runs into the first packets of the real body.
							if old and begins and step.t > begins + 6 * FRAME then
								T.truthy(step.speed <= old * 1.25 + 8, `{step.t}: from {old} to {step.speed}`)
							end
							old = step.speed
						end
					end)
				end
				T.it(`{name}: the server never puts anybody back`, function()
					for _, entry in a.messages do
						T.truthy(entry.m.Kind ~= "Correct" and entry.m.Kind ~= "Place", `{entry.m.Kind} at {entry.t}`)
					end
					T.eq(duel:problems(), "")
				end)
			end
		end
	end)
end
