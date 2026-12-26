extends "res://robot.gd"
## Dron: vuela subiendo y bajando, y te sigue dentro de su zona. Cuando sube se pasa por abajo.
const VISION := 170.0
const RECORRIDO := 24.0
@onready var altura: float = position.y

func _physics_process(delta: float) -> void:
	if not activo:
		return
	tiempo += delta
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador != null and absf(jugador.global_position.x - global_position.x) < VISION:
		var d := jugador.global_position.x - global_position.x
		if absf(d) > 6.0:
			direccion = signf(d)
		presentar("¡Un Dron! Cuando sube, pasale por abajo.")
	position.x = clampf(position.x + rapidez * direccion * delta, inicio - amplitud, inicio + amplitud)
	if absf(position.x - inicio) >= amplitud:
		direccion = signf(inicio - position.x)
	position.y = altura + RECORRIDO * sin(tiempo * 2.2)
	$Sprite2D.flip_h = direccion < 0.0
	$Sprite2D.frame = int(tiempo * 16.0) % 2
	danar_contacto()

func deshabilitar(restaurado: bool = false) -> bool:
	if not super(restaurado):
		return false
	if not restaurado:
		create_tween().tween_property(self, "position:y", 517.0, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	return true
