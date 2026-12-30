--!strict
-- Movement: the only owner of WalkSpeed, sprint, jump and vault for the local body. Owner: CORE_FEEL.

local Movement = {}

-- Several reasons can slow you at once; the product counts. 1 or nil takes the reason away. Eased by Config.Feel.Walk.
function Movement.slow(_reason: string, _share: number?) end

function Movement.isSprinting(): boolean
	return false
end

-- Stick or keys, in the world, length 0 to 1.
function Movement.wish(): Vector3
	return Vector3.zero
end

return Movement
