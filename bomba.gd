extends Node2D
## Bomba de drenaje: la rueda gira mientras funciona.
@export var numero: int = 1
var encendida: bool = false
var giro: float = 0.0

func _ready() -> void:
	$Cartel.text = "BOMBA %d" % numero

func encender() -> void:
	encendida = true
	$Luz.color = Color(0.45, 1.0, 0.7)

func _process(delta: float) -> void:
	if encendida:
		giro += delta * 5.0
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-24, -8, 48, 23), Color("#151d24"))
	draw_rect(Rect2(-22, -6, 44, 19), Color("#3f5a57"))
	draw_rect(Rect2(-22, -6, 44, 3), Color("#7f9d97"))
	draw_rect(Rect2(14, -22, 8, 18), Color("#a56b3a"))
	draw_circle(Vector2(-5, -2), 15.0, Color("#151d24"))
	draw_circle(Vector2(-5, -2), 13.0, Color("#c0633f"))
	draw_circle(Vector2(-5, -2), 9.0, Color("#26343a"))
	for k in range(4):
		var d := Vector2.from_angle(giro + k * PI / 2.0)
		draw_line(Vector2(-5, -2), Vector2(-5, -2) + d * 11.0, Color("#e0a070"), 3.0)
	draw_rect(Rect2(15, 3, 5, 5), Color("#7fe0a8") if encendida else Color("#ff8a55"))
