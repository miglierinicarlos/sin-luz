extends Area2D
var velocidad: float = 135.0
var vida: float = 2.2

func _physics_process(delta: float) -> void:
	position.x += velocidad * delta
	$Sprite2D.rotation += delta * 9.0
	vida -= delta
	if vida <= 0.0:
		queue_free()
		return
	for cuerpo in get_overlapping_bodies():
		if cuerpo.is_in_group("jugador"):
			cuerpo.recibir_dano(global_position.x)
		queue_free()
		return
