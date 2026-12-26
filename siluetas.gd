extends Node2D
## Primer plano negro: se mueve un poco más rápido que la cámara. Solo decora la parte de arriba.
@export var ancho: float = 2400.0

func _process(_delta: float) -> void:
	var camara := get_viewport().get_camera_2d()
	if camara != null:
		position.x = -0.25 * (camara.get_screen_center_position().x - 320.0)

func _draw() -> void:
	var negro := Color(0.012, 0.02, 0.03)
	for i in range(int(ancho * 1.3 / 520.0)):
		var x := 260.0 + i * 520.0
		draw_arc(Vector2(x, 318), 58.0, 0.0, TAU, 40, negro, 12.0)
		draw_circle(Vector2(x, 318), 12.0, negro)
		for k in range(8):
			var d := Vector2.from_angle(k * TAU / 8.0 + 0.2)
			draw_line(Vector2(x, 318) + d * 60.0, Vector2(x, 318) + d * 72.0, negro, 13.0)
			if k % 2 == 0:
				draw_line(Vector2(x, 318), Vector2(x, 318) + d * 56.0, negro, 7.0)
		draw_line(Vector2(x + 150, 180), Vector2(x + 330, 372), negro, 9.0)
