extends AnimatableBody2D
## Plataforma que va y viene. Colgada de cadenas o columna que sube desde el piso.
@export var tamano: Vector2 = Vector2(120, 14)
@export var recorrido: Vector2 = Vector2(120, 0)
@export var periodo: float = 5.0
@export var cadenas: bool = true
@onready var inicio: Vector2 = position
var tiempo: float = 0.0

func _ready() -> void:
	sync_to_physics = true
	var forma := RectangleShape2D.new()
	forma.size = tamano
	$CollisionShape2D.shape = forma

func _physics_process(delta: float) -> void:
	tiempo += delta
	position = inicio + recorrido * (0.5 - 0.5 * cos(tiempo * TAU / periodo))
	queue_redraw()

func _draw() -> void:
	var r := Rect2(-tamano / 2.0, tamano)
	if cadenas:
		for x in [r.position.x + 8.0, r.end.x - 8.0]:
			for y in range(int(180.0 - position.y), int(r.position.y), 8):
				draw_rect(Rect2(x - 2, y, 4, 5), Color("#7c8d92"), false, 1.0)
	draw_rect(r, Color("#4d5f66"))
	draw_rect(Rect2(r.position, Vector2(tamano.x, 3)), Color("#c9d6d4"))
	for x in range(4, int(tamano.x) - 6, 12):
		draw_rect(Rect2(r.position + Vector2(x, 6), Vector2(6, 3)), Color("#d5a144"))
