--!strict
--[[
	Watch: somebody else's back. Their name, health and bar at the bottom, the next one, the one before, and back in.
]]

local Ask = require("./Shared/Ask")
local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Emblem = require("./Shared/Emblem")
local Focus = require("./Kit/Focus")
local HealthBar = require("./Kit/HealthBar")
local Look = require("./Kit/Look")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local People = require("./Shared/People")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Tile = require("./Kit/Tile")
local Titles = require("./Shared/Titles")
local Words = require("./Words")
local Write = require("./Kit/Write")

local WIDTH = 600
local HIGH = 78

local Watch = { Order = Look.Layers.Strips, Holds = true }

function Watch.Shows(now: Now.Now): boolean
	return now.Phase == "Watching" and not now.InScene and now.Page == nil
end

function Watch.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local width = math.min(WIDTH, shape.Width - 24)
	local tall = width < 560 -- names above, tiles below
	local face, whole = Sheet({
		Name = "Strip",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if shape.Compact then -10 else -Look.Margin),
		Size = UDim2.fromOffset(width, if tall then HIGH + Look.MainHeight + 14 else HIGH),
		Parent = root,
	})
	local side = Look.TileHeight
	local rowTop = if tall then HIGH + 2 else (HIGH - 6 - side) / 2
	local function step(sign: string, name: string, by: number, x: UDim)
		Tile.new({
			Parent = face,
			Name = name,
			Sign = sign,
			Position = UDim2.new(x.Scale, x.Offset, 0, rowTop),
			Size = UDim2.fromOffset(side, side),
			OnPress = function()
				Ask("WatchNext", by, { "Watching", "Phase" })
			end,
		})
	end
	step("Left", Words.Previous, -1, UDim.new(0, 12))
	step(
		"Right",
		Words.Next,
		1,
		if tall then UDim.new(0, 12 + side + Look.Gap) else UDim.new(1, -190 - side - Look.Gap)
	)
	Tile.new({
		Parent = face,
		Text = Words.BackIn,
		Main = true,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, rowTop - 4),
		Size = UDim2.fromOffset(164, Look.MainHeight),
		OnPress = function()
			Ask("Watch", 0, { "Watching", "Phase" })
		end,
	})
	local from = if tall then 12 else 12 + side + 14
	local to = if tall then 14 else 190 + side + Look.Gap + 14
	local name = Write.fit(face, "", 13, {
		Name = "Who",
		Font = "Display",
		TextSize = Look.Big,
		Position = UDim2.fromOffset(from + 58, 5),
		Size = UDim2.new(1, -from - 58 - to, 0, 26),
	})
	local title = Write.line(face, "", {
		TextSize = Look.Tiny,
		TextColor3 = "Quiet",
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.fromOffset(from + 58, 8),
		Size = UDim2.new(1, -from - 58 - to, 0, 20),
		Visible = tall,
	})
	local bar = HealthBar.new({
		Position = UDim2.fromOffset(from + 58, 38),
		Size = UDim2.new(1, -from - 58 - to, 0, 24),
		Parent = face,
	}, { Number = Look.Small, Shadow = 0 })
	local emblem: Frame? = nil
	local known: ClientTypes.Body? = nil
	Motion.enter(whole, 0, Look.SlideFrom)
	Focus.claim(root, Words.BackIn)
	maid:Add(function()
		Focus.release(root)
	end)
	return function(dt)
		local id = ClientState.State.Watching
		local body = if id then Bodies.get(id) else nil
		if body ~= known then
			known = body
			if emblem then
				emblem:Destroy()
				emblem = nil
			end
			if body then
				emblem = Emblem(body.Character.Id, 48, { Position = UDim2.fromOffset(from, 12), Parent = face })
				title.Text = Titles.name((body.Model:GetAttribute("Title") :: string?) or "") or ""
			end
			name.Text = if body then People.body(body) else Words.Somebody
		end
		if body then
			bar:show(
				(body.Model:GetAttribute("Health") :: number?) or 0,
				(body.Model:GetAttribute("MaxHealth") :: number?) or 100,
				dt
			)
		end
	end
end

return Watch
