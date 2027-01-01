-- Scenes: how to bring up each screen, in the order of docs/v3/GAME.md, section 11.

local Fake = require("./Fake")

-- A page of the menus, opened from the menu as a player would: with a way back.
local function page(name: string, args: any?, more: ((any) -> ())?, called: string?, wait: number?)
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
		Wait = wait,
	}
end

-- The prompt of a lesson. index: which step of Core/LessonPlan. In a real lesson: tests/live/lesson.live.luau.
local function lesson(name: string, index: number, more: { [string]: any }?)
	return {
		Name = name,
		Do = function(visit)
			visit:run(function(game)
				local told = {
					Character = "Gotham",
					Index = index,
					Of = 11,
					Progress = 0,
					Goal = 1,
					King = 0,
					Watch = false,
					Done = false,
					GaveUp = false,
				} :: any
				for field, value in more or {} do
					told[field] = value
				end
				local step = game.LessonPlan.of(game.Characters.get(told.Character))[index]
				told.Step = told.Step or step.Id
				game.ClientState.State.Tutorial = told
				game.ClientState.Changed:Fire("Tutorial")
			end)
		end,
		Wait = 1.2, -- until the curtain is open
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
				EvalText = "MAX",
				Awaken = { Ready = true, Awake = false, SecondsLeft = 0, DomainReady = false },
				CanEscape = true,
				Statuses = {
					{ Id = "Zugzwang", SecondsLeft = 2 },
					{ Id = "Slowed", SecondsLeft = 1 },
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
	-- The first minute of somebody new, with three punches landed.
	{
		Name = "FirstFight",
		Do = function(visit)
			visit:set("Profile", Fake.newcomer())
			visit:run(function(game)
				local own = game.Bodies.mine()
				for _, move in { "M1_1", "M1_2", "M1_3" } do
					game.Events.HitSeen:Fire({
						Attacker = own.Id,
						Victim = 0,
						Damage = 3,
						Move = move,
						Outcome = "Hit",
						At = own.Root.Position,
						Stun = 60,
					})
				end
			end)
		end,
	},
	-- The same combo help for somebody who knows the game, with a character they have never played.
	{
		Name = "SecondCharacter",
		Do = function(visit)
			local profile = Fake.profile()
			profile.Combos = {}
			profile.Characters = {}
			visit:set("Profile", profile)
			visit:vitals()
			visit:run(function(game)
				game.Events.Said:Fire(game.Bodies.mine(), "THE ROOOOK!", 4)
			end)
			visit.Stage:advance(0.2)
			visit:run(function(game)
				game.Events.Refused:Fire("M1", "Stunned")
			end)
		end,
	},
	{
		Name = "Fight",
		Noisy = true,
		Do = function(visit)
			visit:vitals({ Combo = { Hits = 9, Damage = 41 } })
			visit:run(function(game)
				local own = game.Bodies.mine()
				for id, body in game.Bodies.all() do
					if body ~= own and id > 0 then
						body.Model:SetAttribute("Title", "PaperCrown")
						body.Model:SetAttribute("Safe", true)
						game.Events.HitSeen:Fire({
							Attacker = own.Id,
							Victim = id,
							Damage = 41,
							Outcome = "Hit",
							At = body.Root.Position,
						})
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
		Noisy = true,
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
	{
		-- Taken by one of the partners, who have no player's id.
		Name = "KnockoutByPartner",
		Do = function(visit)
			local knockout = Fake.knockout(visit:now()) :: any
			knockout.By, knockout.ByName, knockout.Left, knockout.Tip = nil, "Clockwork Bishop", 61, nil
			visit:set("Knockout", knockout)
			visit:set("Phase", "KnockedOut")
		end,
		Wait = 1.6,
	},
	{
		Name = "KnockoutStamp",
		Noisy = true,
		Do = function(visit)
			visit:vitals()
			visit:run(function(game)
				local own = game.Bodies.mine()
				for id, body in game.Bodies.all() do
					if body ~= own and id > 0 then
						-- The blow first: whoever hits somebody has answered the offer of the lesson.
						game.Events.HitSeen:Fire({
							Attacker = own.Id,
							Victim = id,
							Damage = 14,
							Outcome = "Hit",
							At = body.Root.Position,
						})
						game.Events.KnockoutSeen:Fire({
							Victim = id,
							By = own.Id,
							Assists = {},
							MoveId = "TheRook",
							Mine = true,
						})
						break
					end
				end
			end)
		end,
		Wait = 0.5,
	},
	{
		-- Back in town after a partner has won: their name at the top, and where they are.
		Name = "GetEven",
		Noisy = true,
		Do = function(visit)
			visit:vitals()
			visit:run(function(game)
				local own = game.Bodies.mine()
				for id, body in game.Bodies.all() do
					if body ~= own and body.Model:GetAttribute("Roams") then
						game.Events.KnockoutSeen:Fire({
							Victim = own.Id,
							By = id,
							Assists = {},
							MoveId = "M1_4",
							Mine = false,
						})
						break
					end
				end
			end)
		end,
	},
	{
		Name = "NextStep",
		Do = function(visit)
			visit:vitals()
			local profile = Fake.profile() :: any
			profile.FirstSteps = {}
			visit:set("Profile", profile)
		end,
	},
	{
		Name = "NextStepAwaken",
		Do = function(visit)
			visit:vitals({
				Eval = 100,
				EvalText = "MAX",
				Awaken = { Ready = true, Awake = false, SecondsLeft = 0, DomainReady = false },
			})
			local profile = Fake.profile() :: any
			profile.FirstSteps = { "Knockout" }
			visit:set("Profile", profile)
		end,
	},
	{
		Name = "HudFinish",
		Do = function(visit)
			visit:vitals({
				Character = "Fischer",
				Meter = "Score",
				Awaken = { Ready = false, Awake = true, SecondsLeft = 12, DomainReady = true },
			})
		end,
	},
	{
		Name = "NextStepDone",
		Do = function(visit)
			visit:vitals()
			local profile = Fake.profile() :: any
			profile.FirstSteps = {}
			visit:set("Profile", profile)
			visit.Stage:advance(0.2)
			profile = table.clone(profile)
			profile.FirstSteps = { "Knockout" }
			visit:set("Profile", profile)
		end,
	},
	{
		Name = "Loading",
		Do = function(visit)
			visit:run(function(game)
				game.Now.phase = function()
					return "Loading"
				end
			end)
		end,
		Undo = function(visit)
			visit:run(function(game)
				game.Now.phase = game.RealPhase
			end)
		end,
		Wait = 1.2,
	},
	{
		Name = "Title",
		Do = function(visit)
			visit:set("Phase", "Title")
		end,
		Wait = 2.8,
	},
	{
		Name = "Introduction",
		Do = function(visit)
			visit:set("Phase", "Introduction")
		end,
		Wait = 2,
	},
	{
		Name = "IntroductionChosen",
		Do = function(visit)
			visit:set("Phase", "Introduction")
			visit.Stage:advance(1.5)
			visit:click("PickMagnus")
		end,
		Wait = 0.8,
	},
	{
		Name = "DuelCard",
		Do = function(visit)
			visit:set("Requests", {
				{ From = 101, Name = Fake.LongName, Rating = 1914, EndsAt = visit:now() + 11 },
			})
		end,
	},
	{
		Name = "DuelAsked",
		Do = function(visit)
			visit:set("Duel", Fake.duel("Asked", visit:now(), { EndsAt = visit:now() + 9 }))
		end,
	},
	{
		Name = "DuelCountdown",
		Do = function(visit)
			visit:set("Duel", Fake.duel("Countdown", visit:now(), { EndsAt = visit:now() + 3.6 }))
		end,
		Wait = 1.5,
	},
	{
		Name = "DuelFight",
		Do = function(visit)
			visit:vitals()
			visit:set("Duel", Fake.duel("Fighting", visit:now()))
		end,
		Wait = 1.6,
	},
	{
		Name = "DuelSudden",
		Do = function(visit)
			visit:vitals()
			visit:set("Duel", Fake.duel("Fighting", visit:now(), { EndsAt = visit:now() - 2 }))
		end,
		Wait = 1.6,
	},
	{
		Name = "DuelBetween",
		Do = function(visit)
			visit:set("Duel", Fake.duel("Countdown", visit:now(), { EndsAt = visit:now() + 3, Score = { 0, 0 } }))
			visit.Stage:advance(1.3)
			visit:set("Duel", Fake.duel("BetweenRounds", visit:now(), { EndsAt = visit:now() + 3 }))
		end,
	},
	{
		Name = "DuelResult",
		Do = function(visit)
			visit:set(
				"Duel",
				Fake.duel("Result", visit:now(), {
					EndsAt = visit:now() + 9,
					Score = { 2, 1 },
					Result = "Won",
					RatingChange = 16,
					RematchAsked = { false, true },
				})
			)
		end,
		Wait = 1.4, -- until the curtain is open
	},
	{
		Name = "Watch",
		Do = function(visit)
			visit:run(function(game)
				for id, body in game.Bodies.all() do
					if id > 0 and body ~= game.Bodies.mine() then
						game.ClientState.State.Watching = id
						break
					end
				end
			end)
			visit:set("Phase", "Watching")
		end,
	},
	{
		Name = "FrameBar",
		Do = function(visit)
			visit:set("Training", Fake.training())
		end,
	},
	{
		Name = "LessonOffer",
		Do = function(visit)
			visit:run(function(game)
				game.ClientState.Toast:Fire("Offer", { Character = "Tal" })
			end)
		end,
	},
	lesson("LessonWalk", 1),
	lesson("LessonPunch", 2, { Progress = 1, Goal = 3 }),
	lesson("LessonSkill", 4, { Character = "Tal" }),
	lesson("LessonFirst", 7, { Character = "Tal" }),
	lesson("LessonMissed", 3, { Why = "Far" }),
	lesson("LessonHold", 7, { Character = "Magnus" }),
	lesson("LessonCombo", 8),
	lesson("LessonGuard", 9),
	lesson("LessonWatch", 5, { Watch = true }),
	lesson("LessonDone", 3, { Progress = 1, Done = true }),
	lesson("LessonOver", 12, { Step = "Over", Character = "Tal" }),
	{
		Name = "ProblemProfile",
		Do = function(visit)
			visit:set("ProfileSafe", false)
		end,
	},
	{
		Name = "ProblemClosing",
		Do = function(visit)
			visit:set("Closing", visit:now() + 8)
		end,
	},
	page("Menu"),
	page("Characters", nil, nil, nil, 2),
	{
		Name = "Sisters", -- the one character who is two
		Do = function(visit)
			visit:run(function(game)
				game.Pages.open("Characters", "Botez")
			end)
		end,
		Wait = 2.5,
	},
	{
		Name = "CharacterSpeaks",
		Do = function(visit)
			visit:run(function(game)
				game.Pages.open("Characters", "Gotham")
			end)
			visit.Stage:advance(1)
			visit:click("PickFischer")
		end,
		Wait = 1.2,
	},
	{
		-- The portrait with things around it, that comes only now and then.
		Name = "CharacterOtherPortrait",
		Do = function(visit)
			visit:run(function(game)
				visit.Share = game.Look.Booth.OtherPortraitShare
				game.Look.Booth.OtherPortraitShare = 1
				game.Pages.open("Characters", "Fischer")
			end)
		end,
		Undo = function(visit)
			visit:run(function(game)
				game.Look.Booth.OtherPortraitShare = visit.Share
			end)
		end,
		Wait = 2.5,
	},
	{
		Name = "CharacterMoves",
		Do = function(visit)
			visit:run(function(game)
				game.Pages.open("Characters", "Gotham")
			end)
			visit.Stage:advance(1)
			visit:click("MoveEnPassant")
		end,
		Wait = 0.6,
	},
	page("Moves"),
	{
		Name = "MovesCombos",
		Do = function(visit)
			visit:set("Training", Fake.training())
			visit:run(function(game)
				game.Pages.open("Moves", "Combos")
			end)
		end,
	},
	page("Moves", "Words", nil, "MovesWords"),
	page("Moves", "Effects", nil, "MovesEffects"),
	page("Shop", nil, nil, nil, 2),
	page("Shop", "TitleColor", nil, "ShopTitles", 2),
	{
		Name = "ShopCostume",
		Do = function(visit)
			visit:run(function(game)
				game.Pages.open("Shop", "CostumeColors")
			end)
			visit.Stage:advance(1)
			visit:click("GoodColorsGotham")
		end,
		Wait = 1,
	},
	{
		Name = "EmoteWheel",
		Do = function(visit)
			visit:vitals()
			visit:run(function(game)
				game.Pages.open("EmoteWheel")
			end)
		end,
	},
	page("Emotes"),
	page("Training", nil, function(visit)
		visit:set("Training", Fake.training())
	end),
	{
		Name = "ComboTry",
		Do = function(visit)
			visit:set("Training", Fake.training())
			visit:run(function(game)
				local own = game.Bodies.mine()
				game.Practice.try(own.Character, game.Routes.of(own.Character)[1])
				for _, move in { "M1_1", "M1_2", "M1_3" } do
					game.Events.HitSeen:Fire({
						Attacker = own.Id,
						Victim = 0,
						Damage = 3,
						Move = move,
						Outcome = "Hit",
						At = own.Root.Position,
					})
				end
			end)
		end,
		Undo = function(visit)
			visit:run(function(game)
				game.Practice.stop()
			end)
		end,
	},
	{
		Name = "Nearby",
		Do = function(visit)
			visit:vitals()
			visit:run(function(game)
				for id, body in game.Bodies.all() do
					if id > 0 and body ~= game.Bodies.mine() then
						game.ClientState.State.Nearby = { Duel = 101, Join = id }
					end
				end
			end)
		end,
	},
	{
		Name = "MoveButtons",
		Skip = function(visit)
			return not visit.Player.client.screen.touch
		end,
		Do = function(visit)
			visit:run(function(game)
				game.Pages.open("MoveButtons")
			end)
		end,
	},
	page("Players"),
	page("Settings"),
	{
		Name = "SettingsPicture",
		Do = function(visit)
			visit:run(function(game)
				game.Pages.open("Settings")
			end)
			visit.Stage:advance(0.3)
			visit:click("TabPicture")
		end,
		Wait = 0.4,
	},
	page("Tasks"),
	page("Titles"),
	page("Boards"),
	page("PrivateServer", nil, function(visit)
		visit:set("PrivateServer", { Mine = true, Options = { CooldownRate = 1.5, Bots = 4 } })
	end),
}
