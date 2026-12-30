--!strict
--[[
	Rival: the other one in a duel: their body, name and character, as far as this client can see them. A sparring partner
	has no player behind it.
]]

local Bodies = require("../../Bodies")
local ClientState = require("../../Modes/ClientState")
local ClientTypes = require("../../ClientTypes")
local People = require("./People")
local Words = require("../Words")

local Rival = {}

function Rival.body(): ClientTypes.Body?
	local duel: any = ClientState.State.Duel
	if not duel then
		return nil
	end
	for _, body in Bodies.all() do
		if body.Player and body.Player.UserId == duel.Opponent then
			return body
		end
	end
	if duel.Partner then
		-- On a duel's board there is nobody else near.
		local own = Bodies.mine()
		local nearest, least = nil, math.huge
		for id, body in Bodies.all() do
			local far = if own
					and own ~= body
					and id > 0
				then (body.Root.Position - own.Root.Position).Magnitude
				else math.huge
			if far < least then
				nearest, least = body, far
			end
		end
		return nearest
	end
	return nil
end

function Rival.name(): string
	local duel: any = ClientState.State.Duel
	if not duel then
		return Words.Somebody
	elseif duel.OpponentName then
		return People.called(duel.Opponent, duel.OpponentName)
	end
	for _, row in ClientState.State.Players do
		if row.UserId == duel.Opponent then
			return People.called(row.UserId, row.Name)
		end
	end
	return People.user(duel.Opponent)
end

function Rival.character(): string?
	local body = Rival.body()
	if body then
		return body.Character.Id
	end
	for _, row in ClientState.State.Players do
		if ClientState.State.Duel and row.UserId == ClientState.State.Duel.Opponent then
			return row.Character
		end
	end
	return nil
end

return Rival
