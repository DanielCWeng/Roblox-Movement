--!strict
--[[
	ThrowSystem: the buttons of Throwables. Owner: MAP. A prompt at every pawn picks it up; carrying one, a second prompt or
	any punch throws it; being hit makes one drop it.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Prompts = require("./Prompts")
local Throwables = require("./Throwables")

type Fighter = FightTypes.Fighter

local LOOK_EVERY = 0.25
local LET_GO = 4 -- frames into the punch at which the hand is in front

local prompts: { [Fighter]: ProximityPrompt } = setmetatable({}, { __mode = "k" }) :: any

local function throwPrompt(fighter: Fighter)
	local player = fighter.Player
	if not player then
		return
	end
	local prompt = Prompts.make(fighter.Root, "Throw")
	prompt:SetAttribute("For", player.UserId) -- everybody else's client hides it (client/World/PromptSystem)
	prompt.Triggered:Connect(function(by)
		if by == player then
			Throwables.throw(fighter)
		end
	end)
	prompts[fighter] = prompt
end

local function changed(fighter: Fighter, one: Throwables.Throwable?)
	local old = prompts[fighter]
	if old then
		prompts[fighter] = nil
		old:Destroy()
	end
	if one then
		throwPrompt(fighter)
	end
end

local function watch(one: Throwables.Throwable)
	local body = one.Model:FindFirstChild("Body", true) or one.Model:FindFirstChildWhichIsA("BasePart", true)
	local prompt = Prompts.make(body :: BasePart, "PickUp")
	prompt.MaxActivationDistance = Config.Place.Throwables.PickUpRange
	prompt.Triggered:Connect(function(player)
		local fighter = Fighters.ofPlayer(player)
		if fighter then
			Throwables.take(fighter, one)
		end
	end)
end

return {
	Needs = { "PlaceSystem" },
	start = function()
		Throwables.gather()
		Throwables.Changed = changed
		for _, one in Throwables.all() do
			watch(one)
		end
		Events.MoveStarted:Connect(function(cast)
			if Throwables.carriedBy(cast.Fighter) then
				if MoveClass.of(cast.MoveId) == "M1" then
					task.wait(LET_GO / Config.Feel.FPS)
					Throwables.throw(cast.Fighter)
				else
					Throwables.drop(cast.Fighter)
				end
			end
		end)
		Events.HitLanded:Connect(function(blow)
			if blow.Outcome == "Hit" or blow.Outcome == "GuardBreak" then
				Throwables.drop(blow.Victim)
			end
		end)
		while true do
			task.wait(LOOK_EVERY)
			Throwables.step()
		end
	end,
}
