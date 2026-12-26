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

func tecla_r() -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = KEY_R
	evento.pressed = true
	Input.parse_input_event(evento)
	var salida := InputEventKey.new()
	salida.physical_keycode = KEY_R
	salida.pressed = false
	Input.parse_input_event(salida)

func test() -> void:
	var nivel = load("res://nivel_01.tscn").instantiate()
	root.add_child(nivel)
	var p: CharacterBody2D = nivel.get_node("Jugador")
	await frames(60)
	for robot in nivel.get_node("Robots").get_children():
		for lado in [1, -1]:
			# Jugador inicia a 50 px, sobre el suelo, y camina hacia el robot.
			robot.position.x = robot.inicio
			robot.direccion = -float(lado)
			p.position = Vector2(robot.inicio - lado * 50, 515)
			p.velocity = Vector2.ZERO
			p.vida = 3
			p.invulnerable = 0.0
			await frames(3)
			var accion := "ui_right" if lado == 1 else "ui_left"
			Input.action_press(accion)
			await frames(30)
			Input.action_release(accion)
			if not check(p.vida == 2 and p.is_on_floor(), "%s accesible desde %s y causa dano." % [robot.name, "izquierda" if lado == 1 else "derecha"]): return
		robot.position.x = robot.inicio
		p.position = Vector2(robot.inicio - 34, 515)
		p.velocity = Vector2.ZERO
		p.mirando = 1.0
		p.espera_golpe = 0.0
		if not check(p.golpear() == 1 and not robot.activo, "%s desactivado desde zona caminable" % robot.name): return
	p.vida = 3
	p.invulnerable = 0.0
	p.position = Vector2(727, 610)
	p.velocity = Vector2.ZERO
	await frames(3)
	tecla_r()
	await frames(3)
	if not check(absf(p.position.x - 727.0) < 1.0 and not p.is_on_floor(), "R no evita una caida"): return
	await frames(95)
	if not check(absf(p.position.x - 100.0) < 1.0 and p.vida == 2 and p.is_on_floor(), "Caida cobra un corazon"): return
	p.position = Vector2(200, 515)
	p.velocity = Vector2.ZERO
	await frames(5)
	tecla_r()
	await frames(3)
	if not check(absf(p.position.x - 100.0) < 1.0 and p.vida == 2, "R permite volver solo desde suelo y no regenera vida"): return
	print("ACCESS TESTS PASSED")
	quit()
