extends Node2D
## Gira durante unos segundos después de arrancarla y se frena sola.
signal detenida(turbina: Node2D)
@export var numero: int = 1
@export var duracion: float = 10.0
const RADIO := 25.0
var restante: float = 0.0
var fija: bool = false
var angulo: float = 0.0
var velocidad: float = 0.0

func _ready() -> void:
	# Sin sombreado: la linterna no la encandila y se lee siempre igual.
	var plano := CanvasItemMaterial.new()
	plano.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plano
	$Cartel.text = "TURBINA %d · %d s" % [numero, int(duracion)]

func girando() -> bool:
	return fija or restante > 0.0

func arrancar() -> void:
	restante = duracion

func fijar() -> void:
	fija = true

func fraccion() -> float:
	return 1.0 if fija else restante / duracion

func _physics_process(delta: float) -> void:
	if not fija and restante > 0.0:
		restante = maxf(0.0, restante - delta)
		if restante == 0.0:
			detenida.emit(self)
	velocidad = move_toward(velocidad, 9.0 if girando() else 0.0, delta * 9.0)
	angulo = fposmod(angulo + velocidad * delta, TAU)
	$Luz.color = Color(0.45, 1.0, 0.7) if girando() else Color(1.0, 0.6, 0.3)
	$Luz.energy = 0.45 if girando() else 0.3
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-20, 18, 40, 12), Color("#1d2b33"))
	draw_circle(Vector2.ZERO, RADIO, Color("#6b8587"))
	draw_circle(Vector2.ZERO, RADIO - 3.0, Color("#16232c"))
	var pala := Color("#9fd8c0") if girando() else Color("#5c7278")
	for i in range(6):
		var d := Vector2.from_angle(angulo + i * TAU / 6.0)
		draw_line(d * 6.0, d * (RADIO - 5.0), pala, 4.0)
	draw_circle(Vector2.ZERO, 6.0, Color("#d5a144"))
	draw_rect(Rect2(-25, 32 - 64, 50, 4), Color("#101a22"))
	draw_rect(Rect2(-25, 32 - 64, 50.0 * fraccion(), 4), Color("#7fe0a8") if fraccion() > 0.35 else Color("#ff8a55"))
