--[[
	One evening of a new player through the real interface, answered by the real server (Crowd.luau): title, lesson, menu,
	characters, shop, emotes, players, training bay, a duel with a rematch, a K.O. Nothing here is made up as in tests/screens.
	VISIT_PICTURES=folder draws what the player sees at each step.
]]

local process = require("@lune/process")

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")
local Gui = require("../../tools/viewer/lib/Gui")
local Instances = require("../../tools/viewer/lib/Instances")

local PICTURES = process.env.VISIT_PICTURES
local DEVICES = string.split(process.env.VISIT_DEVICES or "1280x720,phone", ",")
local deviceNamed = require("../../tools/viewer/lib/Devices")

return function(T)
	for _, device in DEVICES do
		T.describe(`An evening on {device}`, function()
			local crowd = Crowd.new({
				set = { "Place.Empty=true" }, -- the town is somebody else's test, and slow
				guests = { { name = "Ann", scripts = true, screen = deviceNamed(device) }, "Bea" },
			})
			local me, other = crowd.guests[1], crowd.guests[2]
			local seat = me.seat
			local client = seat.client
			local touch = client.screen.touch
			local state = crowd.stage:module(seat, "Modes.ClientState").State
			local pages = crowd.stage:module(seat, "Kit.Pages")

			local function picture(name: string)
				if PICTURES then
					crowd.stage:still(
						`{PICTURES}/{device}-{name}.png`,
						seat:shot({ core = true, samples = 1, quick = true })
					)
				end
			end
			local function find(holds: (any) -> boolean): any
				local found
				Instances.eachDescendant(client.player.PlayerGui, function(d)
					if not found and d:IsA("GuiButton") and d.AbsoluteSize.X > 0 and holds(d) then
						local center = Gui.centerOf(d)
						if Gui.buttonAt(client, center) == d then
							found = d
						end
					end
				end)
				return found
			end
			local function says(button: any, text: string): boolean
				local found = false
				Instances.eachDescendant(button, function(d)
					found = found or (d:IsA("TextLabel") and d.Text == text)
				end)
				return found
			end
			local function texts(): string
				local list = {}
				Instances.eachDescendant(client.player.PlayerGui, function(d)
					if d:IsA("TextLabel") and d.AbsoluteSize.X > 0 and d.Text ~= "" then
						table.insert(list, d.Text)
					end
				end)
				return table.concat(list, " | ")
			end
			-- what: the name of a button, or what is written on it
			local function press(what: string, wait: number?)
				local button = find(function(d)
					return d.Name == what
				end) or find(function(d)
					return says(d, what)
				end)
				if not button then
					error(`no button "{what}" to press; on the screen: {string.sub(texts(), 1, 600)}`, 0)
				end
				local center = Gui.centerOf(button)
				local pointer = if touch then "Touch" else "MouseButton1"
				client:input(pointer, true, center)
				crowd:wait(0.1)
				client:input(pointer, false, center)
				crowd:wait(wait or 0.6)
			end
			local function open(id: string)
				press("OpenMenu")
				press(`Menu{id}`, 1)
				T.eq(pages.top(), id)
			end
			-- Whatever goes wrong in one of them, the next one starts without a menu.
			local function visit(name: string, fn: () -> ())
				T.it(name, function()
					local ok, err = pcall(fn)
					if not ok then
						picture(`failed-{string.sub(name, 1, 12)}`)
						pages.close()
						crowd:wait(1)
						error(err, 0)
					end
				end)
			end
			local function quiet()
				T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
			end

			visit("the title, and anything at all begins", function()
				crowd:wait(3)
				T.eq(state.Phase, "Title")
				picture("01-title")
				client:input(
					if touch then "Touch" else "Space",
					true,
					Gui.centerOf(client.player.PlayerGui:FindFirstChildWhichIsA("ScreenGui"))
				)
				crowd:wait(0.1)
				client:input(if touch then "Touch" else "Space", false)
				crowd:wait(1.2)
				T.eq(state.Phase, "Introduction")
				other:enter()
				crowd:wait(0.6)
				picture("02-introduction")
				quiet()
			end)
			visit("the first choice and the lesson, ended, begun again, skipped", function()
				press("PickMagnus")
				T.eq(state.Phase, "Introduction", "the first press chooses")
				press("PickMagnus", 1.5)
				T.truthy(state.Tutorial, "the second one begins")
				T.eq(state.Character, "Magnus")
				picture("03-lesson")
				open("Characters")
				picture("03c-characters")
				pages.close()
				crowd:wait(0.8)
				press("OpenMenu")
				press("MenuLesson", 1)
				T.falsy(state.Tutorial, "ended from the menu")
				press("OpenMenu")
				press("MenuLesson", 1.5)
				T.truthy(state.Tutorial, "and begun there again")
				press("SkipStep", 0.5)
				T.eq(state.Tutorial.Index, 2, "one step further")
				press("SkipAll", 0.8)
				T.falsy(state.Tutorial, "one press ends it")
				crowd:wait(2)
				quiet()
			end)
			visit("another character", function()
				open("Characters")
				picture("04-characters")
				press("PickWitty")
				press("Fight", 2.5)
				T.eq(state.Phase, "Playing")
				T.eq(state.Character, "Witty")
				T.eq(me:fighter().Character.Id, "Witty")
				T.eq(pages.top(), nil)
				picture("05-witty")
				quiet()
			end)
			visit("every page of the menu opens on what the server sent", function()
				for _, id in { "Moves", "Tasks", "Titles", "Boards", "Settings", "Players", "Shop", "Emotes" } do
					open(id)
					picture(`06-{id}`)
					pages.close()
					crowd:wait(0.8)
				end
				quiet()
			end)
			visit("something is bought, worn and shown", function()
				crowd:run(function()
					crowd.profiles.change(me.player, function(data)
						data.Pawns = 5000
						data.Knockouts = 1 -- the wheel has its button from then on: Screens/Shared/Newcomer
					end)
				end)
				crowd:wait(0.3)
				open("Shop")
				press("GoodDrawOffer", 0.8)
				picture("07-emote")
				press("Main", 1)
				T.truthy(state.Profile.Owned.DrawOffer or table.find(state.Profile.Owned, "DrawOffer"), "it is ours")
				press("Trails")
				press("GoodTrailHoofs", 1.6)
				picture("08-trail")
				press("K.O.s")
				press("GoodKoBox", 1.2)
				picture("09-ko")
				pages.close()
				crowd:wait(0.8)
				quiet()
			end)
			visit("an emote from the wheel", function()
				press("OpenEmoteWheel")
				picture("10-wheel")
				press("Wave", 0.5)
				T.truthy(me:fighter().Model:GetAttribute("Emote"), "it is on the body")
				picture("11-emote")
				crowd:wait(2)
				quiet()
			end)
			visit("a duel: asked for in the list, fought, won, once more, and home", function()
				open("Players")
				press(`Player{other.id}`)
				picture("12-ask")
				press("Duel", 0.8)
				pages.close()
				crowd:wait(0.5)
				T.eq(state.Duel and state.Duel.Stage, "Asked")
				picture("13-waiting")
				other:ask("DuelAnswer", true)
				crowd:wait(2)
				picture("14-countdown")
				for round = 1, 2 do
					T.truthy(
						crowd:waitFor(14, function()
							return state.Duel and state.Duel.Stage == "Fighting"
						end),
						"the round begins"
					)
					crowd:wait(0.3)
					picture(`15-round{round}`)
					me:knockOut(other)
					crowd:wait(1.6)
					picture(`16-after{round}`)
				end
				T.truthy(
					crowd:waitFor(6, function() -- the winner's own cut comes first
						return state.Duel.Stage == "Result"
					end),
					"the card with the result"
				)
				T.eq(state.Duel.Result, "Won")
				crowd:wait(1) -- the card slides in; nobody hits a button that is still moving
				press("Back to town", 2)
				T.eq(state.Duel, nil)
				T.eq(state.Phase, "Playing")
				quiet()
			end)
			visit("asked by somebody else, and turned down", function()
				crowd:wait(Config.Game.Duel.RequestCooldownSeconds + 1)
				other:ask("Duel", me.id)
				crowd:wait(1)
				picture("17-asked")
				press("Not now", 1)
				T.eq(#state.Requests, 0)
				quiet()
			end)
			visit("knocked out, and back", function()
				other:knockOut(me)
				crowd:wait(1.8)
				T.eq(state.Phase, "KnockedOut")
				picture("18-out")
				press("Get revenge", 1.5)
				T.eq(state.Phase, "Playing")
				picture("19-back")
				quiet()
			end)
			if PICTURES then
				crowd.stage:draw()
			end
		end)
	end
end
