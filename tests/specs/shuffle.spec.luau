local Buttons = require("../../src/shared/Core/Buttons")
local Roster = require("../Roster")
local Shuffle = require("../../src/shared/Core/Shuffle")

local function seeded(seed: number): () -> number
	return function()
		seed = (seed * 16807) % 2147483647
		return seed / 2147483647
	end
end

return function(T)
	T.describe("Shuffle", function()
		T.it("puts every skill on another button, and each on exactly one", function()
			local seen = {}
			for seed = 1, 300 do
				local order = Shuffle.order(seeded(seed * 7919))
				local found = {}
				for button, skill in order do
					T.truthy(button ~= skill, `button {button} has kept its skill`)
					found[skill] = true
					T.eq(Shuffle.skillOn(order, button), skill)
					T.eq(Shuffle.buttonOf(order, skill), button)
				end
				T.eq(#order, 4)
				T.eq(#found, 4)
				seen[table.concat(order)] = true
			end
			local kinds = 0
			for _ in seen do
				kinds += 1
			end
			T.eq(kinds, 9, "all the orders there are")
		end)
		T.it("without an order everything is where it was", function()
			for i = 1, 4 do
				T.eq(Shuffle.skillOn(nil, i), i)
				T.eq(Shuffle.buttonOf(nil, i), i)
			end
		end)
	end)

	T.describe("Buttons, shuffled", function()
		local ORDER = { 3, 1, 4, 2 }
		local function press(id: string, button: string, casting: string?, frame: number?)
			local character = Roster.All[id]
			local meaning = Buttons.meaning(character, {
				Slots = character.Slots,
				Special = character.Special,
				Order = ORDER,
				Airborne = false,
				Casting = casting,
				Frame = frame,
			}, button)
			return if meaning then `{meaning.How} {meaning.Move}` else nil
		end
		T.it("start what lies on them now; the special stays where it is", function()
			local slots = Roster.All.Gotham.Slots
			for button, skill in ORDER do
				T.eq(press("Gotham", `Skill{button}`), `Start {slots[skill]}`)
			end
			T.eq(press("Gotham", "Special"), `Start {Roster.All.Gotham.Special}`)
		end)
		T.it("second presses and joined buttons go with the skill, not with the place", function()
			-- King Walk is his third skill: now on the first button.
			T.eq(press("Magnus", "Skill1", "KingWalk", 30), "Again KingBump")
			T.truthy(press("Magnus", "Skill3", "KingWalk", 30) ~= "Again KingBump")
			-- The Martian Gambit joins with the second skill: now on the fourth button.
			T.eq(press("Witty", "Skill4", "TractorBeam", 2), "With MartianGambit")
		end)
	end)
end
