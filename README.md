# roblox-ui-helpers

A lightweight, strict-typed (`--!strict`) Luau UI utility suite for **Roblox Studio**. Built to eliminate repetitive tween boilerplate, prevent overlapping property conflicts, and deliver responsive HUD feedback across mobile and desktop devices.

## Modules

- **`TweenHelper.luau`** — Centralized `TweenService` wrapper with per-instance active tween tracking, built-in easing presets (`Snappy`, `Smooth`, `Bouncy`, `Elastic`), `Fade`, `PopScale`, `SlideIn`, `Pulse`, and `Shake`.
- **`ButtonAnimator.luau`** — Automatic hover, press, and audio feedback binder for `GuiButton` instances with automatic `UIScale` injection and memory-safe cleanup.
- **`ToastQueue.luau`** — Sequential, non-overlapping HUD notification queue manager for gameplay alerts and rewards.

## Quick Example

```lua
local TweenHelper = require(ReplicatedStorage.UIHelpers.TweenHelper)
local ButtonAnimator = require(ReplicatedStorage.UIHelpers.ButtonAnimator)

ButtonAnimator.Bind(playButton, {
	HoverScale = 1.06,
	PressScale = 0.94,
	OnClick = function()
		TweenHelper.SlideIn(mainMenuFrame, UDim2.fromScale(0.5, 0.5))
	end,
})
