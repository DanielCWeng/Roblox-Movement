--[[
	Writing in the world: on the signs of the map, on costumes, in the domains. A label that is to fill its board says TextScaled;
	in Roblox that is off again as soon as somebody turns wrapping off, and what is left are letters of eight pixels on a sign
	as wide as a street.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Roster = require("../Roster")

local CFrame = roblox.CFrame

local SMALLEST = 12 -- pixels of a canvas, for whoever says a size themselves
local WRITES = { TextLabel = true, TextButton = true, TextBox = true }

return function(T: any)
	-- Everything written inside of `root` that nobody could read: its words and where they are.
	local function unreadable(root: any): ({ string }, number)
		local bad, count = {}, 0
		for _, item in root:GetDescendants() do
			local canvas = WRITES[item.ClassName]
				and (item:FindFirstAncestorWhichIsA("SurfaceGui") or item:FindFirstAncestorWhichIsA("BillboardGui"))
			if canvas and item.Text ~= "" then
				count += 1
				if not item.TextScaled and item.TextSize < SMALLEST then
					table.insert(bad, `"{item.Text}" at {item.TextSize} px on {canvas.Parent and canvas.Parent.Name}`)
				end
			end
		end
		return bad, count
	end

	T.describe("writing in the world", function()
		T.it("all signs of the map can be read", function()
			local arena = Arena.new({ map = true, players = { "Ann" }, clientFps = 30, serverFps = 30 })
			arena:frames(120)
			for _, machine in { arena.server, arena.stage:player().client } do
				local bad, count = unreadable(machine:service("Workspace"))
				T.truthy(count > 20, `only {count} labels`)
				T.eq(table.concat(bad, "\n"), "")
			end
		end)

		T.it("so can what stands in the domains and on the costumes", function()
			local arena = Arena.new({ players = { "Ann" }, set = { "Place.Empty=true" } })
			arena:frames(30)
			local player = arena.stage:player()
			local client = player.client
			local plugIns = arena.stage:module(player, "Client.Characters")
			local costumes = arena.stage:module(player, "Model.Costumes")
			local trove = arena.stage:module(player, "Vendor.Trove")
			for _, id in Roster.Ids do
				local folder = client.Instance.new("Folder")
				folder.Parent = client:service("Workspace")
				local maid = trove.new()
				client.scheduler:spawn(function()
					costumes.mannequin(id).Parent = folder
					local world = plugIns.part(id, "World")
					if world and world.Build then -- not everybody has a world of their own
						world.Build(folder, CFrame.new(0, 900, 0), maid)
					end
				end)
				arena:frames(150)
				local bad = unreadable(folder)
				T.eq(table.concat(bad, "\n"), "", id)
				client.scheduler:spawn(function()
					maid:Clean()
					folder:Destroy()
				end)
			end
			T.eq(#arena:errors(), 0, table.concat(arena:errors(), "\n"))
		end)
	end)
end
