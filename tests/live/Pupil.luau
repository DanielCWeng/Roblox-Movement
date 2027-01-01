--[[
	Pupil: somebody in a lesson who knows nothing and does what the screen says. Reads the strip (Screens/Lesson) as it is
	drawn: the sentence at the speed of a reader, the key in the picture once it lights up, the small line that says hold, let
	go or press again. Aims at the king and walks to him when told to punch or to stay close, or when a try came to nothing. What the server or
	the scripts know is never asked. With a finger the pupil presses the button that lights up instead of a key.
]]

local Gui = require("../../tools/viewer/lib/Gui")

local FRAME = 1 / 30
local REACTION = 0.25 -- seconds from the light to the finger
local EXPECTED = 0.2 -- and to what one has been told of before: "First 3, then R", "Press again"
local WORDS_PER_SECOND = 4
local ARM = 4.5 -- studs: near enough to punch
local CLOSE = 3 -- "Stay close": as near as two bodies get
local BETWEEN = 0.2 -- seconds between two presses
local FAR = 200
local LOST = 3.5 -- seconds without anything new: then one goes nearer

local PRINTED: { [string]: string } = { Click = "M1" } -- what stands on the picture, where it isn't the key itself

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
		readAt = 0,
		changedAt = 0,
		nextPress = 0,
	}, Pupil)
end

local function strip(self: any): any
	local gui = self.seat.client.player.PlayerGui:FindFirstChild("Lesson")
	return gui and gui.Enabled and gui:FindFirstChild("Lesson", true)
end

local function textOf(parent: any, name: string): string
	local label = parent:FindFirstChild(name, true)
	return if label then label.Text else ""
end

-- What the strip says now; nil when it isn't there.
function Pupil:read(): any
	local sheet = strip(self)
	if not sheet then
		return nil
	end
	local squares = 0
	local row = sheet:FindFirstChild("Progress", true)
	if row then
		for _, square in row:GetChildren() do
			squares += if square.Name == "Square"
					and square.BackgroundColor3.G > 0.7
					and square.BackgroundColor3.R < 0.5
				then 1
				else 0
		end
	end
	local picture = sheet:FindFirstChild("KeyPicture", true)
	local face = picture and picture:FindFirstChild("Face", true)
	local color = face and face.BackgroundColor3
	local key = if face then textOf(face, "Line") else ""
	return {
		Sentence = textOf(sheet, "StepLine"),
		How = textOf(sheet, "How"),
		Key = PRINTED[key] or key,
		IsLit = color ~= nil and color.B < 0.4, -- brass, not paper
		Squares = squares,
		Offer = textOf(sheet, "OfferLine"),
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
		if self.touch and key ~= "W" then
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
		if self.touch and key ~= "W" then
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
	local isNew = told.Sentence ~= self.sentence
	if isNew then
		self.sentence = told.Sentence
		local _, words = string.gsub(told.Sentence, "%S+", "")
		self.readAt = now + words / WORDS_PER_SECOND
		self.squares = 0
		self:letGo()
	end
	if isNew or told.Squares ~= self.squares then
		self.squares, self.changedAt = told.Squares, now
	end
	local body = self.seat:character()
	local root = body and body:FindFirstChild("HumanoidRootPart")
	local foe = root and king(self, root)
	if foe then
		self.seat:aim(foe.Position)
		local isClose = string.find(told.Sentence, "Stay close") ~= nil
		local punches = isClose or string.find(told.Sentence, "[Pp]unch")
		local far = (foe.Position - root.Position).Magnitude > (if isClose then CLOSE else ARM)
		if far and told.Key ~= "" and (punches or now - math.max(self.changedAt, self.readAt) > LOST) then
			self:down("W")
		else
			self:up("W")
		end
	end
	local key = if self.touch then litButton(self) else told.Key
	if not key or key == "" or not told.IsLit then
		for held in table.clone(self.holds) do
			if held ~= "W" then
				self:up(held)
			end
		end
	elseif self.litKey ~= key or not self.litSince then
		self.litKey, self.litSince = key, now
	elseif now >= math.max(self.readAt, self.nextPress) then
		local isExpected = string.find(told.How, "again")
			or string.find(told.How, "then")
			or string.find(told.How, "after")
		if now - self.litSince >= (if isExpected then EXPECTED else REACTION) then
			if string.find(told.How, "Hold") or string.find(told.Sentence, "Hold block") then
				self:down(key)
			else
				tap(self, key)
				self.nextPress, self.litSince = now + BETWEEN, nil
			end
		end
	end
	if not told.IsLit then
		self.litSince = nil
	end
	crowd:wait(FRAME)
end

return Pupil
