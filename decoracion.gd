extends Node2D
## Decoración no interactiva. La física y los peligros pertenecen a las escenas.
@export var ancho: int = 2400
@export var sala_control: bool = false
var tiempo: float = 0.0
@onready var camara: Camera2D = get_viewport().get_camera_2d()
@onready var fondo: Sprite2D = $FondoProfundo

func _process(delta: float) -> void:
	tiempo += delta
	if is_instance_valid(camara):
		var izquierda := maxf(camara.get_screen_center_position().x - 320.0, 0.0)
		fondo.position.x = floor(izquierda * 0.32)
	queue_redraw()

func _draw() -> void:
	# Polvo suspendido y vapor: partículas suaves, sin colisiones ni destellos rápidos.
	var centro := camara.get_screen_center_position().x if is_instance_valid(camara) else 320.0
	var inicio := maxi(0, int(centro - 400.0))
	var fin := mini(ancho, int(centro + 400.0))
	for i in range(inicio / 19, fin / 19 + 1):
		var x := float(i * 19) + sin(tiempo * 0.28 + i * 4.1) * 13.0
		var y := 260.0 + fposmod(float(i * 97) - tiempo * (4.0 + float(i % 4)), 245.0)
		var alpha := 0.10 + 0.08 * sin(tiempo * 0.7 + i)
		draw_rect(Rect2(floor(x), floor(y), 1, 1), Color(0.8, 0.89, 0.88, alpha))
	for i in range(inicio / 430, fin / 430 + 1):
		var x := float(i * 430 + 120)
		if x >= ancho:
			continue
		for j in range(6):
			var fase := fposmod(tiempo * 0.35 + j / 6.0 + i * 0.17, 1.0)
			var p := Vector2(x + sin(fase * 5.0 + i) * 12.0, 468.0 - fase * 73.0)
			var c := Color(0.73, 0.83, 0.82, 0.10 * sin(fase * PI))
			var radio := 3.0 + fase * 7.0
			draw_circle(p.round(), radio, c)
	# LEDs de maquinaria de fondo, ritmo lento y discreto.
	for i in range(inicio / 320, fin / 320 + 1):
		var x := float(i * 320 + 55)
		if x < ancho:
			var intensidad := 0.46 + 0.23 * sin(tiempo * 1.2 + i * 1.4)
			draw_rect(Rect2(x, 344 if sala_control else 432, 3, 2), Color(0.48, 0.89, 0.70, intensidad))
