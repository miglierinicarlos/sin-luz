extends Node2D
## Rayo de la Sobrecarga: marca el piso, espera y recién después cae.
const AVISO := 0.95
const CAIDA := 0.35
const ANCHO := 14.0
var tiempo: float = 0.0

func _ready() -> void:
	z_index = 4
	var plano := CanvasItemMaterial.new()
	plano.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plano

func cayendo() -> bool:
	return tiempo >= AVISO

func _physics_process(delta: float) -> void:
	tiempo += delta
	queue_redraw()
	if tiempo > AVISO + CAIDA:
		queue_free()
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if cayendo() and jugador != null and absf(jugador.global_position.x - global_position.x) < ANCHO + 6.0:
		jugador.recibir_dano(global_position.x)

func _draw() -> void:
	if not cayendo():
		var a := 0.25 + 0.5 * tiempo / AVISO
		draw_rect(Rect2(-ANCHO, -200, ANCHO * 2.0, 200), Color(1.0, 0.75, 0.35, a * 0.16))
		draw_rect(Rect2(-ANCHO, -4, ANCHO * 2.0, 4), Color(1.0, 0.75, 0.35, a))
		return
	var a := 1.0 - (tiempo - AVISO) / CAIDA
	draw_rect(Rect2(-ANCHO, -200, ANCHO * 2.0, 200), Color(0.55, 0.85, 1.0, 0.25 * a))
	for q in range(2):
		var puntos := PackedVector2Array()
		for k in range(11):
			puntos.append(Vector2(9.0 * sin(k * 2.3 + q * 2.0), -200.0 + k * 20.0))
		draw_polyline(puntos, Color(0.85, 0.96, 1.0, a), 3.0)
