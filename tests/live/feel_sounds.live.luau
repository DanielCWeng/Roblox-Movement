--[[
	More sounds than there are speakers: what one does oneself, what is done to one, a warning and a K.O. are always heard;
	the noise around makes room for them (client/Sound/Speakers).
]]

local Stage = require("../../tools/viewer/lib/Stage")

local NOISE = 100 -- Roblox ids that don't exist; only told apart here

return function(T: any)
	T.describe("a full house of sounds", function()
		local stage = Stage.new({ ping = 0, set = { "Place.Empty=true" } })
		local player = stage:player()
		stage:advance(1)
		local speakers = stage:module(player, "Sound.Speakers")
		local sounds = stage:module(player, "Sound.Sounds")
		local most = stage:module(player, "Shared.Config").Art.Limits.Sounds
		local client = player.client
		local here = player:root().Position

		local function order(id: number, rank: string?, volume: number?, group: string?)
			client.scheduler:spawn(speakers.play, {
				Id = id,
				Volume = volume or 1,
				Pitch = 1,
				Group = group or "Fight",
				Range = 100,
				At = here,
				Rank = rank,
			})
		end

		local function heard(): { [string]: number }
			local all = {}
			local function look(folder: any)
				for _, item in folder:GetDescendants() do
					if item:IsA("Sound") and item.IsPlaying then
						local id = string.match(item.SoundId, "%d+$")
						all[id] = (all[id] or 0) + 1
					end
				end
			end
			look(client:service("Workspace"):FindFirstChild("Speakers"))
			look(client:service("SoundService"):FindFirstChild("Sounds"))
			return all
		end

		T.it("nothing important is dropped for noise, whichever comes first", function()
			local important = { Own = 1, Warning = 2, Decisive = 3 }
			for rank, id in important do
				order(id, rank, 0.1)
			end
			for i = 1, 3 * most do
				order(NOISE + i, "Around", 3)
			end
			for rank, id in important do
				order(id + 10, rank, 0.1)
			end
			for i = 1, 3 * most do
				order(NOISE + i, nil, 3)
			end
			local now = heard()
			T.truthy(speakers.count() <= most)
			for rank, id in important do
				T.eq(now[tostring(id)], 1, `{rank}, before the noise`)
				T.eq(now[tostring(id + 10)], 1, `{rank}, in the middle of it`)
			end
		end)

		T.it("a K.O. is heard over one's own blows, and those over warnings", function()
			for i = 1, 2 * most do
				order(200 + i, "Warning", 3)
			end
			for i = 1, 2 * most do
				order(300 + i, "Own", 3)
			end
			order(4, "Decisive", 0.1)
			for i = 1, most do
				order(200 + i, "Warning", 3)
			end
			local now = heard()
			T.eq(now["4"], 1)
			local own = 0
			for id in now do
				own += if string.sub(id, 1, 1) == "3" and #id == 3 then 1 else 0
			end
			T.truthy(own > most / 2, `{own} of one's own`)
		end)

		T.it("the own hit is heard when somebody else's made the same noise in the same moment", function()
			stage:advance(13)
			local before = speakers.count()
			client.scheduler:spawn(function()
				sounds.play("HitHeavy", here, { Rank = "Around" })
				sounds.play("HitHeavy", here, { Rank = "Around" })
			end)
			local once = speakers.count() - before
			client.scheduler:spawn(sounds.play, "HitHeavy", here, { Rank = "Own" })
			T.truthy(speakers.count() - before > once, "swallowed")
		end)
	end)
end
