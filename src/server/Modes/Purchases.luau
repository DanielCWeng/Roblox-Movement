--!strict
--[[
	Purchases: what is bought with Robux. Owner: MODES. Nothing here has an id until the owner makes the products, and what
	has no id is never offered. A purchase is paid out once: its receipt is saved in the same profile as the Pawns, and Roblox is
	only told "done" when that profile has really been saved.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Profiles = require("./Profiles")
local Publish = require("./Publish")

local Game = Config.Game

type Product = { Id: number?, Pawns: number }

local LATER = Enum.ProductPurchaseDecision.NotProcessedYet
local DONE = Enum.ProductPurchaseDecision.PurchaseGranted

local Purchases = {}

local function productOf(id: number): Product?
	for _, product in Game.Products :: { [string]: Product } do
		if product.Id == id then
			return product
		end
	end
	return nil
end

-- Roblox asks again and again, also in the next visit, until it hears "done".
function Purchases.process(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local product = productOf(receipt.ProductId)
	if not player or not product then
		return LATER
	end
	while player.Parent and not Profiles.of(player) do
		task.wait(0.2)
	end
	local data = Profiles.of(player)
	if not data or not Profiles.isSafe(player) then
		return LATER -- a profile that isn't saved would forget it
	end
	local id = tostring(receipt.PurchaseId)
	if not table.find(data.Receipts, id) then
		table.insert(data.Receipts, id)
		while #data.Receipts > Game.Data.KeepReceipts do
			table.remove(data.Receipts, 1)
		end
		Profiles.give(player, { Pawns = product.Pawns, Reason = "Bought" })
	end
	return if Profiles.saveNow(player, function(saved)
			return table.find(saved.Receipts, id) ~= nil
		end)
		then DONE
		else LATER
end

-- Passes: owned for good, asked for at every visit.
local function checkPasses(player: Player)
	local passes: { [string]: boolean } = {}
	for key, pass in Game.Passes :: { [string]: { Id: number? } } do
		if pass.Id then
			local ok, owned = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id :: number)
			end)
			passes[key] = ok and owned
		end
	end
	if next(passes) then
		Publish.set(player, "Passes", passes)
	end
end

function Purchases.open()
	MarketplaceService.ProcessReceipt = Purchases.process :: any
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: any, _, bought: boolean)
		if bought then
			checkPasses(player)
		end
	end)
	Profiles.Loaded:Connect(function(player)
		task.spawn(checkPasses, player)
	end)
end

return Purchases
