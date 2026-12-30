--!strict
-- SharedEmotesJoined: what changes in an emote when somebody joins it. Owner: MODES. Poses: Anim/Shared/EmotingTogether.

local ClientTypes = require("../ClientTypes")

return {
	-- Whoever began it changes to this: somebody has taken the hand.
	First = { Handshake = { Pose = "EmoteShake" } } :: ClientTypes.Emotes,

	-- Whoever has joined, where that isn't the same as the first.
	Others = {
		Handshake = { Pose = "EmoteShake" },
		KingShuffle = { Pose = "EmoteShuffle", Loop = true },
		GiftBox = { Pose = "EmoteReceive" },
		SignAutograph = { Pose = "EmoteTake" },
	} :: ClientTypes.Emotes,
}
