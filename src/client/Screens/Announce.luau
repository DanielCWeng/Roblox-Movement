--!strict
--[[
	Announce: the big words at the top in the middle: streaks, the crown, the name of a district when you enter it for the
	first time. One at a time, 1.6 seconds, and never while you are being hit: they wait.
]]

local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local KnockoutStamp = require("./KnockoutStamp")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local People = require("./Shared/People")
local Players = game:GetService("Players")
local Shape = require("./Kit/Shape")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Theme = require("./Kit/Theme")
local Words = require("./Words")
local Write = require("./Kit/Write")

type News = { Big: string, Small: string?, Sign: string?, Color: string?, District: string? }

local SECONDS, FADE = 1.6, 0.18
local HIT_SECONDS = 0.8 -- after a blow against you nothing big appears for so long
local MOST_WAITING = 4

local Announce = { Order = Look.Layers.Strips }

local waiting: { News } = {}
local showing: { News: News, At: number }? = nil
local lastHit = -math.huge
local visited: { [string]: boolean } = {}

function Announce.Shows(now: Now.Now): boolean
	return (now.Phase == "Playing" or now.Phase == "Watching") and not now.Card and not now.InScene and now.Page == nil
end

local function say(news: News)
	if #waiting < MOST_WAITING then
		table.insert(waiting, news)
	end
end

-- The next of those who wait. A district heard of behind the first choice is no news on a lesson's board: it is told when
-- somebody really comes there.
local function nextNews(): News?
	local news = table.remove(waiting, 1)
	while news and news.District and (ClientState.State.Tutorial or visited[news.District]) do
		news = table.remove(waiting, 1)
	end
	if news and news.District then
		visited[news.District] = true
	end
	return news
end

function Announce.start()
	local own = Players.LocalPlayer
	local function isMe(name: string): boolean
		return name == own.Name or name == own.DisplayName
	end
	local function called(data: any): string
		return People.called(data.UserId or data.Name, data.Name)
	end
	ClientState.Toast:Connect(function(kind, data)
		if kind == "Streak" then
			say({
				Big = Words.streak(data.Count),
				Small = if isMe(data.Name) then Words.StreakMine else Words.streakOf(called(data)),
				Color = if isMe(data.Name) then "Brass" else nil,
			})
		elseif kind == "Crown" then
			local mine = isMe(data.Name)
			if data.On then
				say({
					Big = if mine then Words.CrownMine else Words.crownOn(called(data)),
					Small = if mine then nil else Words.CrownHint,
					Sign = "Crown",
					Color = "Brass",
				})
			else
				say({ Big = Words.CrownFalls, Sign = "Crown" })
			end
		end
	end)
	Events.RegionEntered:Connect(function(region)
		local district = if region == "Subway" then Config.Place.Subway else Config.Place.Districts[region]
		if district and not visited[region] then
			say({ Big = district.Name, District = region })
		end
	end)
	Events.HitSeen:Connect(function(hit)
		local body = Bodies.mine()
		if body and hit.Victim == body.Id then
			lastHit = os.clock()
		end
	end)
end

function Announce.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local size = if shape.Compact then 32 else 46
	local frame = Make("CanvasGroup", {
		Name = "News",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, if shape.Portrait then 196 elseif shape.Compact then 44 else 96),
		Size = UDim2.new(if shape.Portrait then 1 else 0.6, 0, 0, size + 84),
		GroupTransparency = 1,
		Parent = root,
	})
	local scale = Make("UIScale", { Parent = frame })
	local big = Write.over(frame, "", {
		Name = "Big",
		Font = "Display",
		TextSize = size,
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, size + 10),
	})
	local small = Write.over(frame, "", {
		Name = "Small",
		TextSize = Look.Body,
		Position = UDim2.fromOffset(0, 40 + size + 10),
	})
	local crown = Sign(Signs.button("Crown"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = 36,
		Visible = false,
		Parent = frame,
	}, { Paper = "Brass" })
	local drawn: any = nil
	return function()
		local now = os.clock()
		if showing and now - showing.At > SECONDS + FADE then
			showing = nil
		end
		if not showing and waiting[1] and now - lastHit > HIT_SECONDS and now > KnockoutStamp.Until then
			local news = nextNews()
			showing = if news then { News = news, At = now } else nil
		end
		local current = showing
		if not current then
			frame.GroupTransparency = 1
			return
		end
		if drawn ~= current then
			drawn = current
			local news = current.News
			big.Text = news.Big
			big.TextColor3 = Theme.color(news.Color or "Ivory")
			small.Text = news.Small or ""
			crown.Visible = news.Sign ~= nil
			Motion.pop(scale, 1.2)
		end
		local age = now - current.At
		frame.GroupTransparency = math.max(1 - age / 0.08, (age - SECONDS) / FADE, 0)
	end
end

return Announce
