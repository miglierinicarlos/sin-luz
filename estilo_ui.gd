extends RefCounted

static func tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 14
	var normal := caja(Color("#253a45"), Color("#445d66"))
	var hover := caja(Color("#354e58"), Color("#d2a755"))
	var pressed := caja(Color("#52675e"), Color("#e4bb64"))
	var focus := caja(Color(0,0,0,0), Color("#e4bb64"))
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", focus)
	t.set_color("font_color", "Button", Color("#e8eeec"))
	t.set_color("font_hover_color", "Button", Color("#fbdf9e"))
	t.set_color("font_focus_color", "Button", Color("#fbdf9e"))
	t.set_color("font_pressed_color", "Button", Color("#ffffff"))
	t.set_color("font_color", "Label", Color("#e0e9e8"))
	return t

static func caja(fondo: Color, borde: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fondo
	b.border_color = borde
	b.set_border_width_all(1)
	b.content_margin_left = 12.0
	b.content_margin_right = 12.0
	b.content_margin_top = 5.0
	b.content_margin_bottom = 5.0
	return b
