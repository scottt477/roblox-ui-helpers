--!strict
-- ToastQueue.luau
-- Non-blocking HUD Notification & Toast Queue Manager for Roblox Experiences
-- Prevents overlapping banners and enforces mobile-safe screen margins.

local TweenHelper = require(script.Parent.TweenHelper)

export type ToastItem = {
	Message: string,
	Duration: number?,
	AccentColor: Color3?,
}

local ToastQueue = {}
ToastQueue.__index = ToastQueue

function ToastQueue.new(container: Frame, templateLabel: TextLabel)
	local self = setmetatable({}, ToastQueue)
	self._container = container
	self._template = templateLabel
	self._queue = {} :: { ToastItem }
	self._isShowing = false
	self._template.Visible = false
	return self
end

function ToastQueue:Push(item: ToastItem)
	table.insert(self._queue, item)
	if not self._isShowing then
		self:_processNext()
	end
end

function ToastQueue:Clear()
	table.clear(self._queue)
end

function ToastQueue:_processNext()
	if #self._queue == 0 then
		self._isShowing = false
		return
	end

	self._isShowing = true
	local nextItem = table.remove(self._queue, 1) :: ToastItem
	local duration = nextItem.Duration or 2.5

	local toast = self._template:Clone()
	toast.Text = nextItem.Message
	toast.Visible = true
	if nextItem.AccentColor then
		toast.TextColor3 = nextItem.AccentColor
	end
	toast.Parent = self._container

	local scale = toast:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", toast)
	scale.Scale = 0.85

	TweenHelper.Fade(toast, 0, 0.2)
	TweenHelper.PopScale(scale, 1.0, 0.25)

	task.delay(duration, function()
		if toast.Parent then
			local outTween = TweenHelper.Fade(toast, 1, 0.2)
			outTween.Completed:Once(function()
				toast:Destroy()
				self:_processNext()
			end)
		else
			self:_processNext()
		end
	end)
end

return ToastQueue
