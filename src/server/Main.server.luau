--!strict
-- Starts every server system. See shared/Boot; nothing else belongs in this file.
require("@game/ReplicatedStorage/Shared/Net") -- makes the remotes, before any client waits for them
require("@game/ReplicatedStorage/Shared/Boot").run(script.Parent)
