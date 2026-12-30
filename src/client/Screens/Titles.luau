--!strict
-- Titles: ranks, deeds and each character's own, what they ask for and how far you are. One is worn over your name.

local Ask = require("./Shared/Ask")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientState = require("../Modes/ClientState")
local Look = require("./Kit/Look")
local Mine = require("./Shared/Mine")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Pages = require("./Kit/Pages")
local Progress = require("./Shared/Progress")
local Row = require("./Kit/Row")
local Scroll = require("./Kit/Scroll")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Titles = require("./Shared/Titles")
local Words = require("./Words")
local Write = require("./Kit/Write")

local HIGH = 56

local function isEarned(title: Titles.Title): boolean
	if title.Rank then
		return Mine.get("Knockouts") >= title.Rank
	end
	return table.find(Mine.get("Titles"), title.Id) ~= nil
end

-- "12/50" for a character's title that counts something.
local function progress(title: Titles.Title): string?
	if not title.Character then
		return nil
	end
	for _, one in Characters.get(title.Character).Titles do
		if one.Id == title.Id and one.Goal > 1 then
			local done = Mine.with(title.Character).Deeds[one.Id]
			return `{if type(done) == "number" then math.min(done, one.Goal) else 0}/{one.Goal}`
		end
	end
	return nil
end

return {
	Title = Words.Pages.Titles,
	Kind = "Side",
	page = function(page: Pages.Page)
		page.Maid:Connect(ClientState.Changed, function(field: string)
			if field == "Profile" then
				page:redraw()
			end
		end)
		local worn = Mine.get("Title")
		local list = Scroll({ Size = UDim2.fromScale(1, 1), Gap = 0, Parent = page.Body }, page.Keep)
		local order = 0
		local function wear(id: string)
			if id ~= worn then
				Ask("TitleSet", id, { "Profile" })
			end
		end
		local function heading(text: string)
			order += 1
			Write.line(list, text, {
				Font = "Display",
				TextSize = Look.Big,
				LayoutOrder = order,
				TextYAlignment = Enum.TextYAlignment.Bottom,
				Size = UDim2.new(1, 0, 0, 38),
			})
		end
		local function line(id: string, name: string, task: string, earned: boolean, count: string?)
			order += 1
			local isWorn = id == worn
			local row = Row({
				Name = `Title{id}`,
				LayoutOrder = order,
				Size = UDim2.new(1, 0, 0, if task == "" then 48 else HIGH),
				Parent = list,
			}, {
				Index = order,
				Mine = isWorn,
				OnPress = if earned
					then function()
						wear(id)
					end
					else nil,
			})
			Sign(Signs.button(if isWorn then "Tick" elseif earned then "Titles" else "Lock"), {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 14, 0.5, 0),
				Size = 24,
				Parent = row,
			}, { Paper = if earned then "Ebony" else "MapleDark", Main = "Flag" })
			Write.line(row, name, {
				Font = "Display",
				TextSize = Look.Body + 1,
				TextColor3 = if earned then "Ebony" else "Quiet",
				Position = UDim2.new(0, 52, 0.5, if task == "" then -12 else -22),
				Size = UDim2.new(1, -170, 0, 24),
			})
			if task ~= "" then
				Write.fit(row, task, 11, {
					TextSize = Look.Small - 1,
					TextColor3 = "Quiet",
					Position = UDim2.new(0, 52, 0.5, 2),
					Size = UDim2.new(1, -140, 0, 18),
				})
			end
			local right = if isWorn then Words.TitleWorn elseif earned then Words.TitleWear else count
			if right then
				Write.fit(row, right, 11, {
					Font = if right == count then "Clock" else nil,
					TextSize = Look.Small,
					TextXAlignment = Enum.TextXAlignment.Right,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(if isWorn then 116 else 74, 22),
				})
			end
		end
		line("", Words.TitleNone, "", true)
		local group: string? = nil
		for _, title in Titles.all() do
			local own = title.Character or (if title.Rank then "Ranks" else "Deeds")
			if own ~= group then
				group = own
				heading(
					if title.Character
						then Names.text(Characters.get(title.Character).Name)
						else (Words.TitleGroups :: any)[own]
				)
			end
			local task = if title.Rank then Words.atKnockouts(Progress.number(title.Rank)) else title.Task
			line(title.Id, title.Name, if title.Rank == 0 then "" else task, isEarned(title), progress(title))
		end
	end,
}
