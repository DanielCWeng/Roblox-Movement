--!strict
--[[
	Turner: the one AlignOrientation that points a body. Owner: CORE_FEEL. Humanoid.AutoRotate is always off, so nothing
	fights with it. Used by Control/Facing for the player's own body and by Body/Puppets for dummies.
]]

export type Turner = {
	point: (Turner, yaw: number) -> (),
	rest: (Turner, resting: boolean) -> (), -- while somebody else turns the body
	destroy: (Turner) -> (),
}

local Turner = {}
Turner.__index = Turner

function Turner.new(root: BasePart, humanoid: Humanoid): Turner
	humanoid.AutoRotate = false
	local attachment = Instance.new("Attachment")
	attachment.Name = "TurnerAttachment"
	attachment.Parent = root
	local align = Instance.new("AlignOrientation")
	align.Name = "Turner"
	align.Mode = Enum.OrientationAlignmentMode.OneAttachment
	align.Attachment0 = attachment
	align.MaxTorque = math.huge
	align.MaxAngularVelocity = math.huge
	align.Responsiveness = 200
	align.CFrame = root.CFrame.Rotation
	align.Parent = root
	return (setmetatable({ attachment = attachment, align = align }, Turner) :: any) :: Turner
end

function Turner.point(self: any, yaw: number)
	self.align.CFrame = CFrame.Angles(0, yaw, 0)
end

function Turner.rest(self: any, resting: boolean)
	self.align.Enabled = not resting
end

function Turner.destroy(self: any)
	self.align:Destroy()
	self.attachment:Destroy()
end

return Turner
