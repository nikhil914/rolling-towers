class_name UiGlyph
extends Control
## Draws one UiIcons icon centred in its rect. Ignores input.

var icon: StringName = &""
var color_role: StringName = &"text"
var tint: Color = Color(0, 0, 0, 0)
var scale_factor: float = 0.55


func _init(icon_name: StringName = &"", role: StringName = &"text") -> void:
	icon = icon_name
	color_role = role
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()


func _draw() -> void:
	var color: Color = tint if tint.a > 0.0 else UI.color(color_role)
	var parent_button: BaseButton = get_parent() as BaseButton
	if parent_button != null and parent_button.disabled:
		color.a *= 0.45
	UiIcons.draw(self, icon, size * 0.5, minf(size.x, size.y) * scale_factor, color)
