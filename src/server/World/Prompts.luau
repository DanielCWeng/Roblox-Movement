--!strict
--[[
	Prompts: the small cards that say what one can do with a thing nearby. One look for all of them, drawn by
	client/World/PromptSystem. The key is E, the left stick pressed on a gamepad, a tap on a phone.
]]

export type Plan = { Action: string, Object: string, Hold: number?, Distance: number? }

local PLANS: { [string]: Plan } = {
	PickUp = { Action = "Pick up", Object = "Pawn" },
	Throw = { Action = "Throw it", Object = "Pawn", Distance = 20 },
	Queen = { Action = "Pick her up", Object = "Somebody's queen" },
	ThrowQueen = { Action = "Throw her", Object = "The queen", Distance = 20 },
	Bell = { Action = "Ring", Object = "The bell", Distance = 7 },
	Telescope = { Action = "Look", Object = "Telescope", Distance = 7 },
	Hatch = { Action = "Crawl under", Object = "Something is loose here", Distance = 7 },
	Ladder = { Action = "Climb out", Object = "Ladder", Distance = 9 },
	Sock = { Action = "Take", Object = "A sock", Distance = 7 },
	LastPage = { Action = "Turn the page", Object = "The Last Page", Hold = 3, Distance = 7 },
	MateInOne = { Action = "Play the move", Object = "White to move", Distance = 9 },
	Stalemate = { Action = "Shake hands", Object = "Black can't move", Distance = 9 },
	Resigned = { Action = "Stand him up", Object = "He gave up too early", Hold = 1.5, Distance = 10 },
	Bust = { Action = "Meet", Object = "", Distance = 9 },
	Bay = { Action = "Set up", Object = "", Distance = 8 },
}

local Prompts = {}

function Prompts.plan(kind: string): Plan?
	return PLANS[kind]
end

function Prompts.make(part: BasePart, kind: string, object: string?): ProximityPrompt
	local plan = PLANS[kind]
	assert(plan, `there is no prompt called {kind}`)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = kind
	prompt.ActionText = plan.Action
	prompt.ObjectText = object or plan.Object
	prompt.HoldDuration = plan.Hold or 0
	prompt.MaxActivationDistance = plan.Distance or 8
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonL3 -- every other button already fights
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	prompt.Parent = part
	return prompt
end

return Prompts
