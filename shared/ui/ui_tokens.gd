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
@export var board_light: UiBoardPalette
@export var board_dark: UiBoardPalette
## Board colours swapped in by the colour-blind aid setting: role -> Color.
## Picked from a palette that stays distinct for the common kinds of colour
## blindness, so damage lines, warnings and flood tiles do not rely on red
## against green or orange.
@export var board_aid: Dictionary = {}

@export_group("Pieces")
## How far a picked-up piece rises, in dp.
@export var piece_lift_dp: float = 10.0
## Largest lean while moving, in radians, and the speed (dp per second) that reaches it.
@export var piece_lean_max: float = 0.22
@export var piece_lean_speed_dp: float = 240.0
## Squash on landing as a fraction of size, and the spring that settles it.
@export var piece_squash: float = 0.22
@export var piece_spring: float = 260.0
@export var piece_damping: float = 14.0
## Idle breathing as a fraction of size, and its period in seconds.
@export var piece_breathe: float = 0.025
@export var piece_breathe_seconds: float = 2.4
## Invalid-move shake: duration in seconds, distance in dp, shakes per second.
@export var piece_bonk_seconds: float = 0.3
@export var piece_bonk_dp: float = 4.0
@export var piece_bonk_rate: float = 28.0
## Hop height in dp and duration of one hop in seconds.
@export var piece_hop_dp: float = 14.0
@export var piece_hop_seconds: float = 0.32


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


func board(dark_mode: bool, aid: bool = false) -> UiBoardPalette:
	var base: UiBoardPalette = board_dark if dark_mode else board_light
	if not aid:
		return base
	var out: UiBoardPalette = base.duplicate() as UiBoardPalette
	for role: String in board_aid:
		var c: Color = board_aid[role]
		var old: Color = out.get(role) as Color
		out.set(role, Color(c, old.a))
	return out
