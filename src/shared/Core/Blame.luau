--!strict
--[[
	Blame: who has hurt somebody lately, and with what. For the K.O. card, and for people who leave in the middle of a
	fight. Owner: MODES. Pure; the attackers are whatever the caller uses to tell people apart, nil for walls and trams.
]]

export type Record<T> = { By: T?, Move: string, Amount: number, At: number }
export type Ledger<T> = { Record<T> }

local Blame = {}

function Blame.note<T>(ledger: Ledger<T>, by: T?, move: string, amount: number, now: number, keepSeconds: number)
	while ledger[1] and now - ledger[1].At > keepSeconds do
		table.remove(ledger, 1)
	end
	table.insert(ledger, { By = by, Move = move, Amount = amount, At = now })
end

-- What each attacker did within the time, the most first; equals in the order in which they started.
function Blame.people<T>(ledger: Ledger<T>, now: number, seconds: number): { { By: T, Amount: number, Last: number } }
	local list: { { By: T, Amount: number, Last: number } } = {}
	local places: { [any]: number } = {}
	for _, record in ledger do
		local by = record.By
		if by ~= nil and now - record.At <= seconds then
			local place = places[by]
			if not place then
				table.insert(list, { By = by, Amount = 0, Last = 0 })
				place = #list
				places[by] = place
			end
			list[place].Amount += record.Amount
			list[place].Last = record.At
		end
	end
	table.sort(list, function(a, b)
		if a.Amount ~= b.Amount then
			return a.Amount > b.Amount
		end
		return places[a.By] < places[b.By]
	end)
	return list
end

-- The same by move of one attacker (nil: of all) and of nobody at all: the wall they were thrown against.
function Blame.moves<T>(
	ledger: Ledger<T>,
	by: T?,
	now: number,
	seconds: number
): { { Move: string, By: T?, Amount: number } }
	local list: { { Move: string, By: T?, Amount: number } } = {}
	local found: { [string]: { Move: string, By: T?, Amount: number }? } = {}
	for _, record in ledger do
		if now - record.At <= seconds and (by == nil or record.By == nil or record.By == by) then
			local line = found[record.Move]
			if line then
				line.Amount += record.Amount
			else
				local new = { Move = record.Move, By = record.By, Amount = record.Amount }
				found[record.Move] = new
				table.insert(list, new)
			end
		end
	end
	table.sort(list, function(a, b)
		return if a.Amount ~= b.Amount then a.Amount > b.Amount else a.Move < b.Move
	end)
	return list
end

return Blame
