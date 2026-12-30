--[[
	Where Roblox puts its own buttons on a screen: the menu and chat buttons of the top bar and, on touch screens,
	the jump button and the thumbstick (sizes from its PlayerModule). A game's own interface has to stay clear of them.
	Returns { Name -> { x, y, w, h } } in pixels from the top-left corner.
]]
type Box = { x: number, y: number, w: number, h: number }

local BAR_BUTTON, BAR_STEP = 44, 52
local SMALL_SCREEN = 500 -- PlayerModule uses its phone sizes up to this shorter side

-- The jump button stands in PlayerGui.TouchGui (World.luau), where a game with one of its own can hide it.
local function hidden(client: any): boolean
	local gui = client.player and client.player:FindFirstChildOfClass("PlayerGui")
	local touch = gui and gui:FindFirstChild("TouchGui")
	local jump = touch and touch:FindFirstChild("JumpButton", true)
	return jump ~= nil and not jump.Visible
end

return function(screen: any, client: any): { [string]: Box }
	local controls: { [string]: Box } = {}
	if screen.tv then
		return controls
	end
	local safe = screen.safe or { left = 0, right = 0, top = 0, bottom = 0 }
	for i, name in { "Menu", "Chat" } do
		controls[name] = {
			x = safe.left + 16 + (i - 1) * BAR_STEP,
			y = screen.topInset - 47,
			w = BAR_BUTTON,
			h = BAR_BUTTON,
		}
	end
	if screen.touch and client:service("GuiService").TouchControlsEnabled ~= false then
		local small = math.min(screen.width, screen.height) <= SMALL_SCREEN
		local size = if small then 70 else 120
		controls.Jump = if hidden(client)
			then nil
			else {
				x = screen.width - (size * 1.5 - 10) - safe.right,
				y = if small then screen.height - size - 20 else screen.height - size * 1.75,
				w = size,
				h = size,
			}
		local r = if small then 34 else 50
		controls.Thumbstick = {
			x = safe.left + (if small then 100 else 150) - r,
			y = screen.height - (if small then 80 else 140) - r,
			w = r * 2,
			h = r * 2,
		}
	end
	return controls
end
