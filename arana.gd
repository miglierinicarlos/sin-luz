extends "res://robot.gd"
## Araña averiada: te persigue en la oscuridad y se queda quieta mientras la alumbrás.
const VISION := 190.0
const ALCANCE_LUZ := 200.0
const PERSECUCION := 125.0
var alumbrada: bool = false

func _physics_process(delta: float) -> void:
	if not activo:
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return
	var d := global_position - jugador.global_position
	alumbrada = jugador.get_node("Linterna").visible and d.x * jugador.mirando > 0.0 and absf(d.x) < ALCANCE_LUZ and absf(d.y) < 60.0
	$Luz.color = Color(0.7, 0.85, 1.0) if alumbrada else Color(1, 0.3, 0.2)
	if alumbrada:
		presentar("¡Una araña! Si la alumbrás se frena. Pegale con X.")
	else:
		tiempo += delta
		var velocidad := rapidez
		if absf(d.x) < VISION and absf(d.y) < 60.0:
			velocidad = PERSECUCION
			if absf(d.x) > 4.0:
				direccion = -signf(d.x)
		position.x = clampf(position.x + velocidad * direccion * delta, inicio - amplitud, inicio + amplitud)
		if absf(position.x - inicio) >= amplitud:
			direccion = signf(inicio - position.x)
		$Sprite2D.flip_h = direccion < 0.0
		$Sprite2D.frame = int(tiempo * 12.0) % 2
	danar_contacto()
