--!strict
--[[
	M1Variant: which version of an M1 a press becomes.
	Hit 4 is a ground knockdown (Launcher) on the ground, an Uppercut while going up or holding jump, and a Downslam
	while falling. Hits 1-3 are the same everywhere.
	Pure module.
]]

local M1Variant = {}

export type AirState = "Ground" | "Rising" | "Falling"

export type AirConfig = {
	RisingMinSpeed: number,
	GroundProbeStuds: number,
}

-- `floorDistance`: distance from the feet to the floor below (math.huge if none found).
-- `verticalSpeed`: studs per second, positive = up.
function M1Variant.airState(floorDistance: number, verticalSpeed: number, cfg: AirConfig): AirState
	if floorDistance <= cfg.GroundProbeStuds then
		return "Ground"
	end
	if verticalSpeed > cfg.RisingMinSpeed then
		return "Rising"
	end
	return "Falling"
end

-- The same for a body that is known to be off the ground or not. On the ground, holding jump means the uppercut.
function M1Variant.now(airborne: boolean, verticalSpeed: number, jumpHeld: boolean, cfg: AirConfig): AirState
	if airborne then
		return if verticalSpeed > cfg.RisingMinSpeed then "Rising" else "Falling" :: AirState
	end
	return if jumpHeld then "Rising" else "Ground" :: AirState
end

-- The move id for combo hit `index` of `count`, given the air state.
function M1Variant.moveId(index: number, count: number, air: AirState): string
	if index == count then
		if air == "Rising" then
			return "M1_Uppercut"
		elseif air == "Falling" then
			return "M1_Downslam"
		end
	end
	return "M1_" .. index
end

return M1Variant
