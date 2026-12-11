class_name UiTokens
extends Resource
## Design tokens: colour roles, spacing, radii, elevation, type scale and motion.
## Sizes are in dp and converted to base canvas pixels with px_per_dp.

const DEFAULT_PATH: String = "res://shared/ui/tokens.tres"

## Base canvas pixels per dp. The canvas is 1080 px tall; most phones are
## 360 dp or more tall in landscape, so 3 px per dp keeps 48 dp targets real.
@export var px_per_dp: float = 3.0
@export var min_touch_dp: float = 48.0
## Spacing steps: xs, s, m, l, xl.
@export var spacing_dp: PackedFloat32Array = [4.0, 8.0, 12.0, 16.0, 24.0]
@export var radius_small_dp: float = 8.0
@export var radius_dp: float = 14.0
@export var radius_large_dp: float = 24.0
@export var elevation_dp: float = 4.0
@export var outline_dp: float = 1.0
@export var focus_ring_dp: float = 2.0
## Type scale in sp, keyed by label style name.
@export var type_scale_sp: Dictionary = {}
## Text size multipliers offered in settings.
@export var text_scales: PackedFloat32Array = [1.0, 1.15, 1.3]
## Shared motion timings in seconds.
@export var motion_fast: float = 0.15
@export var motion_normal: float = 0.25
@export var motion_slow: float = 0.3
## Distances and durations are multiplied by this when reduce motion is on.
@export var reduce_motion_factor: float = 0.5
## Weight of the display and body fonts.
@export var display_weight: int = 600
@export var body_weight: int = 600
@export var light: UiPalette
@export var dark: UiPalette


static func load_default() -> UiTokens:
	return load(DEFAULT_PATH) as UiTokens


func px(dp: float) -> float:
	return dp * px_per_dp


func space(step: int) -> float:
	return px(spacing_dp[clampi(step, 0, spacing_dp.size() - 1)])


func font_px(style: StringName, text_scale: float = 1.0) -> int:
	var sp: float = float(type_scale_sp.get(String(style), type_scale_sp.get("Body", 15.0)))
	return roundi(sp * px_per_dp * text_scale)


func palette(dark_mode: bool) -> UiPalette:
	return dark if dark_mode else light
