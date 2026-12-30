--!strict
-- Tasks: today's three, and what they pay.

local ClientState = require("../Modes/ClientState")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Pages = require("./Kit/Pages")
local TaskLine = require("./Shared/TaskLine")
local Words = require("./Words")
local Write = require("./Kit/Write")

return {
	Title = Words.Pages.Tasks,
	Kind = "Side",
	page = function(page: Pages.Page)
		page.Maid:Connect(ClientState.Changed, function(field: string)
			if field == "Tasks" then
				page:redraw()
			end
		end)
		local tasks = ClientState.State.Tasks
		Write.text(page.Body, Words.TasksNote, { TextColor3 = "Quiet", TextSize = Look.Small })
		if #tasks == 0 then
			Write.text(page.Body, Words.None, { Position = UDim2.fromOffset(0, 40) })
		end
		local pays = Words.taskPays(Config.Game.Pawns.Task, Config.Game.Xp.Task)
		local step = math.min(96, (page.Height - 34) / math.max(#tasks, 1))
		for i, task in tasks do
			local card = Make("Frame", {
				Name = `Card{i}`,
				Position = UDim2.fromOffset(0, 34 + (i - 1) * step),
				Size = UDim2.new(1, 0, 0, step - 10),
				BackgroundColor3 = "Paper",
				Parent = page.Body,
			}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.ThinLine }) })
			TaskLine({
				Position = UDim2.fromOffset(12, 8),
				Size = UDim2.new(1, -24, 0, 40),
				Parent = card,
			}, task)
			Write.line(card, if task.Paid then Words.TaskPaid else pays, {
				TextSize = Look.Tiny + 1,
				TextColor3 = "Quiet",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 12, 1, -6),
				Size = UDim2.new(1, -24, 0, 18),
			})
		end
	end,
}
