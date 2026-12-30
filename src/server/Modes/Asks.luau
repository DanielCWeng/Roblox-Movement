--!strict
--[[
	Asks: what clients may ask for, by name. Owner: MODES. Net has already looked at shape and rate; here a request gets to
	whoever answers it, if it brings the right kind of value. Unknown names are ignored: that is the rule for all wishes that
	make no sense. The list: docs/v3/GAME.md, section 13.
		Asks.on("Duel", "Number", function(session, userId) ... end)
]]

local Net = require("@game/ReplicatedStorage/Shared/Net")
local Sessions = require("./Sessions")

type Handler = (session: Sessions.Session, value: any) -> ()

local Asks = {}

local handlers: { [string]: { Kind: string, Handle: Handler } } = {}

-- kind: "None", "Text", "Number" or "Flag"
function Asks.on(name: string, kind: string, handle: Handler)
	assert(not handlers[name], `{name} is answered twice`)
	handlers[name] = { Kind = kind, Handle = handle }
end

function Asks.take(player: Player, message: any)
	local handler = handlers[message.Name]
	local session = Sessions.of(player)
	if not handler or not session then
		return
	end
	local value = if handler.Kind == "None" then nil else message[handler.Kind]
	if handler.Kind == "None" or value ~= nil then
		handler.Handle(session, value)
	end
end

-- For the tests: every name there is.
function Asks.names(): { [string]: any }
	return handlers
end

function Asks.listen()
	Net.listen("Ask", Asks.take)
end

return Asks
