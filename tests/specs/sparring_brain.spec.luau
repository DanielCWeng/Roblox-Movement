local Config = require("../../src/shared/Config")
local SparringBrain = require("../../src/shared/Core/SparringBrain")

local S = Config.Practice.Sparring
local DT = 1 / 60

-- Small deterministic random number generator (so failures are reproducible).
local function lcg(seed: number): () -> number
	local state = seed % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	return function()
		state = (state * 16807) % 2147483647
		return (state - 1) / 2147483646
	end
end

local function view(now: number, overrides: { [string]: any }?): any
	local v = {
		now = now,
		distance = 20,
		selfCanAct = true,
		selfStunned = false,
		selfBusy = false,
		selfBlocking = false,
		selfSwingSerial = 0,
		targetDown = false,
		targetAttackSerial = 0,
		targetActiveAt = nil,
		sideDashReady = true,
		frontDashReady = false,
	}
	for k, x in overrides or {} do
		v[k] = x
	end
	return v
end

local function has(cmds: { any }, pred: (any) -> boolean): boolean
	for _, c in cmds do
		if pred(c) then
			return true
		end
	end
	return false
end

local function isDefence(c: any): boolean
	return (c.Type == "Block" and c.Down == true) or (c.Type == "Dash" and c.Kind == "Side")
end

local function isAttack(c: any): boolean
	return c.Type == "M1" or (c.Type == "Dash" and c.Kind == "Front")
end

-- A tiny stand-in for the dummy's fighter: M1 presses start a 0.27 s swing when it's free.
local function newSim()
	return { busyUntil = -math.huge, serial = 0 }
end
local function apply(sim: any, cmds: { any }, v: any)
	for _, c in cmds do
		if c.Type == "M1" and v.selfCanAct and not v.selfBusy then
			sim.serial += 1
			sim.busyUntil = v.now + 0.27
		end
	end
end

return function(T)
	local N = S.Difficulties.Normal

	T.describe("Sparring brain: config", function()
		T.it("defaults to Normal with the spec's starting values", function()
			T.eq(S.DefaultDifficulty, "Normal")
			T.near(N.ReactionSeconds, 0.25, 1e-9)
			T.near(N.BlockChance, 0.30, 1e-9)
			T.near(N.DashChance, 0.15, 1e-9)
			T.near(N.ParryChance, 0.05, 1e-9)
			T.near(S.PostComboPauseSeconds, 0.6, 1e-9)
		end)
		T.it("Easy < Normal < Hard on every axis, and chances never add past 100%", function()
			local E, H = S.Difficulties.Easy, S.Difficulties.Hard
			T.truthy(E.ReactionSeconds > N.ReactionSeconds and N.ReactionSeconds > H.ReactionSeconds)
			for _, k in { "BlockChance", "DashChance", "ParryChance", "Aggression" } do
				T.truthy(E[k] < N[k] and N[k] < H[k], k)
			end
			for name, d in S.Difficulties do
				T.truthy(d.BlockChance + d.DashChance + d.ParryChance <= 1, name)
			end
		end)
	end)

	T.describe("Sparring brain: reactions", function()
		T.it("a reaction delay is never under the floor and stays within the jitter", function()
			for _, d in S.Difficulties do
				for i = 0, 100 do
					local r = i / 101
					local delay = SparringBrain.reactionDelay(S, d, r)
					T.truthy(delay >= S.MinReactionSeconds - 1e-9)
					T.truthy(delay >= DT, "never the first frame")
					T.truthy(delay <= d.ReactionSeconds * (1 + S.ReactionJitter) + 1e-9)
					T.truthy(delay >= math.max(S.MinReactionSeconds, d.ReactionSeconds * (1 - S.ReactionJitter)) - 1e-9)
				end
			end
		end)

		T.it("never defends before its reaction delay", function()
			local defended = 0
			for seed = 1, 300 do
				local b = SparringBrain.new(S, "Normal", lcg(seed))
				SparringBrain.activate(b, 0)
				local t0 = 3
				local t = 0
				local first = nil
				while t < t0 + 1.5 do
					local serial = if t >= t0 then 1 else 0
					local cmds =
						SparringBrain.update(b, view(t, { targetAttackSerial = serial, targetActiveAt = t0 + 0.3 }))
					if t < t0 then
						T.falsy(has(cmds, isDefence), "defended before any attack")
					elseif not first and has(cmds, isDefence) then
						first = t
					end
					t += DT
				end
				if first then
					defended += 1
					local floor = math.max(S.MinReactionSeconds, N.ReactionSeconds * (1 - S.ReactionJitter))
					T.truthy(
						first - t0 >= floor - 1e-6,
						string.format("seed %d reacted after %.3f s", seed, first - t0)
					)
				end
			end
			T.truthy(defended > 100, "it defended in some runs (" .. defended .. ")")
		end)

		T.it("doesn't swing the instant you step into range", function()
			for seed = 1, 100 do
				local b = SparringBrain.new(S, "Hard", lcg(seed))
				SparringBrain.activate(b, 0)
				local tIn = 4 -- far away until here, then in range
				local t = 0
				while t < tIn + 1 do
					local d = if t >= tIn then 3 else 30
					local cmds = SparringBrain.update(b, view(t, { distance = d }))
					if has(cmds, function(c)
						return c.Type == "M1"
					end) then
						T.truthy(t - tIn >= S.MinReactionSeconds - 1e-6, string.format("swung %.3f s after", t - tIn))
						break
					end
					t += DT
				end
			end
		end)
	end)

	T.describe("Sparring brain: fair offence", function()
		T.it("never attacks while it can't act (stun, hitstop, ragdoll)", function()
			for seed = 1, 50 do
				local b = SparringBrain.new(S, "Hard", lcg(seed))
				SparringBrain.activate(b, 0)
				local rng = lcg(seed + 1000)
				local t = 0
				while t < 12 do
					local canAct = rng() < 0.5
					local v = view(t, {
						distance = 3,
						selfCanAct = canAct,
						selfStunned = not canAct and rng() < 0.5,
						frontDashReady = true,
					})
					local cmds = SparringBrain.update(b, v)
					if not canAct then
						T.falsy(has(cmds, isAttack), string.format("attacked while unable to act at %.2f", t))
					end
					t += DT
				end
			end
		end)

		T.it("never attacks a player who is down or in wake-up i-frames, and waits a reaction after", function()
			for seed = 1, 50 do
				local b = SparringBrain.new(S, "Hard", lcg(seed))
				SparringBrain.activate(b, 0)
				local sim = newSim()
				local t = 0
				local downFrom, downTo = 2, 3.5
				while t < 6 do
					local down = t >= downFrom and t < downTo
					local v = view(t, {
						distance = 3,
						targetDown = down,
						selfBusy = t < sim.busyUntil,
						selfSwingSerial = sim.serial,
					})
					local cmds = SparringBrain.update(b, v)
					if t >= downFrom and t < downTo + S.MinReactionSeconds then
						T.falsy(has(cmds, isAttack), string.format("attacked a downed player at %.2f", t))
					end
					apply(sim, cmds, v)
					t += DT
				end
			end
		end)

		T.it("pauses after a full combo so the player can fight back", function()
			for seed = 1, 50 do
				local b = SparringBrain.new(S, "Hard", lcg(seed))
				SparringBrain.activate(b, 0)
				local sim = newSim()
				local t = 0
				local comboEnded = nil
				local checked = false
				while t < 20 and not checked do
					local v = view(t, { distance = 3, selfBusy = t < sim.busyUntil, selfSwingSerial = sim.serial })
					local cmds = SparringBrain.update(b, v)
					local before = sim.serial
					apply(sim, cmds, v)
					if comboEnded == nil and sim.serial == S.ComboHits and before == S.ComboHits - 1 then
						comboEnded = sim.busyUntil -- the 4th swing finishes here
					end
					if comboEnded and sim.serial > S.ComboHits then
						T.truthy(
							t - comboEnded >= S.PostComboPauseSeconds - 1e-6,
							string.format("only paused %.3f s", t - comboEnded)
						)
						checked = true
					end
					t += DT
				end
				T.truthy(checked, "seed " .. seed .. " never started a second combo")
			end
		end)

		T.it("strings exactly ComboHits swings, then backs off to spacing range", function()
			local b = SparringBrain.new(S, "Normal", lcg(7))
			SparringBrain.activate(b, 0)
			local sim = newSim()
			local t = 0
			local sawBackOff = false
			while t < 10 do
				local v = view(t, { distance = 3, selfBusy = t < sim.busyUntil, selfSwingSerial = sim.serial })
				local cmds = SparringBrain.update(b, v)
				apply(sim, cmds, v)
				if b.phase == "Pause" then
					T.truthy(sim.serial % S.ComboHits == 0, "paused after a whole string")
					sawBackOff = sawBackOff
						or has(cmds, function(c)
							return c.Type == "Walk" and c.Mode == "Range" and c.Range == S.SpacingStuds
						end)
				end
				t += DT
			end
			T.truthy(sim.serial >= S.ComboHits)
			T.truthy(sawBackOff)
		end)
	end)

	T.describe("Sparring brain: the first partner", function()
		local First = S.Difficulties.First
		local function isWinded(on: boolean): (any) -> boolean
			return function(c)
				return c.Type == "Winded" and c.On == on
			end
		end

		T.it("stands there winded after its string, where it is, and says when it is over", function()
			local b = SparringBrain.new(S, "First", lcg(5))
			SparringBrain.activate(b, 0)
			local sim, t = newSim(), 0
			local from, to: number? = nil, nil
			while t < 30 and not to do
				local v = view(t, { distance = 3, selfBusy = t < sim.busyUntil, selfSwingSerial = sim.serial })
				local cmds = SparringBrain.update(b, v)
				apply(sim, cmds, v)
				if has(cmds, isWinded(true)) then
					from = t
				elseif has(cmds, isWinded(false)) then
					to = t
				elseif from then
					T.falsy(has(cmds, isAttack), "swung while winded")
					T.truthy(has(cmds, function(c)
						return c.Type == "Walk" and c.Mode == "Hold"
					end))
				end
				t += DT
			end
			T.truthy(from and to)
			T.near(to - from, First.WindedSeconds, 0.05)
		end)

		T.it("its time begins when the other one is on their feet", function()
			local b = SparringBrain.new(S, "First", lcg(5))
			SparringBrain.activate(b, 0)
			b.phase, b.winded, b.pauseUntil = "Pause", true, 1 + First.WindedSeconds
			SparringBrain.update(b, view(2, { targetDown = true }))
			SparringBrain.update(b, view(2 + First.WindedSeconds - 0.1))
			T.eq(b.phase, "Pause")
			T.truthy(has(SparringBrain.update(b, view(2 + First.WindedSeconds + 0.1)), isWinded(false)))
		end)

		T.it("a blow ends it at once, and so does turning it off", function()
			local b = SparringBrain.new(S, "First", lcg(5))
			SparringBrain.activate(b, 0)
			b.phase, b.winded, b.pauseUntil = "Pause", true, 99
			T.truthy(has(SparringBrain.update(b, view(1, { selfStunned = true, selfCanAct = false })), isWinded(false)))
			T.truthy(has(SparringBrain.deactivate(b), isWinded(false)))
		end)

		-- How often it blocks a string of somebody who has thrown so many punches without a skill.
		local function blocks(punches: number): number
			local b = SparringBrain.new(S, "First", lcg(11))
			local count, n = 0, 2000
			for i = 1, n do
				SparringBrain.activate(b, i * 10)
				b.pending = nil
				SparringBrain.update(b, view(i * 10, { targetAttackSerial = i, targetMashed = punches }))
				if b.pending and b.pending.choice == "Block" then
					count += 1
				end
			end
			return count / n
		end
		T.it("blocks more often the longer somebody only hammers", function()
			T.near(blocks(0), First.BlockChance, 0.03)
			T.near(blocks(S.ComboHits), First.BlockChance, 0.03, "one string is no hammering")
			T.near(blocks(S.ComboHits * 2), First.BlockChance + First.MashBlockChance, 0.04)
			T.near(blocks(99), First.BlockChance + First.MashBlockChance, 0.04)
		end)

		T.it("the answer to it is short: SoftHits punches and no skill", function()
			local b = SparringBrain.new(S, "First", lcg(3))
			SparringBrain.activate(b, 0)
			b.soft = true
			local sim, t = newSim(), 0
			while t < 20 and b.phase ~= "Pause" do
				local v = view(t, { distance = 3, selfBusy = t < sim.busyUntil, selfSwingSerial = sim.serial })
				local cmds = SparringBrain.update(b, v)
				T.falsy(has(cmds, function(c)
					return c.Type == "Skill"
				end))
				apply(sim, cmds, v)
				t += DT
			end
			T.eq(sim.serial, First.SoftHits)
		end)
	end)

	T.describe("Sparring brain: defence by chance", function()
		T.it("chooseDefence splits rolls by the configured chances", function()
			for name, d in S.Difficulties do
				local counts = { Block = 0, Dash = 0, Parry = 0, None = 0 }
				local rng = lcg(42)
				local n = 20000
				for _ = 1, n do
					local c = SparringBrain.chooseDefence(d, rng())
					counts[c] += 1
				end
				T.near(counts.Block / n, d.BlockChance, 0.015, name .. " block")
				T.near(counts.Dash / n, d.DashChance, 0.015, name .. " dash")
				T.near(counts.Parry / n, d.ParryChance, 0.01, name .. " parry")
			end
		end)

		T.it("over many attack strings the brain's choices match the chances", function()
			local counts = { Block = 0, Dash = 0, Parry = 0, None = 0 }
			local n = 4000
			local b = SparringBrain.new(S, "Normal", lcg(99))
			for i = 1, n do
				SparringBrain.activate(b, i * 10)
				b.pending = nil
				SparringBrain.update(b, view(i * 10, { targetAttackSerial = i }))
				local choice = if b.pending then b.pending.choice else "None"
				counts[choice] += 1
			end
			T.near(counts.Block / n, N.BlockChance, 0.03, "block")
			T.near(counts.Dash / n, N.DashChance, 0.025, "dash")
			T.near(counts.Parry / n, N.ParryChance, 0.015, "parry")
			T.near(counts.None / n, 1 - N.BlockChance - N.DashChance - N.ParryChance, 0.03, "takes the hit")
		end)

		T.it("one roll per string: chained attacks don't re-roll", function()
			local b = SparringBrain.new(S, "Normal", function()
				return 0.2 -- every roll is "Block"
			end)
			SparringBrain.activate(b, 0)
			local presses = 0
			local t = 5
			local serial = 0
			while t < 6.5 do
				if t < 6 and math.floor((t - 5) / 0.27) + 1 > serial then
					serial += 1 -- a 4-hit string, one attack every 0.27 s
				end
				for _, c in SparringBrain.update(b, view(t, { targetAttackSerial = serial })) do
					if c.Type == "Block" and c.Down then
						presses += 1
					end
				end
				t += DT
			end
			T.eq(serial, 4)
			T.eq(presses, 1, "one block for the whole string")
		end)

		T.it("a block is held while the string continues, then released", function()
			local b = SparringBrain.new(S, "Normal", function()
				return 0 -- block, shortest reaction
			end)
			SparringBrain.activate(b, 0)
			local t = 5
			local down, up = nil, nil
			local serial = 0
			while t < 8 do
				if t < 6 and math.floor((t - 5) / 0.27) + 1 > serial then
					serial += 1
				end
				local cmds = SparringBrain.update(b, view(t, { targetAttackSerial = serial }))
				for _, c in cmds do
					if c.Type == "Block" and c.Down and not down then
						down = t
					elseif c.Type == "Block" and not c.Down and down and not up then
						up = t
					end
				end
				t += DT
			end
			T.truthy(down and up, "blocked and let go")
			T.truthy(up >= 6 + S.BlockHoldSeconds - 0.05, "held through the string")
		end)

		T.it("a parry presses block just before the hit is due", function()
			local seq = {}
			local b = SparringBrain.new(S, "Normal", function()
				return table.remove(seq, 1) or 0.5
			end)
			SparringBrain.activate(b, 0)
			seq = { N.BlockChance + N.DashChance + 0.01 } -- next roll: parry
			local t0 = 5
			local due = t0 + 0.6
			local pressed = nil
			local t = t0
			while t < t0 + 1 and not pressed do
				local cmds = SparringBrain.update(b, view(t, { targetAttackSerial = 1, targetActiveAt = due }))
				if has(cmds, function(c)
					return c.Type == "Block" and c.Down
				end) then
					pressed = t
				end
				t += DT
			end
			T.truthy(pressed, "pressed")
			T.truthy(due - pressed <= S.ParryLeadSeconds + 1e-6 and due - pressed >= -DT, "inside the parry window")
			T.truthy(
				due - pressed < Config.Feel.Parry.WindowFrames / Config.Feel.FPS,
				"the hit lands inside the parry window"
			)
		end)
	end)

	T.describe("Sparring brain: turning off", function()
		local ok = { partnerInGame = true, sameCharacter = true, partnerAlive = true, distance = 10 }
		local function with(k: string, v: any)
			local c = table.clone(ok)
			c[k] = v
			return c
		end
		T.it("keeps going while everything is fine", function()
			T.eq(SparringBrain.stopReason(S, ok), nil)
			T.eq(SparringBrain.stopReason(S, with("distance", S.StopDistanceStuds)), nil)
		end)
		T.it("stops when the player leaves", function()
			T.eq(SparringBrain.stopReason(S, with("partnerInGame", false)), "Left")
		end)
		T.it("stops when the player resets (new character)", function()
			T.eq(SparringBrain.stopReason(S, with("sameCharacter", false)), "Reset")
		end)
		T.it("stops when the player dies", function()
			T.eq(SparringBrain.stopReason(S, with("partnerAlive", false)), "Died")
		end)
		T.it("stops when the player walks too far away", function()
			T.eq(SparringBrain.stopReason(S, with("distance", S.StopDistanceStuds + 0.1)), "TooFar")
		end)
		T.it("switched off it does nothing and lets go of block", function()
			local b = SparringBrain.new(S, "Normal", lcg(3))
			SparringBrain.activate(b, 0)
			local release = SparringBrain.deactivate(b)
			T.truthy(has(release, function(c)
				return c.Type == "Block" and c.Down == false
			end))
			T.falsy(SparringBrain.isActive(b))
			for i = 0, 300 do
				T.eq(#SparringBrain.update(b, view(i * DT, { distance = 3, targetAttackSerial = i })), 0)
			end
		end)
	end)
	T.describe("Sparring brain: ragdoll escape and Zugzwang (combat systems v2)", function()
		local function isEscape(c: any): boolean
			return c.Type == "Dash" and c.Escape == true
		end
		-- Knock it down at t=1 and run 1.5 s; returns when (if ever) it escaped.
		local function knockdown(difficulty: string, seed: number, canEscape: boolean): number?
			local b = SparringBrain.new(S, difficulty, lcg(seed))
			SparringBrain.activate(b, 0)
			for i = 0, 59 do
				SparringBrain.update(b, view(i * DT))
			end
			for i = 60, 150 do
				local t = i * DT
				local cmds = SparringBrain.update(
					b,
					view(t, { selfRagdolled = true, selfCanEscape = canEscape, selfCanAct = false, selfStunned = true })
				)
				if has(cmds, isEscape) then
					return t
				end
			end
			return nil
		end
		T.it("never escapes when its Clock (or the knockdown) doesn't allow it", function()
			for seed = 1, 60 do
				T.eq(knockdown("Hard", seed, false), nil, "escaped without Clock time, seed " .. seed)
			end
		end)
		T.it("escapes a reaction after the knockdown, never on the first frame", function()
			local escaped = 0
			for seed = 1, 60 do
				local t = knockdown("Hard", seed, true)
				if t then
					escaped += 1
					T.truthy(t - 1 >= S.MinReactionSeconds - 1e-9, "escaped too fast: " .. (t - 1))
				end
			end
			T.truthy(escaped > 0)
		end)
		T.it("escape rate scales with difficulty (Easy < Normal < Hard), close to EscapeChance", function()
			local rates = {}
			for _, name in { "Easy", "Normal", "Hard" } do
				local n = 0
				for seed = 1, 400 do
					if knockdown(name, seed * 7 + 1, true) then
						n += 1
					end
				end
				rates[name] = n / 400
				T.near(rates[name], S.Difficulties[name].EscapeChance, 0.08, name .. " escape rate")
			end
			T.truthy(rates.Easy < rates.Normal and rates.Normal < rates.Hard)
		end)
		T.it("opens, punishes and finishes with skills that reach, and only those", function()
			local skills = {
				{ Button = "Skill1", Role = "Opener", Reach = 14 },
				{ Button = "Skill2", Role = "Punish", Reach = 9 },
				{ Button = "Skill3", Role = "Finisher", Reach = 6 },
			}
			local used = {}
			for seed = 1, 60 do
				local b = SparringBrain.new(S, "Hard", lcg(seed))
				SparringBrain.activate(b, 0)
				local distance, swings, attack = 20, 0, 0
				for i = 0, 60 * 20 do
					local isOpen = i % 300 > 250
					if i % 300 == 251 then
						attack += 1
					end
					local cmds = SparringBrain.update(
						b,
						view(i * DT, {
							distance = distance,
							skills = skills,
							selfSwingSerial = swings,
							targetAttackSerial = attack,
							targetOpenSeconds = if isOpen then 0.4 else 0,
						})
					)
					for _, c in cmds do
						if c.Type == "Skill" then
							used[c.Button] = (used[c.Button] or 0) + 1
							local skill = skills[tonumber(string.sub(c.Button, -1)) :: number]
							T.truthy(distance <= skill.Reach, `{c.Button} from {distance} studs`)
						elseif c.Type == "M1" and i % 20 == 0 then
							swings += 1
						elseif c.Type == "Walk" and c.Mode == "Range" then
							distance += math.sign(c.Range - distance) * 16 * DT
						end
					end
				end
			end
			for _, skill in skills do
				T.truthy(
					(used[skill.Button] or 0) >= 10,
					`{skill.Role} was used {used[skill.Button]} times in 20 minutes`
				)
			end
		end)
		T.it("awakens a moment after the meter is full, once", function()
			local b = SparringBrain.new(S, "Normal", lcg(4))
			SparringBrain.activate(b, 0)
			local pressed = {}
			for i = 0, 60 * 3 do
				for _, c in SparringBrain.update(b, view(i * DT, { awakenWithin = if i * DT < 1 then nil else 60 })) do
					if c.Type == "Awaken" then
						table.insert(pressed, i * DT)
					end
				end
			end
			T.truthy(pressed[1] and pressed[1] > 1 + S.MinReactionSeconds, "at once, or never")
			T.truthy(#pressed <= 2, `{#pressed} presses`)
		end)
		T.it("comes in through the air now and then, sometimes with a second jump, and never with a third", function()
			local jumps, seconds = 0, 0
			for seed = 1, 200 do
				local b = SparringBrain.new(S, "Normal", lcg(seed))
				SparringBrain.activate(b, 0)
				local leftAt, used = nil, 0
				for i = 0, 60 * 4 do
					local now = i * DT
					if leftAt and now - leftAt > 0.7 then
						leftAt, used = nil, 0
					end
					for _, c in SparringBrain.update(b, view(now, { distance = 12, selfAirborne = leftAt ~= nil })) do
						if c.Type == "Jump" then
							leftAt = leftAt or now
							used += 1
							jumps += if used == 1 then 1 else 0
							seconds += if used == 2 then 1 else 0
							T.truthy(used <= 2, "a third one")
						end
					end
				end
			end
			T.truthy(jumps > 15 and jumps < 150, `{jumps} jumps in 200 fights`)
			T.truthy(seconds > jumps * 0.3 and seconds < jumps, `{seconds} of {jumps} with a second one`)
		end)
		T.it("in Zugzwang it never tries to block or parry", function()
			for seed = 1, 40 do
				local b = SparringBrain.new(S, "Hard", lcg(seed))
				SparringBrain.activate(b, 0)
				for i = 0, 240 do
					local cmds = SparringBrain.update(
						b,
						view(i * DT, { distance = 3, targetAttackSerial = math.floor(i / 60), selfCanBlock = false })
					)
					T.falsy(
						has(cmds, function(c)
							return c.Type == "Block" and c.Down == true
						end),
						"blocked in Zugzwang"
					)
				end
			end
		end)
		T.it("in a saddle, where nobody can block, it gets out of the way instead", function()
			local dodges = 0
			for seed = 1, 40 do
				local b = SparringBrain.new(S, "Hard", lcg(seed))
				SparringBrain.activate(b, 0)
				for i = 0, 240 do
					local cmds = SparringBrain.update(
						b,
						view(i * DT, { distance = 3, targetAttackSerial = math.floor(i / 60), selfHasGuard = false })
					)
					T.falsy(
						has(cmds, function(c)
							return c.Type == "Block" and c.Down == true
						end),
						"blocked without a guard"
					)
					dodges += if has(cmds, function(c)
							return c.Type == "Dash" and c.Kind == "Side"
						end)
						then 1
						else 0
				end
			end
			T.truthy(dodges > 40, `{dodges} dodges in 40 fights`)
		end)
	end)
end
