extends Node2D
## Descarga que corre por el piso: se salta o se rompe con la llave.
var velocidad: float = 130.0
var tiempo: float = 0.0

func _ready() -> void:
	add_to_group("proyectil")
	z_index = 4
	var plano := CanvasItemMaterial.new()
	plano.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plano

func _physics_process(delta: float) -> void:
	tiempo += delta
	position.x += velocidad * delta
	queue_redraw()
	if position.x < 10.0 or position.x > 890.0:
		queue_free()
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador != null and absf(jugador.global_position.x - position.x) < 16.0 and absf(jugador.global_position.y - position.y) < 19.0:
		jugador.recibir_dano(global_position.x)
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color(0.35, 0.75, 1.0, 0.35))
	draw_circle(Vector2.ZERO, 4.0, Color(0.9, 0.98, 1.0))
	for k in range(5):
		var d := Vector2.from_angle(tiempo * 6.0 + k * TAU / 5.0)
		draw_line(d * 4.0, d * 11.0, Color(1.0, 0.92, 0.45), 1.5)
