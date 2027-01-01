--[[
	Pupil: somebody in a lesson who knows nothing and does what the prompt says (Screens/Lesson), as it is drawn: reads the
	sentence at the speed of a reader, presses the key that is red, walks when it says walk or that they are too far away. What
	the server or the scripts know is never asked. With a finger the pupil presses the button that has turned red.
	It proves that following the prompt gets one through the lesson. Whether somebody sees and understands it, pictures tell.
]]

local Gui = require("../../tools/viewer/lib/Gui")
local roblox = require("@lune/roblox")

local Vector3 = roblox.Vector3

local FRAME = 1 / 30
local REACTION = 0.25 -- seconds from the light to the finger
local EXPECTED = 0.2 -- and to what one has been told of before
local WORDS_PER_SECOND = 4
local ARM = 4.5 -- studs: near enough to punch
local CLOSE = 3 -- "close to the king": as near as two bodies get
local BETWEEN = 0.2 -- seconds between two presses
local FAR = 200
local LOST = 3.5 -- seconds without anything new: then one goes nearer

local Pupil = {}
Pupil.__index = Pupil

function Pupil.new(crowd: any, guest: any): any
	return setmetatable({
		crowd = crowd,
		guest = guest,
		seat = guest.seat,
		touch = guest.seat.client.screen.touch == true,
		holds = {} :: { [string]: boolean },
		sentence = "",
		news = "",
		readAt = 0,
		changedAt = 0,
		nextPress = 0,
	}, Pupil)
end

local function prompt(self: any): any
	local gui = self.seat.client.player.PlayerGui:FindFirstChild("Lesson")
	return gui and gui.Enabled and gui:FindFirstChild("Prompt", true)
end

local function textOf(parent: any, name: string): string
	local label = parent:FindFirstChild(name, true)
	return if label then label.Text else ""
end

local function isRed(color: any): boolean
	return color.R > 0.7 and color.G < 0.5
end

-- What the prompt says now; nil when it isn't there.
function Pupil:read(): any
	local sheet = prompt(self)
	if not sheet then
		return nil
	end
	local key, count = "", ""
	for _, big in sheet:GetDescendants() do
		if big.Name ~= "BigKey" then
			continue
		end
		local cap, left = big:FindFirstChild("Cap"), big:FindFirstChild("Left", true)
		local face = if left then left else cap and cap:FindFirstChild("Face")
		if face and isRed(face.BackgroundColor3) then
			key = if left then "M1" else textOf(big, "Letter")
			key = if key == "" then "Sign" else key
			count = textOf(big.Parent, "Count")
		end
	end
	return {
		Sentence = textOf(sheet, "Say"),
		Note = textOf(sheet, "Note"),
		Key = key,
		Count = count,
	}
end

-- The button of the touch controls that has lit up: an ivory face, or the ring of a skill.
local function litButton(self: any): string?
	local coach = self.crowd.stage:module(self.seat, "Shared.ComboCoach")
	return coach.Lit
end

function Pupil:down(key: string)
	if not self.holds[key] then
		self.holds[key] = true
		if self.touch and key == "W" then
			self.seat.client.core.stick = -Vector3.zAxis
		elseif self.touch then
			self.finger = self.seat:button(key)
			self.seat.client:input("Touch", true, Gui.centerOf(self.finger))
		else
			self.seat:hold(key)
		end
	end
end

function Pupil:up(key: string)
	if self.holds[key] then
		self.holds[key] = nil
		if self.touch and key == "W" then
			self.seat.client.core.stick = Vector3.zero
		elseif self.touch then
			self.seat.client:input("Touch", false, Gui.centerOf(self.finger))
		else
			self.seat:release(key)
		end
	end
end

function Pupil:letGo()
	for key in table.clone(self.holds) do
		self:up(key)
	end
end

local function tap(self: any, key: string)
	if self.tell then
		print(`      pupil {self.crowd.stage:now()}: {key}`)
	end
	if self.touch then
		self.seat:tap(key)
	else
		self.seat:press(key)
	end
end

-- The king the arrow stands over. Looked for again only when he is gone: a whole world is a lot to search.
local function king(self: any, root: any): any
	local known = self.king
	if known and known.Parent and known.Parent.Parent and (known.Position - root.Position).Magnitude < FAR then
		return known
	end
	local best, least = nil, FAR
	for _, item in self.seat.client:service("Workspace"):GetDescendants() do
		if item.Name == "HumanoidRootPart" and item.Parent:GetAttribute("Character") == "Dummy" then
			local way = (item.Position - root.Position).Magnitude
			if way < least then
				best, least = item, way
			end
		end
	end
	self.king = best
	return best
end

-- One frame of somebody learning.
function Pupil:step()
	local crowd = self.crowd
	local now = crowd.stage:now()
	local told = self:read()
	if not told then
		self:letGo()
		crowd:wait(FRAME)
		return
	end
	local isUrgent = string.find(told.Sentence, "now!") ~= nil
	if told.Sentence ~= self.sentence then
		self.sentence = told.Sentence
		local _, words = string.gsub(told.Sentence, "%S+", "")
		self.readAt = if isUrgent then now else now + words / WORDS_PER_SECOND
		if not isUrgent then
			self:letGo()
		end
	end
	local news = told.Sentence .. told.Count
	if news ~= self.news then
		self.news, self.changedAt = news, now
	end
	local isWalk = string.find(told.Sentence, "walk to the king") ~= nil
	local isHold = string.find(told.Sentence, "^Hold") ~= nil
	local body = self.seat:character()
	local root = body and body:FindFirstChild("HumanoidRootPart")
	local foe = root and king(self, root)
	if foe then
		self.seat:aim(foe.Position)
		local isClose = string.find(told.Note, "lose to the king") ~= nil
		local goes = isWalk or isClose or string.find(told.Note, "right up to") or string.find(told.Note, "Walk closer")
		local far = (foe.Position - root.Position).Magnitude > (if isClose then CLOSE else ARM)
		local asks = isWalk or told.Key ~= "" -- the stick of a phone is marked on the glass, not in the prompt
		if far and asks and now >= self.readAt and (goes or now - self.changedAt > LOST) then
			self:down("W")
		else
			self:up("W")
		end
	end
	local key = if told.Key == "" or isWalk then nil elseif self.touch then litButton(self) else told.Key
	if not key then
		for held in table.clone(self.holds) do
			if held ~= "W" then
				self:up(held)
			end
		end
		self.litKey = nil
	elseif self.litKey ~= key or self.litFor ~= told.Sentence then
		self.litKey, self.litFor, self.litSince = key, told.Sentence, now
	elseif now >= math.max(self.readAt, self.nextPress) then
		if now - self.litSince >= (if isUrgent then EXPECTED else REACTION) then
			if isHold then
				self:down(key)
			else
				tap(self, key)
				self.nextPress = now + BETWEEN
			end
		end
	end
	crowd:wait(FRAME)
end

return Pupil
