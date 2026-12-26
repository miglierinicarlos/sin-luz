extends Node2D
## Gotas que caen del techo cerca de la cámara, con eco.
@export var piso: float = 525.0
var espera: float = 1.5
var gota := Vector2.ZERO
var cayendo: bool = false
var velocidad: float = 0.0

func _process(delta: float) -> void:
	if cayendo:
		velocidad += 500.0 * delta
		gota.y += velocidad * delta
		if gota.y >= piso:
			cayendo = false
			espera = randf_range(2.0, 5.0)
			get_tree().call_group("audio", "efecto", "goteo", randf_range(-20.0, -13.0))
		queue_redraw()
		return
	espera -= delta
	var camara := get_viewport().get_camera_2d()
	if espera <= 0.0 and camara != null:
		gota = Vector2(camara.get_screen_center_position().x + randf_range(-280.0, 280.0), 330.0)
		velocidad = 0.0
		cayendo = true

func _draw() -> void:
	if cayendo:
		draw_rect(Rect2(gota.round(), Vector2(2, 5)), Color(0.6, 0.87, 0.95, 0.8))
