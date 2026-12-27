extends Node2D
## Escritura en la pared que solo aparece cuando la alumbra la linterna.
@export var texto: String = ""
@export var tinta: Color = Color(0.72, 0.94, 0.78)
## Dibuja una calavera con rayos arriba del texto.
@export var calavera: bool = false
@export var capa: int = -7
const ALCANCE := 210.0
var visibilidad: float = 0.0

func alumbrada() -> bool:
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null or not jugador.get_node("Linterna").visible:
		return false
	var d := global_position - jugador.global_position
	return d.x * jugador.mirando > -20.0 and absf(d.x) < ALCANCE and absf(d.y) < 165.0

func _ready() -> void:
	z_index = capa
	modulate.a = 0.0
	rotation = -0.04
	var plano := CanvasItemMaterial.new()
	plano.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plano

func _process(delta: float) -> void:
	visibilidad = move_toward(visibilidad, 1.0 if alumbrada() else 0.0, delta * 1.6)
	modulate.a = visibilidad * 0.85

func _draw() -> void:
	if calavera:
		_dibujar_calavera(Vector2(0, -32))
	var lineas := texto.split("|")
	for i in range(lineas.size()):
		draw_string(ThemeDB.fallback_font, Vector2(-110, i * 15), lineas[i], HORIZONTAL_ALIGNMENT_CENTER, 220, 12, tinta)

func _dibujar_calavera(c: Vector2) -> void:
	var hueco := Color("#10181e")
	draw_circle(c + Vector2(0, -3), 13.0, tinta)
	draw_rect(Rect2(c + Vector2(-8, 6), Vector2(16, 10)), tinta)
	for s in [-1.0, 1.0]:
		draw_circle(c + Vector2(5.5 * s, -2), 3.8, hueco)
		# Un rayo a cada lado.
		draw_polyline(PackedVector2Array([c + Vector2(27 * s, -17), c + Vector2(19 * s, -3), c + Vector2(26 * s, -3), c + Vector2(18 * s, 13)]), Color("#ffd65a"), 2.5)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, 2), c + Vector2(2.5, 6), c + Vector2(-2.5, 6)]), hueco)
	for x in [-4.0, 0.0, 4.0]:
		draw_line(c + Vector2(x, 10), c + Vector2(x, 16), hueco, 1.5)
