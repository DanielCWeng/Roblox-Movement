--[[
	Models that only exist while a move is running, for `viewer model <name>`: which function builds them.
	call = "<ModuleScript>.<function>", args = Luau code for its arguments. Anything already in Workspace needs no entry.
]]
return {
	Rook = { call = "Pieces.rook", args = "1, Color3.fromRGB(240, 190, 70), Enum.Material.Foil" },
	RookIvory = { call = "Pieces.rook", args = "1, Color3.fromRGB(232, 228, 218), Enum.Material.SmoothPlastic" },
	Pawn = { call = "Pieces.pawn", args = "1, Color3.fromRGB(232, 228, 218), Enum.Material.SmoothPlastic" },
	Knight = { call = "Pieces.knight", args = "1, Color3.fromRGB(232, 228, 218), Enum.Material.SmoothPlastic" },
	King = { call = "Pieces.king", args = "1, Color3.fromRGB(240, 190, 70), Enum.Material.SmoothPlastic" },
}
