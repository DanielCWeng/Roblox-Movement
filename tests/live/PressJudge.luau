--[[
	PressJudge: from everything that was noted around one press to a list of what was wrong with it. Pure module.

	A press has to end in one of two ways: the whole move, on the player's screen as on the server, or a "no" that is said
	at once. Everything else has a name in Kinds.
]]

export type Wrong = { Kind: string, Note: string }
export type Trial = {
	button: string,
	at: number, -- when the button went down
	log: { any }, -- see Presses.connect
	lag: number, -- seconds one way, at worst
	errors: { string },
	gone: { string }, -- moves that had been ready and aren't any more
	shownGone: { string }, -- moves the player's screen says are used up, and the server doesn't
	damage: number,
	full: number?, -- what the move does to the same opponent when nothing disturbs it
}

local Judge = {}

-- In the order of the table in the report.
Judge.Kinds = {
	"taken back", -- begun on the screen, then gone: the server never did it
	"flicker", -- begun, gone, begun again
	"another move", -- the screen began one move, the server did another
	"unseen", -- the server did it, the screen never showed it
	"cut short", -- ended by neither its own end nor a blow
	"damage missing", -- it came to its end and did less than it does
	"flash without a hit", -- the screen showed a hit the server never dealt
	"cooldown for nothing", -- used up without having been done
	"cooldown only shown", -- greyed out, though the server has it ready
	"no sign", -- nothing happened, and nothing said why
	"no said late", -- it said so, but after the player had given up waiting
	"no, then yes",
	"eaten", -- the press never left the player's hands
	"came too late", -- a kept press that came when nobody expected it any more
	"refused", -- a press that should have worked, with a proper no
	"error",
}

local AT_ONCE = 0.25 -- seconds after which a "no" is no answer any more
local STILL_MINE = 0.36 -- seconds after which a move doesn't belong to its press any more
-- Reasons that have to do with the moment, not with what the move needs.
local TIMING = { Busy = true, Stunned = true, Locked = true, Cooldown = true, TooEarly = true }
local FAIR_ENDS = { Done = true, Hit = true, Knockout = true, Chain = true, With = true, Dash = true }

local function first(log: { any }, what: string, test: ((any) -> boolean)?, from: number?): any
	for _, entry in log do
		if entry.what == what and entry.t >= (from or -math.huge) - 1e-6 and (not test or test(entry)) then
			return entry
		end
	end
	return nil
end

local function count(log: { any }, what: string, test: (any) -> boolean): number
	local n = 0
	for _, entry in log do
		n += if entry.what == what and test(entry) then 1 else 0
	end
	return n
end

-- case: from PressCases.
function Judge.judge(trial: Trial, case: any): { Wrong }
	local log, at = trial.log, trial.at
	local found: { Wrong } = {}
	local function wrong(kind: string, note: string)
		table.insert(found, { Kind = kind, Note = note })
	end
	local function ms(t: number): string
		return `{math.round((t - at) * 1000)} ms`
	end

	for _, text in trial.errors do
		wrong("error", string.sub(text, 1, 300))
	end

	local sent = first(log, "sent", function(e)
		return e.button == trial.button and e.down
	end, at)
	local seq = sent and sent.seq
	local no = first(log, "no", function(e)
		return e.button == trial.button and e.reason ~= "Replaced"
	end, at)
	local function own(e: any): boolean
		return seq ~= nil and e.seq == seq
	end
	local start = seq and first(log, "start", own, at)
	local began = first(log, "seen", function(e)
		return seq ~= nil and (e.id == -seq or (start and e.id == start.id))
	end, at)
	local confirmed = seq and first(log, "confirm", own, at)
	-- A front dash strikes when it arrives: that comes later, but not late.
	local answered = if trial.button == "Dash" then first(log, "ownDash", nil, at) or began else began

	-- A scene of somebody else has taken the player along: that is what they see, and it is an answer.
	local taken = case.Taken and first(log, "hands", nil, at) ~= nil

	-- What the server made of it.
	local did: string? = nil
	if start then
		did = start.move
	elseif trial.button == "Dash" then
		local dash = first(log, "dash", nil, at)
		did = if confirmed and dash then dash.kind else nil
	elseif trial.button == "Awaken" then
		local awaken = first(log, "awaken", nil, at)
			or first(log, "start", function(e)
				return e.move == "Domain" or e.move == "EmptyChair"
			end, at)
		did = if awaken then awaken.move or "Awakening" else nil
	elseif trial.button == "Block" then
		did = if first(log, "block", function(e)
				return e.on
			end, at)
			then "Block"
			else nil
	elseif confirmed then
		did = "second press"
	end

	if not did then
		if
			began
			or first(log, "ownDash", own, at)
			or (seq and first(log, "ownDash", function(e)
				return e.id == -seq
			end, at))
		then
			-- Hit before the server knew of it: the player sees the blow, and that is a reason.
			local struck = taken or first(log, "stunned", nil, at - trial.lag)
			if not struck then
				wrong("taken back", `{if began then began.move else "dash"}: {if no then no.reason else "no reason"}`)
			end
		end
		local handsFull = trial.button == "Block"
		if not no and not handsFull and not case.Taken then
			if sent then
				wrong("no sign", if case.Why then case.Why else "")
			else
				wrong("eaten", case.Why or "")
			end
		elseif no and no.t - at > AT_ONCE and not taken then
			wrong("no said late", `{no.reason} after {ms(no.t)}`)
		end
		if case.Works and ((handsFull and not case.Kept) or (no and TIMING[no.reason])) then
			wrong("refused", if no then no.reason else "no block")
		end
		if #trial.gone > 0 and not (no and no.reason == "Misfire") then
			wrong("cooldown for nothing", table.concat(trial.gone, ", "))
		end
	else
		if no and not (case.Presses and case.Presses > 1) then
			wrong("no, then yes", `{no.reason} after {ms(no.t)}, {did}`)
		end
		if start then
			if not began then
				wrong("unseen", did)
			elseif began.id < 0 and began.move ~= start.move then
				wrong("another move", `{began.move} on the screen, {start.move} on the server`)
			end
			local again = count(log, "seen", function(e)
				return e.t >= at and (e.id == -(seq :: number) or e.id == start.id) and e.move == start.move
			end)
			if
				again > 1
				and not first(log, "turn", function(e)
					return e.id == start.id and e.move == start.move
				end)
			then
				wrong("flicker", did)
			end
			if answered and answered.t - at > STILL_MINE + trial.lag * 2 then
				wrong("came too late", `{did} after {ms(answered.t)}`)
			end
			local ended = first(log, "ended", function(e)
				return e.id == start.id
			end, at)
			local struck = first(log, "stunned", nil, at)
			local intoScene = ended and ended.reason == "Scene" and (case.Taken or trial.button == "Awaken")
			if ended and not FAIR_ENDS[ended.reason] and not intoScene then
				wrong("cut short", `{did}: {ended.reason} after {ms(ended.t)}`)
			elseif ended and ended.reason == "Done" then
				local over = first(log, "over", function(e)
					return e.id == start.id or e.id == -(seq :: number)
				end, at)
				if over and over.reason ~= "Done" and over.reason ~= "Chain" and not struck then
					wrong("cut short", `{did}: on the screen, {over.reason}`)
				end
				if trial.full and trial.damage < trial.full * 0.7 - 0.5 and not struck then
					wrong("damage missing", string.format("%s: %.1f of %.1f", did, trial.damage, trial.full))
				end
			end
		end
	end

	for _, touch in log do
		if touch.what == "touch" and touch.t >= at then
			local blow = first(log, "blow", function(e)
				return e.mine and e.move == touch.move
			end, touch.t - trial.lag - 0.3)
			if not blow and not taken and not first(log, "stunned", nil, at) then
				wrong("flash without a hit", touch.move)
			end
		end
	end
	if #trial.shownGone > 0 then
		wrong("cooldown only shown", table.concat(trial.shownGone, ", "))
	end
	return found
end

return Judge
