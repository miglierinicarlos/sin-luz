extends Node2D
## Agua del túnel. Con corriente electrocuta; un interruptor la corta por unos segundos.
@export var ancho: float = 300.0
@export var profundidad: float = 30.0
var corte: float = 0.0
var duracion: float = 1.0
var apagada: bool = false
var tiempo: float = 0.0

func _ready() -> void:
	z_index = 3
	var plano := CanvasItemMaterial.new()
	plano.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plano

func con_corriente() -> bool:
	return not apagada and corte <= 0.0

func cortar(segundos: float) -> void:
	corte = segundos
	duracion = segundos

func _physics_process(delta: float) -> void:
	tiempo += delta
	corte = maxf(0.0, corte - delta)
	queue_redraw()
	if not con_corriente():
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return
	var pies := jugador.global_position + Vector2(0, 14) - global_position
	if pies.x > 0.0 and pies.x < ancho and pies.y > 3.0 and pies.y < profundidad + 40.0:
		jugador.electrocutar()

func _draw() -> void:
	var viva := con_corriente()
	draw_rect(Rect2(0, 0, ancho, profundidad), Color(0.10, 0.42, 0.55, 0.50) if viva else Color(0.10, 0.24, 0.27, 0.50))
	var borde := Color(0.45, 0.88, 1.0) if viva else Color(0.35, 0.52, 0.52)
	for x in range(0, int(ancho), 8):
		var y := roundf(1.5 * sin(tiempo * 2.0 + x * 0.11))
		draw_rect(Rect2(x, y, minf(8.0, ancho - x), 2), borde)
	if viva:
		# Arcos que se desplazan despacio, sin destellos de pantalla completa.
		for i in range(int(ancho / 60.0)):
			var x := fposmod(i * 60.0 + tiempo * 22.0, ancho - 24.0)
			var puntos := PackedVector2Array()
			for k in range(5):
				puntos.append(Vector2(x + k * 6.0, -3.0 - 5.0 * absf(sin(tiempo * 5.0 + i * 2.0 + k * 1.9))))
			draw_polyline(puntos, Color(1.0, 0.92, 0.45), 1.5)
