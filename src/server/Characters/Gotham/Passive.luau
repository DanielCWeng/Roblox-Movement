--[[
	Gotham passive: Internet's Chess Teacher.
	When an enemy near Gotham uses the same move twice in a row, the next repeat is telegraphed: the enemy glows
	yellow with a "?!" TellLeadSeconds before the move fires (fast moves get extra startup so the tell fits).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local PassiveTracker = require(Shared.Core.PassiveTracker)

local Passive = {}

local P = Config.Characters.Gotham.Passive
local FPS = Config.FPS

local function tracker(g: any): any
	local t = g.extra.passive
	if not t then
		t = PassiveTracker.new()
		g.extra.passive = t
	end
	return t
end

function Passive.init(Services: any)
	local Hooks = require(script.Parent.Parent.Parent.Combat.Hooks)
	local Registry = Services.Registry
	local Broadcast = Services.Broadcast

	Hooks.on("MoveStarting", function(fighter, move, now)
		local extra = nil
		for _, g in Registry.all() do
			if g ~= fighter and g.def.Passive == "InternetsChessTeacher" and g:alive() then
				local d = (g.root.Position - fighter.root.Position).Magnitude
				if d <= P.TrackRangeStuds then
					local telegraph = PassiveTracker.record(tracker(g), fighter.id, move.Id, now, P)
					if telegraph then
						local e = PassiveTracker.extraStartup(move.Startup / FPS, P)
						extra = math.max(extra or 0, e)
						Broadcast.annotate(fighter.model, "Inaccuracy")
						Broadcast.all({
							Type = "PassiveTell",
							Model = fighter.model,
							Watcher = g.model,
							MoveId = move.Id,
							Lead = move.Startup / FPS + e,
						})
					end
				end
			end
		end
		return extra
	end)

	Hooks.on("Reset", function()
		for _, g in Registry.all() do
			if g.extra.passive then
				PassiveTracker.reset(g.extra.passive)
			end
		end
	end)
end

return Passive
