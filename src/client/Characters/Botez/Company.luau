--!strict
--[[
	Company: the other sister in the fight, on every screen. The server moves her about as a minion; here she gets a body, and
	what she is told becomes a pose. She is always the one who the fighter isn't: after a clap the two bodies only swap clothes,
	so nobody ever sees a third one. Also the home of whatever is there as long as they are: the beat, and the two bars.
]]

local Animator = require("../../Anim/Animator")
local BeatRing = require("./BeatRing")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")
local Doubles = require("../../Scenes/Doubles")
local Fx = require("../../Fx/Fx")
local Look = require("./Look")
local Plates = require("./Plates")
local Sister = require("./Sister")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue

local RULES: any = Characters.get("Botez").Awakening.Params
local WINDS_UP = { Punch = "SisterPunch", Kick = "SisterKick", Card = "SisterCard" }

local Company = {}

local figures: { [Body]: Body } = {}
local lent: { [Body]: { Where: (t: number) -> CFrame, From: number, Until: number } } = {}
local busy: { [Body]: number } = {} -- emotes that have put a sister up themselves

-- Her figure in the fight, if this screen has one.
function Company.of(body: Body): Body?
	return figures[body]
end

-- An emote brings its own sister: this one steps out for so long.
function Company.away(body: Body): () -> ()
	busy[body] = (busy[body] or 0) + 1
	return function()
		busy[body] = math.max(0, (busy[body] or 1) - 1)
	end
end

local function plates(cue: Cue, sister: Body): (on: boolean) -> ()
	local own = cue.Body
	local model = own.Model
	local made: { [string]: Plates.Plate } = {}
	for _, one in { own, sister } do
		local style = Sister.styleOf(one.Model)
		local plate = Plates.over(one.Model:FindFirstChild("Head") :: BasePart, style)
		cue.Maid:Add(plate.Gui)
		made[style] = plate
	end
	local ownHead, herHead =
		own.Model:FindFirstChild("Head") :: BasePart, sister.Model:FindFirstChild("Head") :: BasePart
	return function(on)
		local now = workspace:GetServerTimeNow()
		for style, plate in made do
			local isOwn = Sister.styleOf(model) == style
			local head = if isOwn then ownHead else herHead
			if plate.Gui.Adornee ~= head then
				plate.Gui.Adornee = head
			end
			local life = model:GetAttribute("Life" .. style) :: number?
			local up = model:GetAttribute("Up" .. style) :: number?
			local left = if up then math.max(0, up - now) else nil
			plate.Show(on and life ~= nil)
			plate.Set(
				if left then 1 - left / RULES.UpAgainSeconds else life or 0,
				left,
				if isOwn then (model:GetAttribute("TurnsLit") :: number?) or 0 else nil
			)
		end
	end
end

local function put(cue: Cue, fights: boolean)
	local body = cue.Body
	local sister = Sister.new(body.Model, workspace:FindFirstChild("Effects") :: Instance, cue.Maid)
	figures[body] = sister
	local ring = BeatRing.new(body)
	local showPlates = if fights then plates(cue, sister) else nil
	cue.Maid:Add(ring.Give)
	cue.Maid:Add(body.Model:GetAttributeChangedSignal("Style"):Connect(function()
		sister.Model:SetAttribute("Style", Sister.other(body.Model))
	end))
	cue.Maid:Add(function()
		if figures[body] == sister then
			figures[body] = nil
		end
	end)
	if fights then
		sister.Model:SetAttribute("Awake", true)
	end

	local isDown, flying = false, false
	cue.Data.Said(function(name: string, data: any)
		if name == "SisterWindsUp" then
			local pose = (WINDS_UP :: any)[data.Move]
			local anim = Animator.find("Botez", pose)
			local frames = data.Frames
			Animator.play(sister, pose, "Action", {
				Startup = frames / 60,
				Seconds = (frames + 16) / 60,
				FadeSeconds = 0.1,
			})
			if anim then
				-- The tell: a ring at her feet that shuts as the blow comes.
				Look.ring(Sister.beside(sister, CFrame.new(0, 0.1, 0)).Position, 3.4, 1.2, frames / 60, {
					High = 0.4,
					Count = 14,
					Color = Look.Of[Sister.styleOf(sister.Model)],
					Fades = false,
				}, function(t)
					return t
				end)
			end
		elseif name == "SisterRuns" then
			Animator.play(sister, "DashFront", "Action", { Seconds = data.Frames / 60, FadeSeconds = 0.08 })
		elseif name == "SisterStrikes" then
			Animator.play(
				sister,
				if Sister.styleOf(sister.Model) == "Elder" then "M1_2:Elder" else "M1_2:Younger",
				"Action",
				{
					From = 8 / 60,
					FadeSeconds = 0.03,
				}
			)
		elseif name == "SisterHurt" then
			Animator.flinch(sister, -sister.Root.CFrame.LookVector, 1)
		elseif name == "SisterDown" then
			isDown = true
			Animator.play(sister, "SisterDown", "Reaction", { Hold = true })
			Look.sound("SisterFalls", sister.Root)
		elseif name == "SisterUp" then
			isDown = false
			Animator.play(sister, "SisterGetsUp", "Reaction", {})
			Look.column(sister.Root.Position - Vector3.new(0, 3, 0), Look.Of[Sister.styleOf(sister.Model)], 0.4)
			Look.sound("SisterUp", sister.Root)
		elseif name == "SisterClimbs" then
			Animator.play(sister, "SisterClimbs", "Action", { Seconds = data.Frames / 60 })
		elseif name == "SisterFlies" then
			flying = true
			Animator.play(sister, "SisterFlies", "Action", { Hold = true, FadeSeconds = 0.03 })
		elseif name == "SisterLands" then
			flying = false
			Animator.play(sister, "SisterLands", "Action", { FadeSeconds = 0.04 })
			Fx.dust(sister.Root.Position - Vector3.new(0, 2.8, 0), 4)
		end
	end)
	-- Whoever is down when this screen first hears of them is down here too.
	if fights and body.Model:GetAttribute("Up" .. Sister.other(body.Model)) then
		isDown = true
		Animator.play(sister, "SisterDown", "Reaction", { Hold = true, From = 1 })
	end

	local hidden = false
	cue.Data.Each(function(at: CFrame, dt: number)
		if flying then
			at = Company.thrown and Company.thrown[body] or at
		end
		local away = lent[body]
		if away and os.clock() < away.Until then
			at = away.Where(os.clock() - away.From)
		end
		Sister.place(sister, at, if flying or isDown or away then nil else dt)
		local off = Doubles.isCovered(body) or (busy[body] or 0) > 0 or body.Model:GetAttribute("Hidden") == true
		if off ~= hidden then
			hidden = off
			if off then
				Doubles.hide(sister, "Company")
			else
				Doubles.unhide(sister, "Company")
			end
		end
		ring.Step()
		if showPlates then
			showPlates(not off)
		end
	end)
end

--[[
	She is needed somewhere for a moment, whatever the fight says: where(seconds) until then. The returned function sends her back.
]]
function Company.lend(body: Body, pose: string, seconds: number, where: (t: number) -> CFrame): () -> ()
	local sister = figures[body]
	if not sister then
		return function() end
	end
	local mine = { Where = where, From = os.clock(), Until = os.clock() + seconds }
	lent[body] = mine
	Animator.play(sister, pose, "Reaction", { FadeSeconds = 0 })
	return function()
		if lent[body] == mine then
			lent[body] = nil
			Animator.stop(sister, "Reaction", 0)
		end
	end
end

-- Where the thrown one is, while she is a shot: faster than the server's word about minions.
Company.thrown = {} :: { [Body]: CFrame }

function Company.rests(cue: Cue)
	put(cue, false)
end

function Company.fights(cue: Cue)
	put(cue, true)
end

return Company
