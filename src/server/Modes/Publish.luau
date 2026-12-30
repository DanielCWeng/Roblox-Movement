--!strict
--[[
	Publish: what a player's ClientState shows. Owner: MODES. Fields are remembered and sent as a whole; until the client
	says that it is ready everything waits here, so nothing gets lost while it is still loading.
	docs/v3/GAME.md, section 13.
]]

local Players = game:GetService("Players")

local Net = require("@game/ReplicatedStorage/Shared/Net")

type Toast = { Toast: string, Data: { [string]: any } }
type Page = { Fields: { [string]: any }, Toasts: { Toast }, Open: boolean }

local MOST_WAITING = 20

local Publish = {}

local pages: { [Player]: Page } = {}

local function pageOf(player: Player): Page?
	local page = pages[player]
	if not page and player.Parent then
		page = { Fields = {}, Toasts = {}, Open = false }
		pages[player] = page
	end
	return page
end

-- value nil: the field is gone.
function Publish.set(player: Player, field: string, value: any)
	local page = pageOf(player)
	if page then
		page.Fields[field] = value
		if page.Open then
			Net.tell("Mode", { player }, { Field = field, Value = value })
		end
	end
end

function Publish.toast(player: Player, kind: string, data: { [string]: any })
	local page = pageOf(player)
	if not page then
		return
	elseif page.Open then
		Net.tell("Mode", { player }, { Toast = kind, Data = data })
	elseif #page.Toasts < MOST_WAITING then
		table.insert(page.Toasts, { Toast = kind, Data = data })
	end
end

function Publish.toastAll(kind: string, data: { [string]: any })
	for player, page in pages do
		if page.Open then
			Publish.toast(player, kind, data)
		end
	end
end

-- "That didn't work", in words that say what to do instead.
function Publish.refuse(player: Player, text: string)
	Publish.toast(player, "Error", { Text = text })
end

-- The client listens now: here is everything so far. Asked again (a client that starts anew), it is sent again.
function Publish.open(player: Player)
	local page = pageOf(player)
	if not page then
		return
	end
	page.Open = true
	for field, value in page.Fields do
		Net.tell("Mode", { player }, { Field = field, Value = value })
	end
	for _, toast in page.Toasts do
		Net.tell("Mode", { player }, toast)
	end
	table.clear(page.Toasts)
end

Players.PlayerRemoving:Connect(function(player)
	task.defer(function() -- others may still write something in their own handlers
		pages[player] = nil
	end)
end)

return Publish
