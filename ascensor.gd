extends Node2D
func _draw() -> void:
	draw_line(Vector2(0, -420), Vector2(0, -34), Color("#7c8d92"), 2.0)
	draw_rect(Rect2(-22, -34, 44, 54), Color("#1a2529"))
	for x in range(-18, 20, 9):
		draw_line(Vector2(x, -28), Vector2(x, 18), Color("#33484a"), 2.0)
	draw_rect(Rect2(-22, -34, 44, 54), Color("#8fa39f"), false, 3.0)
	draw_rect(Rect2(-24, 17, 48, 4), Color("#d5a144"))
