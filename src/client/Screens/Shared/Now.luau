--!strict
--[[
	Now: what is going on, as far as the interface cares. ScreensSystem looks once a frame; everybody else asks here.
	The phase is the server's. Two exceptions keep a player from staring at a wall: whoever has a body has finished loading,
	and nobody waits longer than eight seconds.
]]

local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

export type Now = {
	Phase: string, -- of ClientState, with the exceptions above
	InScene: boolean, -- a cutscene has the picture
	Page: string?, -- the menu on top
	PageKind: string?, -- see Kit/Pages
	HasBody: boolean,
	InDuel: boolean, -- from the countdown to the last blow
	InBay: boolean,
	Card: boolean, -- a card in the middle has the picture and the mouse
}

local LOADING_SECONDS = 8

local Now = {
	Changed = Signal.new() :: Signal.Signal<>,
	TitleSeen = false, -- pressed; the game goes on before the server has heard of it
}

Now.State = {
	Phase = "Loading",
	InScene = false,
	Page = nil,
	PageKind = nil,
	HasBody = false,
	InDuel = false,
	InBay = false,
	Card = false,
} :: Now

-- Apart from TitleSeen pure. age: seconds since this client started.
function Now.phase(told: string, hasBody: boolean, age: number): string
	if told == "Loading" and (hasBody or age > LOADING_SECONDS) then
		return "Playing"
	elseif told == "Title" and Now.TitleSeen then
		return "Introduction"
	end
	return told
end

-- In the world, and not still at the door.
function Now.hasArrived(now: Now): boolean
	return now.Phase ~= "Loading" and now.Phase ~= "Title" and now.Phase ~= "Introduction"
end

function Now.inDuel(duel: any): boolean
	return duel ~= nil and (duel.Stage == "Countdown" or duel.Stage == "Fighting" or duel.Stage == "BetweenRounds")
end

function Now.set(new: Now)
	local changed = false
	for name, value in new :: any do
		changed = changed or (Now.State :: any)[name] ~= value
	end
	for name in Now.State :: any do
		changed = changed or (new :: any)[name] ~= (Now.State :: any)[name]
	end
	if changed then
		Now.State = new
		Now.Changed:Fire()
	end
end

return Now
