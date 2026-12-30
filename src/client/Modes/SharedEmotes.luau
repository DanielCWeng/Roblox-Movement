--!strict
--[[
	SharedEmotes: the emotes of Config.Goods that every character can do, by id. Owner: MODES. What changes when somebody
	joins one: SharedEmotesJoined. Poses: Anim/Shared/Emoting. Props: Emotes/Props.
]]

local ClientTypes = require("../ClientTypes")
local Props = require("./Emotes/Props")

return {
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
} :: ClientTypes.Emotes
