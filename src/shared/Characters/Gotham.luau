--!strict
--[[
	GothamChess: beginner-friendly brawler (anime archetype: the vessel brawler).
	Design: characters/gotham.md. Frame data and numbers: Config (M1, Dash, Characters.Gotham).

	A character is data: its moves (built from Config) and which input slot fires which move.
	Behaviour for each move Kind lives in src/server/MoveKinds; visuals in src/client/Visuals.
	Pure module (Config is passed in).
]]

local Gotham = {}

function Gotham.build(Config: any, MoveDefs: any): any
	local moves: { [string]: any } = {}
	for i = 1, #Config.M1.Hits do
		local m = MoveDefs.m1(Config, i)
		moves[m.Id] = m
	end
	for _, dashType in { "Side", "Back", "Front" } do
		local m = MoveDefs.dash(dashType, Config.Dash[dashType])
		moves[m.Id] = m
	end

	return {
		Id = "Gotham",
		DisplayName = Config.Characters.Gotham.DisplayName,
		MaxHealth = Config.Fighter.MaxHealth,
		WalkSpeed = Config.Fighter.WalkSpeed,
		M1Count = #Config.M1.Hits,
		Moves = moves,
		-- Input slot -> move id. Skills are added in milestone 2.
		Slots = {},
		Passive = nil,
	}
end

return Gotham
