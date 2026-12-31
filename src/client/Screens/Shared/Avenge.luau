--!strict
--[[
	Avenge: whoever took you last in town. Until you have taken them back, or a while has passed, the strip at the top names
	them and a sign points to them: the shortest way from a defeat into the next fight.
]]

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Events = require("../../Events")
local Now = require("./Now")

local SECONDS = 90

type Rival = { Name: string, UserId: number?, At: number }

local Avenge = {}

local rival: Rival? = nil

local function isRival(body: ClientTypes.Body, who: Rival): boolean
	if body.Player then
		return body.Player.UserId == who.UserId
	end
	-- Clockwork comes back as somebody new with the same name.
	return who.UserId == nil and body.Model:GetAttribute("Roams") == true and body.Model.Name == who.Name
end

-- Did this K.O. settle it? Ask before telling Avenge of it; Screens/KnockoutStamp does both.
function Avenge.settles(victim: ClientTypes.Body): boolean
	local who = rival
	return who ~= nil and os.clock() - who.At < SECONDS and isRival(victim, who)
end

function Avenge.over()
	rival = nil
end

-- The body to go for, if there is one here.
function Avenge.body(): ClientTypes.Body?
	local who, own = rival, Bodies.mine()
	if who and own and os.clock() - who.At < SECONDS then
		for _, body in Bodies.all() do
			if body ~= own and isRival(body, who) and Bodies.together(own, body) then
				return body
			end
		end
	end
	return nil
end

function Avenge.start()
	Events.KnockoutSeen:Connect(function(knockout)
		local own = Bodies.mine()
		local by = if knockout.By then Bodies.get(knockout.By) else nil
		if own and by and by ~= own and knockout.Victim == own.Id and not Now.State.InDuel then
			rival = {
				Name = by.Model.Name,
				UserId = if by.Player then by.Player.UserId else nil,
				At = os.clock(),
			}
		end
	end)
end

return Avenge
