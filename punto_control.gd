extends Node2D
var activo: bool = false

func activar() -> void:
	activo = true
	$Luz.color = Color(0.45, 1.0, 0.7)
	$Luz.energy = 0.9
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-6, 11, 12, 4), Color("#2b343b"))
	draw_rect(Rect2(-1, -14, 3, 26), Color("#7f8d93"))
	draw_circle(Vector2(0.5, -18), 6.0, Color("#151d24"))
	draw_circle(Vector2(0.5, -18), 4.0, Color("#7fe0a8") if activo else Color("#b5682f"))
