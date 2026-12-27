extends Node2D
## Camioneta de EPAC: brazo articulado, balde y globo de diálogo del chofer.
const BASE := Vector2(48, -16)
const CHOFER := Vector2(-28, -46)
const LETRA := 13
## Corre el globo para que no lo tape la grúa cuando está levantada.
@export var corrimiento: float = -14.0
var frase: String = ""

func _ready() -> void:
	$Balde.draw.connect(_dibujar_balde)

func decir(texto: String) -> void:
	frase = texto

func _process(_delta: float) -> void:
	queue_redraw()
	$Balde.queue_redraw()

func _draw() -> void:
	if frase.is_empty():
		return
	var fuente := ThemeDB.fallback_font
	var lineas := frase.split("|")
	var ancho := 0.0
	for linea in lineas:
		ancho = maxf(ancho, fuente.get_string_size(linea, HORIZONTAL_ALIGNMENT_LEFT, -1, LETRA).x)
	var caja := Rect2(CHOFER.x - ancho / 2.0 - 9.0 + corrimiento, CHOFER.y - 30.0 - lineas.size() * 17.0, ancho + 18.0, lineas.size() * 17.0 + 8.0)
	draw_rect(caja.grow(2.0), Color("#1b2230"))
	draw_rect(caja, Color("#f7f4e6"))
	draw_colored_polygon(PackedVector2Array([Vector2(CHOFER.x - 6, caja.end.y), Vector2(CHOFER.x + 6, caja.end.y), CHOFER + Vector2(0, 4)]), Color("#f7f4e6"))
	for i in range(lineas.size()):
		draw_string(fuente, Vector2(caja.position.x, caja.position.y + 15.0 + i * 17.0), lineas[i], HORIZONTAL_ALIGNMENT_CENTER, caja.size.x, LETRA, Color("#1b2230"))

func _dibujar_balde() -> void:
	var balde: Node2D = $Balde
	var base := BASE - balde.position
	var fin := Vector2(-20, 2)
	var codo := Vector2(minf(base.x, fin.x) - 34.0, minf(base.y, fin.y) - 30.0)
	for par in [[base, codo], [codo, fin]]:
		balde.draw_line(par[0], par[1], Color("#1b2230"), 10.0)
		balde.draw_line(par[0], par[1], Color("#e4e8ea"), 7.0)
		balde.draw_line(par[0] + Vector2(0, 2), par[1] + Vector2(0, 2), Color("#b4bec4"), 2.0)
	for p in [base, codo, fin]:
		balde.draw_circle(p, 5.0, Color("#1b2230"))
		balde.draw_circle(p, 3.0, Color("#d5742f"))
	# Frente del balde: tapa las piernas de quien está adentro.
	balde.draw_rect(Rect2(-22, -14, 44, 22), Color("#1b2230"))
	balde.draw_rect(Rect2(-20, -12, 40, 18), Color("#e4e8ea"))
	balde.draw_rect(Rect2(-22, -15, 44, 4), Color("#d5742f"))
	balde.draw_rect(Rect2(-14, -5, 28, 2), Color("#b4bec4"))
