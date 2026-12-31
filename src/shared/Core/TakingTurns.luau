--!strict
-- TakingTurns: two people light a row of lamps by hitting one after the other. The same one twice lights nothing. Pure module.

export type Row = { Lit: number, Last: string? }

local TakingTurns = {}

function TakingTurns.new(): Row
	return { Lit = 0, Last = nil }
end

-- Did this one light a lamp?
function TakingTurns.hit(row: Row, who: string, most: number): boolean
	if row.Last == who or row.Lit >= most then
		return false
	end
	row.Last = who
	row.Lit += 1
	return true
end

function TakingTurns.isFull(row: Row, most: number): boolean
	return row.Lit >= most
end

return TakingTurns
