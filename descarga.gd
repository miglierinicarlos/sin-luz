extends Area2D

@export var fase_inicial: float = 0.0
var tiempo: float = 0.0
var habilitada: bool = true
var peligrosa: bool = false

func _ready() -> void:
	tiempo = fase_inicial

func _physics_process(delta: float) -> void:
	if not habilitada:
		return
	tiempo = fposmod(tiempo + delta, 3.0)
	peligrosa = tiempo >= 1.6 and tiempo < 2.65
	$Luz.energy = 1.0 if peligrosa else (0.4 if tiempo > 1.1 else 0.15)
	for cuerpo in get_overlapping_bodies():
		if peligrosa and cuerpo.is_in_group("jugador"):
			cuerpo.recibir_dano(global_position.x)
	queue_redraw()

func desactivar() -> void:
	habilitada = false
	peligrosa = false
	$Luz.color = Color(0.4, 1, 0.7)
	$Luz.energy = 0.2
	set_deferred("monitoring", false)
	set_physics_process(false)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-20, 11, 40, 4), Color(0.64, 0.46, 0.22))
	for i in range(5):
		draw_rect(Rect2(-19 + i * 8, 11, 4, 4), Color(0.18, 0.20, 0.22))
	var indicador := Color(0.4, 0.9, 0.65) if not habilitada else (Color(1, 0.68, 0.27) if not peligrosa else Color(1, 0.38, 0.25))
	draw_rect(Rect2(-19, 6, 4, 4), indicador)
	if peligrosa:
		for i in range(3):
			var x := -14 + i * 14
			var cambio := 3.0 * sin(tiempo * 15 + i)
			var puntos := PackedVector2Array([Vector2(x, 10), Vector2(x + 4 + cambio, 3), Vector2(x - 3, -5), Vector2(x + 2, -15)])
			draw_polyline(puntos, Color(0.55, 0.86, 1.0), 2.0)
			draw_polyline(puntos, Color(0.95, 0.98, 1.0), 1.0)
