class_name UiPalette
extends Resource
## One set of colour roles. Light and dark themes each have one.

@export var bg: Color = Color.WHITE
@export var surface: Color = Color.WHITE
@export var surface_alt: Color = Color.WHITE
@export var outline: Color = Color.GRAY
@export var primary: Color = Color.BLACK
@export var on_primary: Color = Color.WHITE
@export var accent: Color = Color.ORANGE
@export var on_accent: Color = Color.BLACK
@export var success: Color = Color.GREEN
@export var danger: Color = Color.RED
@export var text: Color = Color.BLACK
@export var text_muted: Color = Color.DIM_GRAY
@export var scrim: Color = Color(0, 0, 0, 0.5)
## Alpha of the faint background motif drawn behind screens.
@export var motif_alpha: float = 0.08


## WCAG relative luminance of an opaque colour.
static func luminance(c: Color) -> float:
	var channels: Array[float] = [c.r, c.g, c.b]
	var lin: Array[float] = []
	for v: float in channels:
		lin.append(v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


## WCAG contrast ratio between two opaque colours, from 1 to 21.
static func contrast(a: Color, b: Color) -> float:
	var la: float = luminance(a)
	var lb: float = luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)
