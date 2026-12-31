--!strict
--[[
	Titles: every title there is, in one list: ranks by K.O.s, deeds of the whole game, and each character's own. A title is
	worn by its id, which is unique among all of them.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Theme = require("../Kit/Theme")

export type Title = { Id: string, Name: string, Task: string, Character: string?, Rank: number? }

local Titles = {}

local list: { Title } = {}
local byId: { [string]: Title } = {}

local function add(title: Title)
	table.insert(list, title)
	byId[title.Id] = title
end

for _, rank in Config.Game.Ranks do
	add({ Id = rank.Name, Name = rank.Name, Task = "", Rank = rank.At })
end
for _, title in Config.Game.Titles do
	add({ Id = title.Id, Name = title.Name, Task = title.Task })
end
for _, character in Characters.all() do
	for _, title in character.Titles do
		add({ Id = title.Id, Name = title.Name, Task = title.Task, Character = character.Id })
	end
end

function Titles.all(): { Title }
	return list
end

function Titles.task(id: string): string
	local title = byId[id]
	return if title then title.Task else ""
end

-- What is written under a name. The server may send an id or, for something it knows and we don't, the text itself.
function Titles.name(id: string): string?
	if id == "" then
		return nil
	end
	local title = byId[id]
	return if title then title.Name else id
end

local colors: { [string]: { number } } = {}
for _, good in Config.Goods :: any do
	if good.Kind == "TitleColor" then
		colors[good.Id] = good.Colors[1]
	end
end

function Titles.color(goodId: string?): Color3
	local color = goodId and colors[goodId]
	return if color then Color3.fromRGB(color[1], color[2], color[3]) else Theme.color("Rule")
end

return Titles
