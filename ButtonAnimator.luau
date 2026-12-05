--!strict
-- ButtonAnimator.luau
-- Tactile Hover, Press & Sound Feedback Binder for Roblox GuiButtons
-- Automatically injects UIScale if missing and cleans up connections on destroy.

local TweenHelper = require(script.Parent.TweenHelper)

export type ButtonConfig = {
	HoverScale: number?,
	PressScale: number?,
	HoverSound: Sound?,
	ClickSound: Sound?,
	OnClick: (() -> ())?,
}

local ButtonAnimator = {}
ButtonAnimator.__index = ButtonAnimator

function ButtonAnimator.Bind(button: GuiButton, config: ButtonConfig?)
	local cfg: ButtonConfig = config or {}
	local hoverScale = cfg.HoverScale or 1.05
	local pressScale = cfg.PressScale or 0.94

	local uiScale = button:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Name = "AutoUIScale"
		uiScale.Parent = button
	end

	local isHovered = false
	local connections: { RBXScriptConnection } = {}

	table.insert(connections, button.MouseEnter:Connect(function()
		isHovered = true
		TweenHelper.PopScale(uiScale :: UIScale, hoverScale, 0.16)
		if cfg.HoverSound then
			cfg.HoverSound:Play()
		end
	end))

	table.insert(connections, button.MouseLeave:Connect(function()
		isHovered = false
		TweenHelper.PopScale(uiScale :: UIScale, 1.0, 0.18)
	end))

	table.insert(connections, button.MouseButton1Down:Connect(function()
		TweenHelper.PopScale(uiScale :: UIScale, pressScale, 0.10)
	end))

	table.insert(connections, button.MouseButton1Up:Connect(function()
		local target = if isHovered then hoverScale else 1.0
		TweenHelper.PopScale(uiScale :: UIScale, target, 0.16)
	end))

	table.insert(connections, button.Activated:Connect(function()
		if cfg.ClickSound then
			cfg.ClickSound:Play()
		end
		if cfg.OnClick then
			cfg.OnClick()
		end
	end))

	button.Destroying:Connect(function()
		for _, conn in ipairs(connections) do
			conn:Disconnect()
		end
		table.clear(connections)
	end)

	return {
		Unbind = function()
			for _, conn in ipairs(connections) do
				conn:Disconnect()
			end
			table.clear(connections)
			TweenHelper.PopScale(uiScale :: UIScale, 1.0, 0.12)
		end,
	}
end

function ButtonAnimator.BindAllInContainer(container: Instance, config: ButtonConfig?)
	local handles = {}
	for _, descendant in ipairs(container:GetDescendants()) do
		if descendant:IsA("GuiButton") then
			table.insert(handles, ButtonAnimator.Bind(descendant, config))
		end
	end
	return handles
end

return ButtonAnimator
