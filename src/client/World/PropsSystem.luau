--!strict
--[[
	PropsSystem: small things that move and that only the eye needs. Owner: MAP. Each is a module in Props/ that returns
	function(folder): (now: number, dt: number) -> (); the step runs once a frame while somebody is near enough to see it.
]]

local RunService = game:GetService("RunService")

export type Prop = { At: Vector3, Range: number, Make: (Instance) -> (number, number) -> () }

return {
	start = function()
		local folder = Instance.new("Folder")
		folder.Name = "Props"
		folder.Parent = workspace
		local running: { { At: Vector3, Range: number, Step: (number, number) -> () } } = {}
		for _, module in script.Parent.Props:GetChildren() do
			local prop: Prop = (require :: any)(module)
			table.insert(running, { At = prop.At, Range = prop.Range, Step = prop.Make(folder) })
		end
		RunService.RenderStepped:Connect(function(dt)
			local eye = workspace.CurrentCamera.CFrame.Position
			local now = workspace:GetServerTimeNow()
			for _, one in running do
				if (eye - one.At).Magnitude <= one.Range then
					one.Step(now, dt)
				end
			end
		end)
	end,
}
