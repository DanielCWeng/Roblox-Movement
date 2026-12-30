local Buttons = require("../../src/shared/Core/Buttons")
local Roster = require("../Roster")

local function press(id: string, button: string, airborne: boolean?, casting: string?, frame: number?)
	local character = Roster.All[id]
	local meaning = Buttons.meaning(character, {
		Slots = character.Slots,
		Special = character.Special,
		Airborne = airborne == true,
		Casting = casting,
		Frame = frame,
	}, button)
	return if meaning then `{meaning.How} {meaning.Move}` else nil
end

return function(T)
	T.describe("Buttons", function()
		T.it("start the move in their slot, or its air version", function()
			T.eq(press("Gotham", "Skill1"), "Start KnightFork")
			T.eq(press("Gotham", "Skill1", true), "Start ForkStomp")
			T.eq(press("Gotham", "Special", true), "Start Takeback")
			T.eq(press("Gotham", "M1"), nil)
			T.eq(press("Gotham", "Skill9"), nil)
		end)
		T.it("take the second press only inside its window, and only from the same button", function()
			T.eq(press("Magnus", "Skill3", false, "KingWalk", 30), "Again KingBump")
			T.eq(press("Magnus", "Skill3", false, "KingWalk", 10), "Start KingWalk")
			T.eq(press("Magnus", "Skill1", false, "KingWalk", 30), "Start TableSlam")
		end)
		T.it("let the second press repeat while the move offers it", function()
			T.eq(press("Gotham", "Skill3", false, "EnPassant", 30), "Again Stunner")
			T.eq(press("Gotham", "Skill3", false, "Stunner", 28), "Again Stunner")
		end)
		T.it("join another button during the wind-up", function()
			T.eq(press("Hikaru", "Special", false, "Takes", 3), "With TakesBehind")
			T.eq(press("Hikaru", "Special", false, "Takes", 200), "Start Premove")
			T.eq(press("Witty", "Skill2", false, "TractorBeam", 2), "With MartianGambit")
		end)
	end)
end
