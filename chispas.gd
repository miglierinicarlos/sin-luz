extends Node2D

@export var fase: float = 0.0
var tiempo: float = 0.0

func _process(delta: float) -> void:
	tiempo += delta
	queue_redraw()

func _draw() -> void:
	# Efecto visual; no provoca daño.
	for i in range(5):
		var t := fposmod(tiempo + fase + i * 0.055, 2.4)
		if t < 0.35:
			var a := -2.85 + i * 0.47
			var v := Vector2(cos(a), sin(a)) * (44.0 + i * 6.0)
			var p := v * t + Vector2(0, 130 * t * t)
			draw_line(p, p - v * 0.04, Color(1, 0.74, 0.28, 1.0 - t / 0.35), 1.0)
			draw_rect(Rect2(p, Vector2(1, 1)), Color(1, 0.96, 0.76))
