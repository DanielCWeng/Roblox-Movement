--!strict
--[[
	Rivals: who is fighting whom on this screen, by the blows that have landed. My opponent is the one I traded blows with
	last; people who are busy with each other are somebody else's fight, and drawn quieter.
]]

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")

type Body = ClientTypes.Body

local Rules = Config.Art.ClearView

local Rivals = {}

local withMe: { [number]: number } = {} -- fighter -> when we last traded blows
local withOthers: { [number]: number } = {}

function Rivals.traded(attacker: number, victim: number)
	local own, now = Bodies.mine(), os.clock()
	for one, other in { [attacker] = victim, [victim] = attacker } do
		if own and other == own.Id then
			withMe[one] = now
		else
			withOthers[one] = now
		end
	end
end

function Rivals.forget(id: number)
	withMe[id], withOthers[id] = nil, nil
end

local function within(times: { [number]: number }, id: number, seconds: number): boolean
	local at = times[id]
	return at ~= nil and os.clock() - at < seconds
end

-- The one I am fighting; nil when that is over or they are far away.
function Rivals.mine(): Body?
	local own = Bodies.mine()
	if not own then
		return nil
	end
	local best, latest = nil, os.clock() - Rules.RivalSeconds
	for id, at in withMe do
		local body = Bodies.get(id)
		if
			at > latest
			and body
			and Bodies.together(own, body)
			and (body.Root.Position - own.Root.Position).Magnitude < Rules.RivalStuds
		then
			best, latest = body, at
		end
	end
	return best
end

-- Is what this body does part of a fight that has nothing to do with me? In doubt it does.
function Rivals.isElsewhere(body: Body, victim: Body?): boolean
	local own = Bodies.mine()
	if body.IsLocal or (victim and victim.IsLocal) or not own then
		return false
	elseif within(withMe, body.Id, Rules.RivalSeconds) then
		return false
	end
	return within(withOthers, body.Id, Rules.RivalSeconds)
		or (body.Root.Position - own.Root.Position).Magnitude > Rules.ElsewhereStuds
end

return Rivals
