extends "res://robot.gd"
## Correcaminos: patrulla lento; si te ve cerca avisa un instante y embiste.
const VISION := 150.0
const AVISO := 0.4
const EMBESTIDA := 190.0
const DESCANSO := 1.2
var aviso: float = 0.0
var carrera: float = 0.0
var descanso: float = 0.0

func _physics_process(delta: float) -> void:
	if not activo:
		return
	tiempo += delta
	descanso = maxf(0.0, descanso - delta)
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	var velocidad := rapidez
	if carrera > 0.0:
		carrera -= delta
		velocidad = EMBESTIDA
		if carrera <= 0.0:
			descanso = DESCANSO
	elif aviso > 0.0:
		aviso -= delta
		velocidad = 0.0
		if aviso <= 0.0:
			carrera = 0.9
	elif descanso <= 0.0 and jugador != null:
		var d := jugador.global_position - global_position
		if absf(d.x) < VISION and absf(d.y) < 40.0:
			direccion = signf(d.x) if d.x != 0.0 else 1.0
			aviso = AVISO
			velocidad = 0.0
			presentar("¡Un Correcaminos! Embiste cuando te ve.")
	var destino := position.x + velocidad * direccion * delta
	position.x = clampf(destino, inicio - amplitud, inicio + amplitud)
	if absf(destino - inicio) >= amplitud and (destino - inicio) * direccion > 0.0:
		if carrera > 0.0:
			descanso = DESCANSO
		carrera = 0.0
		direccion = -direccion
	$Luz.energy = 1.3 if aviso > 0.0 or carrera > 0.0 else 0.55
	$Sprite2D.flip_h = direccion < 0.0
	$Sprite2D.frame = int(tiempo * (18.0 if carrera > 0.0 else 7.0)) % 2
	danar_contacto()
