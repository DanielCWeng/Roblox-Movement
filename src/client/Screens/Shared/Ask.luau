--!strict
--[[
	Ask: a wish to the server, from a button. No button is ever dead: the server answers by changing what we show, or with
	an error in words; if neither comes within a few seconds we say so ourselves.
]]

local ClientState = require("../../Modes/ClientState")
local Line = require("./Line")
local Look = require("../Kit/Look")
local Notice = require("./Notice")
local Words = require("../Words")

-- until: the fields of ClientState one of which has to change. over: called when the answer is there, or never came.
return function(
	name: string,
	value: (string | number | boolean)?,
	untilFields: { string },
	over: ((answered: boolean) -> ())?
)
	local open = true
	local links: { any } = {}
	local function finish(answered: boolean)
		if not open then
			return
		end
		open = false
		Line.answered(answered)
		for _, link in links do
			link:Disconnect()
		end
		if over then
			over(answered)
		end
	end
	table.insert(
		links,
		ClientState.Changed:Connect(function(field)
			if table.find(untilFields, field) then
				finish(true)
			end
		end)
	)
	table.insert(
		links,
		ClientState.Toast:Connect(function(kind)
			if kind == "Error" then
				finish(true)
			end
		end)
	)
	task.delay(Look.AnswerSeconds, function()
		if open then
			Notice.Said:Fire(Words.NoAnswer)
		end
		finish(false)
	end)
	ClientState.ask(name, value)
end
