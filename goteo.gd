extends Node2D
## Gotas que caen del techo cerca de la cámara, con salpicadura y eco.
@export var piso: float = 525.0
@export var techo: float = 330.0
var espera: float = 1.5
var gota := Vector2.ZERO
var cayendo: bool = false
var velocidad: float = 0.0
var salpicadura: float = 0.0

func _process(delta: float) -> void:
	salpicadura = maxf(0.0, salpicadura - delta)
	queue_redraw()
	if cayendo:
		velocidad += 500.0 * delta
		gota.y += velocidad * delta
		if gota.y >= piso:
			gota.y = piso
			cayendo = false
			salpicadura = 0.35
			espera = randf_range(1.2, 3.5)
			get_tree().call_group("audio", "efecto", "goteo", randf_range(-20.0, -13.0))
		return
	espera -= delta
	var camara := get_viewport().get_camera_2d()
	if espera <= 0.0 and camara != null:
		gota = Vector2(camara.get_screen_center_position().x + randf_range(-280.0, 280.0), techo)
		velocidad = 0.0
		cayendo = true

func _draw() -> void:
	var color := Color(0.6, 0.87, 0.95, 0.8)
	if cayendo:
		draw_rect(Rect2(gota.round(), Vector2(2, 5)), color)
	elif salpicadura > 0.0:
		var t := 0.35 - salpicadura
		color.a = salpicadura / 0.35 * 0.8
		for k in range(5):
			var p := gota + Vector2((k - 2) * 34.0 * t, -60.0 * t + 190.0 * t * t)
			draw_rect(Rect2(p.round(), Vector2(2, 2)), color)
