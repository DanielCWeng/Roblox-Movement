--!nonstrict
-- Turns a finished clip round, all of it or key by key. Hands and feet of a pose are written for a body that looks
-- ahead; when he rides backwards or spins, the whole figure goes with the hips.
return function(anim: any, turns: number | { number }): any
	for i, key in anim.Keyframes do
		key.Pose.Root[2] += if type(turns) == "table" then turns[i] else turns
	end
	return anim
end
