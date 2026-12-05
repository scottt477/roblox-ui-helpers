--!strict
-- TweenHelper.luau
-- Comprehensive UI Animation & Tween Management Module for Roblox Studio
-- Supports automatic tween cancellation, UIPageLayout transitions, spring pops, and sequential chains.

local TweenService = game:GetService("TweenService")

export type TweenPreset = {
	Duration: number,
	Style: Enum.EasingStyle,
	Direction: Enum.EasingDirection,
}

local TweenHelper = {}
TweenHelper.__index = TweenHelper

-- Active tweens tracked per instance to prevent overlapping property conflicts
local ActiveTweens: { [Instance]: { [string]: Tween } } = {}

TweenHelper.Presets = {
	Snappy = { Duration = 0.18, Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.Out },
	Smooth = { Duration = 0.30, Style = Enum.EasingStyle.Sine, Direction = Enum.EasingDirection.InOut },
	Bouncy = { Duration = 0.35, Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.Out },
	Elastic = { Duration = 0.45, Style = Enum.EasingStyle.Elastic, Direction = Enum.EasingDirection.Out },
	FastExit = { Duration = 0.15, Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.In },
}

local function registerAndPlay(instance: Instance, key: string, info: TweenInfo, goal: { [string]: any }): Tween
	if not ActiveTweens[instance] then
		ActiveTweens[instance] = {}
		instance.Destroying:Connect(function()
			ActiveTweens[instance] = nil
		end)
	end

	local existing = ActiveTweens[instance][key]
	if existing then
		existing:Cancel()
	end

	local tween = TweenService:Create(instance, info, goal)
	ActiveTweens[instance][key] = tween

	tween.Completed:Connect(function()
		if ActiveTweens[instance] and ActiveTweens[instance][key] == tween then
			ActiveTweens[instance][key] = nil
		end
	end)

	tween:Play()
	return tween
end

function TweenHelper.PlayPreset(instance: Instance, preset: TweenPreset, goal: { [string]: any }, trackKey: string?): Tween
	local info = TweenInfo.new(preset.Duration, preset.Style, preset.Direction)
	return registerAndPlay(instance, trackKey or "default", info, goal)
end

function TweenHelper.CancelAll(instance: Instance)
	local bucket = ActiveTweens[instance]
	if not bucket then
		return
	end
	for key, tween in pairs(bucket) do
		tween:Cancel()
		bucket[key] = nil
	end
end

function TweenHelper.Fade(guiObject: GuiObject, targetTransparency: number, duration: number?): Tween
	local info = TweenInfo.new(duration or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local goal: { [string]: any } = {}

	if guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") or guiObject:IsA("TextBox") then
		goal.TextTransparency = targetTransparency
		if guiObject.BackgroundTransparency < 1 or targetTransparency < 1 then
			goal.BackgroundTransparency = targetTransparency
		end
	elseif guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton") then
		goal.ImageTransparency = targetTransparency
	elseif guiObject:IsA("CanvasGroup") then
		goal.GroupTransparency = targetTransparency
	else
		goal.BackgroundTransparency = targetTransparency
	end

	return registerAndPlay(guiObject, "fade", info, goal)
end

function TweenHelper.PopScale(uiScale: UIScale, targetScale: number?, duration: number?): Tween
	local info = TweenInfo.new(duration or 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	return registerAndPlay(uiScale, "scale", info, {
		Scale = targetScale or 1.08,
	})
end

function TweenHelper.SlideIn(guiObject: GuiObject, targetPosition: UDim2, offset: UDim2?, duration: number?): Tween
	local startOffset = offset or UDim2.fromOffset(0, 24)
	guiObject.Position = targetPosition + startOffset
	local info = TweenInfo.new(duration or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	return registerAndPlay(guiObject, "position", info, {
		Position = targetPosition,
	})
end

function TweenHelper.Pulse(uiScale: UIScale, peakScale: number?, duration: number?)
	local halfDuration = (duration or 0.24) * 0.5
	local upTween = TweenHelper.PopScale(uiScale, peakScale or 1.12, halfDuration)
	upTween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			TweenHelper.PopScale(uiScale, 1.0, halfDuration)
		end
	end)
end

function TweenHelper.Shake(guiObject: GuiObject, intensity: number?, duration: number?)
	local originalPos = guiObject.Position
	local amp = intensity or 6
	local stepTime = (duration or 0.3) / 6

	task.spawn(function()
		local offsets = { amp, -amp, amp * 0.6, -amp * 0.6, amp * 0.25, 0 }
		for _, dx in ipairs(offsets) do
			if not guiObject.Parent then
				break
			end
			local info = TweenInfo.new(stepTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			local t = registerAndPlay(guiObject, "shake", info, {
				Position = originalPos + UDim2.fromOffset(dx, 0),
			})
			t.Completed:Wait()
		end
	end)
end

return TweenHelper
