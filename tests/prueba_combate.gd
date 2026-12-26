extends SceneTree

func _initialize() -> void:
	call_deferred("test")

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame

func check(ok: bool, mensaje: String) -> bool:
	print("PASS " if ok else "FAIL ", mensaje)
	if not ok:
		quit(1)
	return ok

func tecla(codigo: Key) -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = codigo
	evento.pressed = true
	Input.parse_input_event(evento)

func test() -> void:
	var nivel = load("res://nivel_01.tscn").instantiate()
	root.add_child(nivel)
	current_scene = nivel
	var p: CharacterBody2D = nivel.get_node("Jugador")
	await frames(60)
	if not check(p.vida == 3 and nivel.get_node("HUD/Corazones/Corazon3").frame == 0, "Tres corazones iniciales"): return
	var robot = nivel.get_node("Robots/Robot01")
	var antes: float = robot.position.x
	await frames(20)
	if not check(absf(robot.position.x - antes) > 1.0, "Robot patrulla"): return
	p.position = robot.position
	p.velocity = Vector2.ZERO
	await frames(8)
	if not check(p.vida == 2 and nivel.get_node("HUD/Corazones/Corazon3").frame == 1, "Contacto robot causa dano y HUD refleja un corazon menos"): return
	await frames(10)
	if not check(p.vida == 2, "Invulnerabilidad evita dano repetido inmediato"): return
	p.position = robot.position - Vector2(34, 0)
	p.velocity = Vector2.ZERO
	p.mirando = 1.0
	tecla(KEY_X)
	await frames(5)
	if not check(not robot.activo and p.get_node("Herramienta").visible, "Tecla X desactiva robot y muestra llave"): return
	if not check(p.golpear() == 0, "Golpe tiene enfriamiento"): return
	p.position = Vector2(300, 475)
	p.velocity = Vector2.ZERO
	await frames(8)
	if not check(nivel.fusibles.size() == 1, "Fusible recogido antes de caer"): return
	var zona = nivel.get_node("Descargas/Descarga01")
	zona.tiempo = 1.7
	p.position = Vector2(480, 515)
	p.velocity = Vector2.ZERO
	p.invulnerable = 0
	await frames(8)
	if not check(zona.peligrosa and p.vida == 1, "Descarga activa quita un corazon"): return
	p.position = Vector2(727, 650)
	p.velocity = Vector2.ZERO
	await frames(100)
	if not check(p.vida == 3 and absf(p.position.x - 100) < 1 and nivel.fusibles.size() == 1, "Derrota restaura vida y conserva fusibles"): return
	p.position = Vector2(2348, 515)
	p.velocity = Vector2.ZERO
	await frames(5)
	if not check(not nivel.intentar_entrar() and not nivel.get_node("Puerta").abierta, "Salida bloqueada sin restaurar energia"): return
	p.position = Vector2(1020, 430)
	await frames(5)
	p.position = Vector2(1810, 430)
	await frames(5)
	if not check(nivel.fusibles.size() == 3, "Recolectar resto de fusibles"): return
	p.position = Vector2(2300, 515)
	await frames(5)
	if not check(nivel.intentar_activar(), "Generador activado"): return
	if not check(not nivel.get_node("Robots/Robot02").activo and not nivel.get_node("Descargas/Descarga03").habilitada, "Energia restaurada neutraliza peligros"): return
	await frames(155)
	var puerta = nivel.get_node("Puerta")
	if not check(puerta.abierta and puerta.get_node("Bloqueo/CollisionShape2D").disabled and puerta.get_node("Sprite2D").frame == 1, "Puerta abierta tras las lamparas"): return
	for nombre in ["paso","salto","golpe","dano","fusible","rele","puerta","motor"]:
		var stream := load("res://assets/audio/" + nombre + ".wav") as AudioStreamWAV
		if not check(stream != null and stream.get_length() > 0, "Audio importado " + nombre): return
	p.position = Vector2(2350, 515)
	p.velocity = Vector2.ZERO
	await frames(5)
	tecla(KEY_E)
	await frames(20)
	if not check(current_scene != null and current_scene.scene_file_path == "res://nivel_02.tscn", "Tecla E entra al segundo nivel"): return
	var nuevo: CharacterBody2D = current_scene.get_node("Jugador")
	await frames(45)
	if not check(nuevo.is_on_floor() and nuevo.vida == 3, "Sala de control jugable"): return
	print("COMBAT TESTS PASSED")
	quit()
