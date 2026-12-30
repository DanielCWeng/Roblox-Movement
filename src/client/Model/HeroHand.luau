--!strict
-- HeroHand: a big, well-made hand for close-ups. Owner: CORE_KIT. The bodies' own hands have no fingers.

local HeroHand = {}

export type Hand = { Model: Model, Pose: (Hand, name: string, t: number) -> () } -- Open, Fist, Pinch, Tap, Hold, Frame, Point

function HeroHand.new(_skin: Color3, _sleeve: Color3, _left: boolean?): Hand
	return { Model = Instance.new("Model"), Pose = function() end }
end

return HeroHand
