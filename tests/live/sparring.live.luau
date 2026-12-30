-- The practice bays and the partner, on the real server code: a player stands there, and they do what they are for.

local roblox = require("@lune/roblox")
local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local Arena = require("./Arena")

-- server/Fight/Behaviours
local SHARED = { Strike = true, Projectile = true, Barrage = true, Grab = true, Counter = true, Domain = true }

return function(T)
	local arena = Arena.new()
	local sparring = arena:get("Sparring.Sparring")
	local place = arena:get("Shared.Config").Place
	local practice = arena:get("Shared.Config").Practice

	local function player(): any
		for _, fighter in arena.fighters.all() do
			if fighter.Player then
				return fighter
			end
		end
		error("nobody has joined")
	end
	local function near(x: number, z: number, reach: number?): any
		for _, fighter in arena.fighters.all() do
			local at = fighter.Root.Position
			if not fighter.Player and math.abs(at.X - x) + math.abs(at.Z - z) < (reach or 6) then
				return fighter
			end
		end
		return nil
	end
	local function inBay(bay: number): any
		local at = place.Training.Bays[bay].At
		return near(at[1], at[2], 25)
	end
	-- Puts the player so many studs in front of a dummy, healthy and open to be hit.
	local function visit(fighter: any, studs: number)
		arena:run(function()
			local own = player()
			local feet = arena.fighters.feet(fighter)
			arena.fighters.place(own, feet * CFrame.new(0, 0, -studs) * CFrame.Angles(0, math.pi, 0))
			arena.fighters.endProtection(own)
			own.State.hp = own.State.maxHp
		end)
		arena:frames(10)
	end
	local function away()
		arena:run(function()
			arena.fighters.place(player(), CFrame.new(-150, 0, -150))
		end)
	end
	-- Hits the fighter from outside the fight, as strong as wanted.
	local function hurt(victim: any, hit: any)
		arena:run(function()
			arena:get("Fight.Hits").deal(player(), victim, hit, { MoveId = "M1_1" })
		end)
	end
	local function knowsItsSkills(fighter: any): boolean
		for _, id in fighter.Slots do
			local kind = fighter.Character.Moves[id].Kind
			if not fighter.Kit.Moves[kind] and not SHARED[kind] then
				return false
			end
		end
		return true
	end
	arena:frames(60)

	T.describe("live sparring", function()
		T.it("four bays and the king on the Board", function()
			for bay in place.Training.Bays do
				assert(inBay(bay), `bay {bay} is empty`)
			end
			T.eq(near(place.BoardDummy[1], place.BoardDummy[2]).Name, practice.KingName)
		end)

		T.it("the one that blocks blocks, and lets go now and then", function()
			local dummy = inBay(2)
			local up, down = 0, 0
			for _ = 1, 360 do
				arena:frames(1)
				if dummy.Guard.blocking then
					up += 1
				else
					down += 1
				end
			end
			assert(up > 300, `blocked {up} of 360 frames`)
			assert(down > 5, "never lets go")
		end)

		T.it("hits back, throws, jumps and dashes when told to", function()
			local dummy = inBay(1)
			visit(dummy, 4)
			local own = player()
			sparring.setDummy(1, "Hit back")
			arena:frames(150)
			assert(own.State.hp < own.State.maxHp, "did not hit back")

			sparring.setDummy(1, "Throw")
			visit(dummy, 20)
			arena:frames(200)
			assert(own.State.hp < own.State.maxHp, "its pawn never arrived")

			sparring.setDummy(1, "Jump")
			local highest, floor = 0, dummy.Root.Position.Y
			for _ = 1, 120 do
				arena:frames(1)
				highest = math.max(highest, dummy.Root.Position.Y - floor)
			end
			assert(highest > 3, `jumped {highest} studs`)

			sparring.setDummy(1, "Dash")
			local widest, from = 0, dummy.Root.Position
			for _ = 1, 120 do
				arena:frames(1)
				widest = math.max(widest, (dummy.Root.Position - from).Magnitude)
			end
			assert(widest > 6, `dashed {widest} studs`)
			sparring.setDummy(1, "Stand")
			away()
		end)

		T.it("guards after the first hit", function()
			sparring.setDummy(1, "Block after first hit")
			local dummy = inBay(1)
			arena:frames(40)
			assert(not dummy.Guard.blocking, "blocks before anything has happened")
			hurt(dummy, { Damage = 3, Stun = 15 })
			arena:frames(40)
			assert(dummy.Guard.blocking, "does not block")
			sparring.setDummy(1, "Stand")
		end)

		T.it("comes back to its place and heals", function()
			local dummy = inBay(1)
			local home = dummy.Root.Position
			hurt(dummy, { Damage = 20, Down = 30, Launch = { Distance = 14, Height = 3 } })
			arena:frames(70)
			assert((dummy.Root.Position - home).Magnitude > 5, "was not moved")
			arena:frames(400)
			assert((dummy.Root.Position - home).Magnitude < 3, "did not go home")
			T.eq(dummy.State.hp, dummy.State.maxHp)
		end)

		T.it("stands up again after a K.O. as somebody new", function()
			local dummy = inBay(1)
			hurt(dummy, { Damage = 500, Down = 30 })
			arena:frames(10)
			assert(dummy.State.dead, "survived 500 damage")
			arena:frames(200)
			local new = inBay(1)
			assert(new and new ~= dummy and not new.State.dead, "nobody came back")
		end)

		for _, id in { "Gotham", "Witty", "Magnus", "Hikaru", "Fischer", "Niemann" } do
			T.it(`a partner plays {id}`, function()
				sparring.setBayPartner(4, id, "Hard")
				arena:frames(5)
				local partner = inBay(4)
				T.eq(partner.Character.Id, id)
				local used: { [string]: number } = {}
				local link = arena:get("Events").MoveStarted:Connect(function(cast)
					if cast.Fighter == partner then
						used[cast.MoveId] = (used[cast.MoveId] or 0) + 1
					end
				end)
				visit(partner, 14)
				local own = player()
				local lowest = own.State.maxHp
				for _ = 1, 20 do -- against somebody who only stands there
					arena:frames(60)
					lowest = math.min(lowest, own.State.hp)
					own.State.hp = own.State.maxHp
				end
				link:Disconnect()
				local punches, skills = 0, 0
				for move, count in used do
					if string.sub(move, 1, 3) == "M1_" then
						punches += count
					else
						skills += count
					end
				end
				assert(punches >= 6, `{punches} punches in 20 seconds`)
				-- Skills whose lane has not written them yet are refused, and that is not the partner's fault.
				if knowsItsSkills(partner) then
					assert(skills >= 2, `{skills} skills in 20 seconds`)
				end
				assert(lowest < own.State.maxHp, "never touched anybody")
			end)
		end

		T.it("a partner awakens when its meter is full, and goes home when nobody is there", function()
			sparring.setBayPartner(4, "Gotham", "Hard")
			arena:frames(5)
			local partner = inBay(4)
			visit(partner, 14)
			arena:run(function()
				partner.Eval.value = arena:get("Shared.Config").Fight.Eval.Max
			end)
			local awakenings = arena:get("Fight.Awakenings")
			for _ = 1, 20 do
				arena:frames(30)
				if awakenings.isAwake(partner) then
					break
				end
			end
			assert(awakenings.isAwake(partner), "never pressed G")
			arena:frames(240)
			local at = place.Training.Bays[4].At
			local off = math.huge
			for _ = 1, 45 do -- it may just have opened its domain, and that takes its time
				if player().Arena == "Town" then
					away()
				end
				arena:frames(60)
				off = (partner.Root.Position - Vector3.new(at[1], partner.Root.Position.Y, at[2])).Magnitude
				if off < 3 then
					break
				end
			end
			assert(off < 3, `is {off} studs from its bay`)
		end)

		T.it("nothing went wrong on the way", function()
			local real = {}
			for _, line in arena:errors() do
				if not string.find(line, "has no behaviour for") then -- characters whose lane is not done yet
					table.insert(real, line)
				end
			end
			T.eq(table.concat(real, "\n"), "")
		end)
	end)
end
