--!strict
--[[
	DuelResult: the result as one writes it down, what it did to the rating, and whether you two go again.
]]

local Ask = require("./Shared/Ask")
local Box = require("./Kit/Box")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Emblem = require("./Shared/Emblem")
local Focus = require("./Kit/Focus")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Rival = require("./Shared/Rival")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local DuelResult = { Order = Look.Layers.Cards, Holds = true }

local STAMP: { [string]: string } = { Won = "Brass", Lost = "Flag", Drawn = "Sky" }

function DuelResult.Shows(now: Now.Now): boolean
	local duel = ClientState.State.Duel
	return duel ~= nil and duel.Stage == "Result" and not now.InScene and now.Page == nil
end

local function change(number: number): string
	return if number > 0 then `+{number}` elseif number < 0 then `−{-number}` else "±0"
end

function DuelResult.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local whole: Frame? = nil
	local clock: Frame? = nil
	local known: any = nil
	local seen: number? = nil -- the duel whose card has already slid in

	local function clear()
		if whole then
			Focus.release(root)
			whole:Destroy()
			whole = nil
		end
	end
	maid:Add(clear)

	local function draw(duel: any)
		clear()
		local narrow = shape.Compact and not shape.Portrait
		local width = if narrow then 440 else math.min(460, shape.Width - 24)
		local height = if narrow then 268 else 316
		local face, made = Sheet({
			Name = "Card",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, if narrow then 0.52 else 0.54),
			Size = UDim2.fromOffset(width, height),
			Parent = root,
		}, { Rules = 3, RulesFrom = if narrow then 96 else 130 })
		whole = made
		local result = duel.Result or "Drawn"
		local stamp = Box({
			Name = "Stamp",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 16),
			Size = UDim2.fromOffset(if narrow then 104 else 132, if narrow then 54 else 70),
			Rotation = 4,
			Parent = face,
		}, { Face = STAMP[result], Shadow = 0 })
		Write.line(stamp, Words.Scores[result], {
			Font = "Display",
			TextSize = if narrow then 36 else 48,
			TextColor3 = if result == "Lost" then "Ivory" else "Ebony",
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
		})
		Write.fit(face, Words.Results[result], 18, {
			Font = "Display",
			TextSize = if narrow then Look.Title else 40,
			Position = UDim2.fromOffset(18, 12),
			Size = UDim2.new(1, -(if narrow then 148 else 180), 0, 44),
		})
		local emblem = Emblem(Rival.character(), 30, { Position = UDim2.fromOffset(18, 58), Parent = face })
		local left = if emblem then 56 else 18
		Write.fit(face, Rival.name(), 12, {
			TextSize = Look.Body,
			Position = UDim2.fromOffset(left, 61),
			Size = UDim2.new(1, -left - (if narrow then 134 else 164), 0, 24),
		})

		local top = if narrow then 96 else 130
		local rated = duel.RatingChange ~= nil and duel.Rated ~= false
		Write.line(face, if rated then Words.DuelRating else Words.NotRated, {
			TextColor3 = "Quiet",
			Position = UDim2.fromOffset(18, top + 3),
			Size = UDim2.new(0.6, 0, 0, 24),
		})
		if rated then
			Write.line(face, `{Mine.get("Duels").Rating}  {change(duel.RatingChange)}`, {
				Font = "Clock",
				TextSize = Look.Big,
				TextXAlignment = Enum.TextXAlignment.Right,
				Position = UDim2.fromOffset(18, top + 2),
				Size = UDim2.new(1, -36, 0, 26),
			})
		end
		Write.line(face, Words.RoundsScore, {
			TextColor3 = "Quiet",
			Position = UDim2.fromOffset(18, top + 33),
			Size = UDim2.new(0.6, 0, 0, 24),
		})
		Write.line(face, `{duel.Score[1]} : {duel.Score[2]}`, {
			Font = "Clock",
			TextSize = Look.Big,
			TextXAlignment = Enum.TextXAlignment.Right,
			Position = UDim2.fromOffset(18, top + 32),
			Size = UDim2.new(1, -36, 0, 26),
		})
		local asked: { boolean } = duel.RematchAsked or { false, false }
		local note = if asked[1] then Words.RematchWaiting elseif asked[2] then Words.RematchAsked else ""
		Write.line(face, note, {
			Name = "Note",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 18, 1, -Look.MainHeight - 20),
			Size = UDim2.new(1, -36, 0, 24),
		})
		local wide = (width - 6 - 32 - Look.Gap) / 2
		Tile.new({
			Parent = face,
			Text = Words.BackToTown,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 16, 1, -14),
			Size = UDim2.fromOffset(wide, Look.MainHeight),
			OnPress = function()
				Ask("DuelRematch", false, { "Duel", "Phase" })
			end,
		})
		Tile.new({
			Parent = face,
			Text = Words.Rematch,
			Main = true,
			Reason = if asked[1] then "" else nil,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -16, 1, -14),
			Size = UDim2.fromOffset(wide, Look.MainHeight),
			OnPress = function()
				Ask("DuelRematch", true, { "Duel" })
			end,
		})
		clock = Make("Frame", {
			Name = "Clock",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 5),
			BackgroundColor3 = "Brass",
			Parent = face,
		})
		if seen ~= duel.Id then
			seen = duel.Id
			Motion.enter(made, 0, Look.SlideFrom)
		end
		Focus.claim(root, Words.Rematch)
	end

	return function()
		local duel: any = ClientState.State.Duel
		if duel ~= known then
			known = duel
			if duel and duel.Stage == "Result" then
				draw(duel)
			else
				clear()
			end
		end
		if clock and duel then
			local left = (duel.EndsAt - workspace:GetServerTimeNow()) / Config.Game.Duel.ResultSeconds
			clock.Size = UDim2.new(math.clamp(left, 0, 1), 0, 0, 5)
		end
	end
end

return DuelResult
