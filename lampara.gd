extends PointLight2D
## Lámpara vieja: la intensidad sube y baja despacio, sin destellos rápidos.
@export var fase: float = 0.0
@export var base: float = 0.75
var tiempo: float = 0.0
var fija: bool = false

func _process(delta: float) -> void:
	tiempo += delta
	energy = 1.2 if fija else base * (0.7 + 0.2 * sin(tiempo * 1.3 + fase) + 0.1 * sin(tiempo * 2.9 + fase * 2.0))

func _draw() -> void:
	if name == "Baliza":
		return
	draw_line(Vector2(0, -60), Vector2(0, -6), Color("#26343a"), 2.0)
	draw_rect(Rect2(-14, -8, 28, 5), Color("#4a5f5c"))
	draw_rect(Rect2(-10, -3, 20, 3), Color("#ffe2a0"))
