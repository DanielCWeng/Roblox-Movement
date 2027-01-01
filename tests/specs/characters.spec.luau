local Config = require("../../src/shared/Config")
local Labels = require("../../src/shared/Core/Labels")
local Roster = require("../Roster")

-- Every field a move and a hit may have. Something misspelt would otherwise be ignored without a word.
local MOVE = "Name Tag Does Hint Kind Startup Active Recovery Cooldown Hit Hits Every Facing Speed Motion Armour IFrames Evasive Air AirJump"
	.. " Whole Again Hold Loose With Chain Cost Labels Finisher Counter Family Params Cut"
local HIT = "Damage At Stun Stop Guard Launch Push Down Shape Blockable Parryable BreaksGuard Unescapable Grounded"
	.. " NonLethal Status Shake Badge"
-- Letters. Does has to fit beside the numbers on a phone held sideways (Screens/Shared/MoveRows).
local LONGEST = { Plays = 46, Does = 33, Hint = 240 }
local CHARACTER = "Id Order Name Role Tagline Plays Difficulty Health Walk Sprint Scale Colors Meter Passive SecondJump M1 Styles Beside Slots Special Awakening Outfits"
	.. " Domain Ultimate Moves Scenes Lines Meets Emotes Titles Sparring Lesson"
local FAMILIES = "Melee Projectile Grab Area Summon Domain"
local MOTIONS = {
	Step = "Kind At Frames Distance",
	Rush = "Kind At Frames Distance Exit Steer StopAtTarget",
	Leap = "Kind At Frames Distance Height Side Beside StopAtTarget",
	Blink = "Kind At Distance Behind",
	Dive = "Kind At Speed Forward",
	Walk = "Kind At Frames Speed",
	Zip = "Kind At Speed Distance Short Exit Level",
	Swing = "Kind At",
}
local SHAPES = {
	Box = "Kind Size Offset",
	Sphere = "Kind Radius Offset",
	Cone = "Kind Radius Degrees Height",
	Line = "Kind Length Width Height",
}

local function words(text: string): { [string]: boolean }
	local set = {}
	for word in string.gmatch(text, "%S+") do
		set[word] = true
	end
	return set
end

return function(T)
	local function onlyFields(where: string, value: { [string]: any }, allowed: string)
		local set = words(allowed)
		for key in value do
			T.truthy(set[key], `{where} has an unknown field {key}`)
		end
	end

	local function checkHit(where: string, hit)
		onlyFields(where, hit, HIT)
		T.truthy(hit.Damage >= 0, where)
		T.truthy(not (hit.Stun and hit.Down), `{where} both stuns and knocks down`)
		if hit.Shape then
			T.truthy(SHAPES[hit.Shape.Kind], `{where} shape`)
			onlyFields(`{where}.Shape`, hit.Shape, SHAPES[hit.Shape.Kind])
		end
		T.truthy(hit.Badge == nil or Config.Art.Badges[hit.Badge], `{where} badge`)
		T.truthy(hit.Shake == nil or Config.Feel.Shake[hit.Shake], `{where} shake`)
		T.truthy(hit.Status == nil or Config.Fight.Statuses[hit.Status.Id], `{where} status`)
		T.truthy((hit.Stop or 0) <= Config.Feel.Hitstop.MaxFrames, `{where} hitstop`)
	end

	for id, character in Roster.All do
		T.describe(id, function()
			local moves = character.Moves
			T.it("is complete", function()
				onlyFields(id, character, CHARACTER)
				T.eq(character.Id, id)
				T.eq(#character.Slots, 4)
				T.eq(#character.Awakening.Slots, 4)
				T.truthy(moves[character.Special], "special")
				T.truthy(character.Health >= 90 and character.Health <= 110, "health")
				T.truthy(character.SecondJump, "a second jump")
				T.truthy(#character.Emotes >= 4 and #character.Titles >= 4, "at least four emotes and four titles")
				for _, title in character.Titles do
					T.truthy(title.Goal >= 1, `{title.Id} needs a Goal`)
				end
				T.truthy(character.Domain ~= nil or character.Ultimate ~= nil, "a domain or an ultimate")
				if character.Domain then
					T.truthy(moves.Domain and moves.Domain.Kind == "Domain", "the cast of the domain")
				else
					T.truthy(moves[character.Ultimate], "the ultimate")
				end
			end)
			T.it("has a cooldown on everything with a button", function()
				for _, set in
					{ character.Slots, character.Awakening.Slots, { character.Special, character.Awakening.Special } }
				do
					for _, name in set do
						T.truthy(moves[name], `no move called {name}`)
						T.truthy(moves[name].Cooldown, `{name} has no cooldown`)
					end
				end
				for _, style in character.Styles or {} do
					for _, name in style.Slots do
						T.truthy(moves[name] and moves[name].Cooldown, name)
					end
				end
			end)
			T.it("says in a few words how they play and what every button is for", function()
				T.truthy(
					#character.Plays >= 10 and #character.Plays <= LONGEST.Plays,
					`Plays is {#character.Plays} letters`
				)
				local lists =
					{ character.Slots, character.Awakening.Slots, { character.Special, character.Awakening.Special } }
				for _, style in character.Styles or {} do
					table.insert(lists, style.Slots)
				end
				for _, list in lists do
					for _, name in list do
						local does = moves[name].Does
						T.truthy(does and #does >= 6 and #does <= LONGEST.Does, `{name}: Does is {does}`)
					end
				end
			end)
			T.it("names the right key in the text of a skill", function()
				local styles = { { Slots = character.Slots }, { Slots = character.Awakening.Slots } }
				for _, style in character.Styles or {} do
					table.insert(styles, style)
				end
				for _, style in styles do
					for slot, name in style.Slots do
						for _, before in { "[Pp]ress", "[Hh]old", "[Tt]ap", "[Ll]et go of" } do
							for key in string.gmatch(moves[name].Hint, `{before} (%d)%f[%D]`) do
								-- Another skill may be named if it is pressed during this one.
								local during = moves[name].With and moves[name].With[`Skill{key}`]
								T.truthy(tonumber(key) == slot or during, `{name} is on {slot}, its text says {key}`)
							end
						end
					end
				end
			end)
			T.it("has only moves that make sense", function()
				for name, move in moves do
					onlyFields(name, move, MOVE)
					T.truthy(move.Startup >= 0 and move.Active >= 1 and move.Recovery >= 0, name)
					T.truthy(#move.Hint > 10 and #move.Hint <= LONGEST.Hint, `{name}: hint is {#move.Hint} letters`)
					T.truthy(not (move.Hit and move.Hits), `{name} has both Hit and Hits`)
					T.truthy(move.Family == nil or words(FAMILIES)[move.Family], `{name} family`)
					for _, label in move.Labels or {} do
						T.truthy(Labels[label], `{name}: no label called {label}`)
					end
					for _, motion in move.Motion or {} do
						onlyFields(`{name}.Motion`, motion, MOTIONS[motion.Kind])
					end
					for _, target in
						{ move.Air, move.Again and move.Again.Move, move.Counter and move.Counter.Into, move.Hold }
					do
						T.truthy(moves[target], `{name} leads to {target}, which does not exist`)
					end
					for _, target in move.With or {} do
						T.truthy(moves[target], `{name} with a button leads to {target}`)
					end
					for _, found in Roster.hits(move) do
						if not string.find(found.Where, "Params") then
							checkHit(`{name}.{found.Where}`, found.Hit)
						end
					end
				end
			end)
			T.it("gives time to see what is coming", function()
				for name, move in moves do
					for _, found in Roster.hits(move) do
						local hit = found.Hit
						if hit.Blockable == false and not string.find(found.Where, "Params") and move.Cooldown then
							T.truthy(move.Startup >= 16, `{name} can't be blocked and starts in {move.Startup} frames`)
						end
						if hit.BreaksGuard and move.Cooldown and not string.find(found.Where, "Params") then
							T.truthy(move.Startup >= 20, `{name} breaks guard and starts in {move.Startup} frames`)
						end
					end
				end
			end)
			T.it("says on the button when something can't be blocked", function()
				for _, set in { character.Slots, character.Awakening.Slots } do
					for _, name in set do
						local move = moves[name]
						local needs = nil
						for _, found in Roster.hits(move) do
							if not string.find(found.Where, "Params") then
								needs = if found.Hit.Blockable == false
									then "CAN'T BLOCK"
									elseif found.Hit.BreaksGuard then "BREAKS BLOCK"
									else needs
							end
						end
						if needs then
							T.truthy(move.Labels and table.find(move.Labels, needs), `{name} needs the label {needs}`)
						end
					end
				end
			end)
			T.it("spars with moves it has", function()
				for _, list in
					{
						character.Sparring.Openers,
						character.Sparring.Punishes,
						character.Sparring.Finishers,
						character.Sparring.Avoids or {},
					}
				do
					for _, name in list do
						T.truthy(moves[name], name)
					end
				end
			end)
		end)
	end

	T.describe("Roster", function()
		T.it("gives everybody a place of their own in the character select", function()
			local taken = {}
			for id, character in Roster.All do
				T.truthy(character.Order, `{id} has no place`)
				T.falsy(taken[character.Order], id)
				taken[character.Order] = id
			end
		end)
	end)
end
