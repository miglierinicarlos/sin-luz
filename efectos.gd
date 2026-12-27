extends Node2D
## Vapor en las válvulas y chispas en los cables rotos. Solo decora: no lastima.
@export var fugas: PackedVector2Array
@export var cables: PackedVector2Array
var tiempo: float = 0.0
var espera: float = 1.5
var chispa: float = 0.0
var origen := Vector2.ZERO
var luz: PointLight2D

func _ready() -> void:
	z_index = 1
	var plano := CanvasItemMaterial.new()
	plano.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plano
	luz = PointLight2D.new()
	luz.texture = preload("res://assets/luz_radial.png")
	luz.texture_scale = 0.6
	luz.color = Color(1.0, 0.8, 0.5)
	luz.energy = 0.0
	add_child(luz)

func _centro() -> float:
	var camara := get_viewport().get_camera_2d()
	return camara.get_screen_center_position().x if camara != null else 320.0

func _process(delta: float) -> void:
	tiempo += delta
	espera -= delta
	chispa = maxf(0.0, chispa - delta)
	# Resplandor que se apaga de a poco, separado por segundos: sin parpadeo rápido.
	luz.energy = chispa * 0.9
	if espera <= 0.0:
		espera = randf_range(2.2, 4.5)
		var cerca: Array[Vector2] = []
		for p in cables:
			if absf(p.x - _centro()) < 330.0:
				cerca.append(p)
		if not cerca.is_empty():
			origen = cerca.pick_random()
			chispa = 0.8
			luz.position = origen
	queue_redraw()

func _draw() -> void:
	var centro := _centro()
	for i in range(fugas.size()):
		if absf(fugas[i].x - centro) > 380.0:
			continue
		# Cada fuga sopla unos segundos y descansa.
		var fuerza := clampf(sin(tiempo * 0.9 + i * 2.1) + 0.35, 0.0, 1.0)
		var lado := -1.0 if i % 2 == 0 else 1.0
		for k in range(9):
			var f := fposmod(tiempo * 0.75 + k / 9.0, 1.0)
			var p := fugas[i] + Vector2(lado * 46.0 * f, -34.0 * f * f + 3.0 * sin(k * 2.0 + tiempo))
			draw_circle(p.round(), 2.0 + 8.0 * f, Color(0.78, 0.86, 0.86, 0.20 * (1.0 - f) * fuerza))
	if chispa > 0.0:
		var t := 0.8 - chispa
		for k in range(8):
			var v := Vector2.from_angle(-2.9 + k * 0.38) * (38.0 + (k * 13) % 31)
			var p := origen + v * t + Vector2(0, 150.0 * t * t)
			draw_rect(Rect2(p.round(), Vector2(2, 2)), Color(1.0, 0.82, 0.42, chispa / 0.8))
