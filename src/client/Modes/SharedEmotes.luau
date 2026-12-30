--!strict
--[[
	SharedEmotes: the emotes of Config.Goods that every character can do, by id, and what whoever joins an emote does.
	Owner: MODES. Poses: Anim/Shared/Emoting and EmotingTogether. Props: Emotes/Props.
]]

local ClientTypes = require("../ClientTypes")
local Props = require("./Emotes/Props")

return {
	Alone = {
		Wave = { Pose = "EmoteWave" },
		Bow = { Pose = "EmoteBow" },
		Clap = { Pose = "EmoteClap", Effect = Props.clap },
		Handshake = { Pose = "EmoteOffer", Loop = true },
		Resign = { Pose = "EmoteResign", Effect = Props.resign },
		Think = { Pose = "EmoteThink", Loop = true, Effect = Props.think },
		DrawOffer = { Pose = "EmoteDrawOffer", Loop = true, Effect = Props.drawOffer },
		Spectator = { Pose = "EmoteSpectator", Loop = true, Effect = Props.spectator },
		Statue = { Pose = "EmoteStatue", Loop = true, Effect = Props.statue },
		CanCan = { Pose = "EmoteCanCan", Loop = true, Effect = Props.canCan },
		TrioBow = { Pose = "EmoteTrioBow", Effect = Props.curtainCall },
	} :: ClientTypes.Emotes,

	-- Somebody has taken the hand: both of them change to this.
	Met = { Handshake = { Pose = "EmoteShake" } } :: ClientTypes.Emotes,

	-- The second one, where it isn't the same as the first.
	Joined = {
		Handshake = { Pose = "EmoteShake" },
		KingShuffle = { Pose = "EmoteShuffle", Loop = true },
		GiftBox = { Pose = "EmoteReceive" },
		SignAutograph = { Pose = "EmoteTake" },
	} :: ClientTypes.Emotes,
}
