extends "res://robot.gd"
## Lanzador: no camina. Te apunta, avisa con la luz y tira una tuerca que se puede saltar o golpear.
const VISION := 240.0
const CADENCIA := 2.4
const AVISO := 0.5
const Tuerca := preload("res://tuerca.tscn")
var recarga: float = 1.2

func _physics_process(delta: float) -> void:
	if not activo:
		return
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	var ve := false
	if jugador != null:
		var d := jugador.global_position - global_position
		ve = absf(d.x) < VISION and absf(d.y) < 75.0
		if ve:
			direccion = 1.0 if d.x >= 0.0 else -1.0
			presentar("¡Un Lanzador! Saltá las tuercas o pegales con X.")
	# Sin nadie a la vista queda listo, pero siempre avisa antes de tirar.
	recarga = maxf(recarga - delta, 0.0 if ve else AVISO)
	if ve and recarga <= 0.0:
		recarga = CADENCIA
		_tirar()
	var avisando := ve and recarga <= AVISO
	$Luz.energy = 1.4 if avisando else 0.5
	$Sprite2D.frame = 1 if avisando else 0
	$Sprite2D.flip_h = direccion < 0.0
	danar_contacto()

func _tirar() -> void:
	var tuerca: Area2D = Tuerca.instantiate()
	tuerca.velocidad = 135.0 * direccion
	tuerca.position = position + Vector2(18.0 * direccion, 0.0)
	get_parent().add_child(tuerca)
	var audio := get_tree().get_first_node_in_group("audio")
	if audio:
		audio.efecto("golpe", -12.0)
