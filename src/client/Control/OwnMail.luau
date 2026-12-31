--!strict
--[[
	OwnMail: what the server says to this player about their own body: the channels "Vitals" and "Body", and whatever else
	names a fighter. Roblox streams bodies, and messages don't wait for them: what is said about a new one is often here
	first. It is kept until that body is ours, and what comes late about an old one is dropped.
]]

local Net = require("@game/ReplicatedStorage/Shared/Net")

local OwnMail = {}

local current: number? = nil -- the fighter this client is
local newest = 0 -- ids only grow, so whoever has a higher one than any body we had may be our next
local kept: { { Fighter: number, Open: () -> () } } = {}

-- Now if this fighter is ours, later if they turn out to be, or never.
function OwnMail.hold(fighter: number, open: () -> ())
	if fighter == current then
		open()
	elseif fighter > newest then
		table.insert(kept, { Fighter = fighter, Open = open })
	end
end

function OwnMail.listen(channel: string, handler: (any) -> ())
	Net.listen(channel, function(message: any)
		if message.Fighter then
			OwnMail.hold(message.Fighter, function()
				handler(message)
			end)
		else
			handler(message)
		end
	end)
end

-- By Bodies, once everybody else has got used to the new body; nil: we have none.
function OwnMail.become(fighter: number?)
	current = fighter
	if not fighter then
		return
	end
	newest = math.max(newest, fighter)
	local waiting = kept
	kept = {}
	for _, letter in waiting do
		OwnMail.hold(letter.Fighter, letter.Open)
	end
end

return OwnMail
