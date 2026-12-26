extends Node2D

var abierta: bool = false

func abrir() -> void:
	if abierta:
		return
	abierta = true
	$Sprite2D.frame = 1
	$Bloqueo/CollisionShape2D.set_deferred("disabled", true)
	$Luz.color = Color(0.45, 1, 0.7)
	$Luz.energy = 0.9
	var audio := get_tree().get_first_node_in_group("audio")
	if audio:
		audio.efecto("puerta", -4.0)
