-- Scenes: how to bring up each screen, in the order of docs/v3/GAME.md, section 11.

local Fake = require("./Fake")

-- A page of the menus, opened from the menu as a player would: with a way back.
local function page(name: string, args: any?, more: ((any) -> ())?, called: string?)
	return {
		Name = called or name,
		Do = function(visit)
			if more then
				more(visit)
			end
			visit:run(function(game)
				if name ~= "Menu" then
					game.Pages.open("Menu")
				end
				game.Pages.open(name, args)
			end)
		end,
	}
end

return {
	{
		Name = "Hud",
		Do = function(visit)
			visit:vitals()
		end,
	},
	{
		Name = "HudReady",
		Do = function(visit)
			visit:vitals({
				Health = 22,
				Eval = 100,
				EvalText = "M1",
				Awaken = { Ready = true, Awake = false, SecondsLeft = 0, DomainReady = false },
				CanEscape = true,
				Statuses = {
					{ Id = "Zugzwang", SecondsLeft = 2 },
					{ Id = "Tilted", SecondsLeft = 1 },
					{ Id = "Misfire", SecondsLeft = 1 },
					{ Id = "Traded", SecondsLeft = 3 },
				},
			})
			visit:run(function(game)
				game.Events.Refused:Fire("Skill2", "Cooldown")
			end)
		end,
		Wait = 0.3,
	},
	{
		Name = "Fight",
		Do = function(visit)
			visit:vitals({ Combo = { Hits = 9, Damage = 41 } })
			visit:run(function(game)
				local own = game.Bodies.mine()
				for id, body in game.Bodies.all() do
					if body ~= own and id > 0 then
						body.Model:SetAttribute("Title", "PaperCrown")
						body.Model:SetAttribute("Safe", true)
						game.Events.HitSeen:Fire({ Attacker = own.Id, Victim = id, Damage = 41, Outcome = "Hit" })
						game.Events.KnockoutSeen:Fire({
							Victim = id,
							By = own.Id,
							Assists = {},
							MoveId = "TheRook",
							Mine = true,
						})
						game.Events.KnockoutSeen:Fire({
							Victim = own.Id,
							By = id,
							Assists = {},
							MoveId = "M1_3",
							Mine = false,
						})
						break
					end
				end
				game.ClientState.Toast:Fire("Streak", { Name = Fake.LongName, Count = 10 })
				game.ClientState.Toast:Fire("Rewards", { Pawns = 5, Xp = 50, Reason = "Knockout" })
				game.ClientState.Toast:Fire("Error", { Text = "That one is in a duel. Ask again when it is over." })
				game.Events.Said:Fire(own, "THE ROOOOK! No, the other one. The one that was hanging the whole time.", 4)
			end)
		end,
	},
	{
		Name = "Scene",
		Do = function(visit)
			visit:run(function(game)
				game.Events.LetterboxChanged:Fire(true)
				game.Events.Said:Fire(game.Bodies.mine(), "And he sacrifices... THE ROOOOK!", 4)
				game.Events.Titled:Fire("GUESS THE RATING")
			end)
		end,
	},
	{
		Name = "KnockoutCard",
		Do = function(visit)
			visit:set("Knockout", Fake.knockout(visit:now()))
			visit:set("Phase", "KnockedOut")
		end,
		Wait = 1.6,
	},
	page("Menu"),
	page("Players"),
	page("Settings"),
	page("Tasks"),
	page("Titles"),
	page("Boards"),
	page("PrivateServer", nil, function(visit)
		visit:set("PrivateServer", { Mine = true, Options = { CooldownRate = 1.5, Bots = 4 } })
	end),
}
