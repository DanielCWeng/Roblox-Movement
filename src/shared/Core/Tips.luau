--!strict
--[[
	Tips: the one useful sentence on the K.O. card, from what happened just before. The first rule that fits is taken;
	never the same twice in a row. docs/v3/GAME.md, section 5; texts: Config.Game.KnockoutCard. Owner: MODES. Pure.
]]

export type Facts = {
	GuardBroken: boolean?,
	FromBehind: boolean?, -- hit there while blocking
	CantBlock: string?, -- name of the move that hit and can't be blocked
	Escape: number?, -- seconds left on the clock, lying down and not using them
	AwakeningReady: boolean?,
	Whiff: string?, -- name of the big move that hit nothing
	Attackers: number,
}

local Tips = {}

local RULES: { { Id: string, Fits: (Facts) -> any, Fill: ((Facts) -> { [string]: string })? } } = {
	{
		Id = "GuardBroken",
		Fits = function(facts)
			return facts.GuardBroken
		end,
	},
	{
		Id = "FromBehind",
		Fits = function(facts)
			return facts.FromBehind
		end,
	},
	{
		Id = "CantBlock",
		Fits = function(facts)
			return facts.CantBlock
		end,
		Fill = function(facts)
			return { Move = facts.CantBlock :: string }
		end,
	},
	{
		Id = "Escape",
		Fits = function(facts)
			return facts.Escape
		end,
		Fill = function(facts)
			return { Seconds = tostring(math.floor(facts.Escape :: number)) }
		end,
	},
	{
		Id = "Awakening",
		Fits = function(facts)
			return facts.AwakeningReady
		end,
	},
	{
		Id = "Whiff",
		Fits = function(facts)
			return facts.Whiff
		end,
		Fill = function(facts)
			return { Move = facts.Whiff :: string }
		end,
	},
	{
		Id = "TwoAttackers",
		Fits = function(facts)
			return facts.Attackers >= 2
		end,
	},
}

-- Returns the rule's name and its text, or nothing. last: the rule of the time before.
function Tips.pick(facts: Facts, last: string?, texts: { [string]: string }): (string?, string?)
	for _, rule in RULES do
		if rule.Id ~= last and rule.Fits(facts) then
			local words = if rule.Fill then rule.Fill(facts) else {}
			local text = string.gsub(texts[rule.Id], "{(%a+)}", words)
			return rule.Id, text
		end
	end
	return nil, nil
end

return Tips
