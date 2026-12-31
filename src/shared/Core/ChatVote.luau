--!strict
--[[
	ChatVote: a wall of messages choosing between a rule on the left and one on the right. It begins even; every hit brings
	votes for one side. Nothing in it is chance: whoever hits more has the say. Pure module.
]]

export type Vote = { Left: number, Right: number }

local ChatVote = {}

local START = 50

function ChatVote.new(): Vote
	return { Left = START, Right = START }
end

function ChatVote.add(vote: Vote, side: "Left" | "Right", votes: number)
	if side == "Left" then
		vote.Left += votes
	else
		vote.Right += votes
	end
end

-- Of a hundred, for the left one.
function ChatVote.share(vote: Vote): number
	return math.floor(vote.Left / (vote.Left + vote.Right) * 100 + 0.5)
end

-- A draw goes left: whose channel it is.
function ChatVote.winner(vote: Vote): "Left" | "Right"
	return if vote.Right > vote.Left then "Right" else "Left"
end

return ChatVote
