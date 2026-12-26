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

func saltar(n: int) -> void:
	Input.action_press("ui_right")
	Input.action_press("ui_accept")
	await frames(2)
	Input.action_release("ui_accept")
	await frames(n-2)
	Input.action_release("ui_right")
	await frames(15)

func tecla_e() -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = KEY_E
	evento.pressed = true
	Input.parse_input_event(evento)
	var salida := InputEventKey.new()
	salida.physical_keycode = KEY_E
	salida.pressed = false
	Input.parse_input_event(salida)

func test() -> void:
	change_scene_to_file("res://nivel_02.tscn")
	await frames(60)
	var n = current_scene
	var p: CharacterBody2D = n.get_node("Jugador")
	if not check(p.is_on_floor() and p.vida == 3, "Nivel 02 inicia jugable"): return
	var estados := func(): return n.reles.map(func(r): return int(r.estado))
	if not check(estados.call() == [0, 0, 0, 0], "Inicio: los cuatro apagados"): return
	if not check(not n.interactuar(), "No se opera un rele a distancia"): return
	p.position = Vector2(1830, 515)
	p.velocity = Vector2.ZERO
	await frames(5)
	if not check(not n.verificar() and not n.completada, "Panel rechaza circuito incorrecto"): return
	# Cada caso: salida, frames de salto, altura esperada, estados luego de E.
	for caso in [["A", Vector2(312, 475), 42, 430.0, [1, 0, 0, 0]], ["B", Vector2(878, 475), 42, 430.0, [1, 1, 0, 0]], ["C", Vector2(1050, 430), 45, 385.0, [1, 1, 1, 0]], ["D", Vector2(1410, 515), 45, 475.0, [1, 1, 1, 1]]]:
		p.position = caso[1]
		p.velocity = Vector2.ZERO
		await frames(5)
		await saltar(caso[2])
		if not check(p.is_on_floor() and absf(p.position.y - caso[3]) < 1.0, "Rele %s alcanzable saltando" % caso[0]): return
		tecla_e()
		await frames(3)
		if not check(estados.call() == caso[4], "Rele %s se enciende y los demas no cambian" % caso[0]): return
		tecla_e()
		await frames(3)
		if not check(estados.call() == caso[4], "Otro toque no lo apaga"): return
	if not check(n.circuito_correcto() and not n.verificar(), "No se verifica panel a distancia"): return
	p.position = Vector2(1830, 515)
	p.velocity = Vector2.ZERO
	await frames(5)
	tecla_e()
	await frames(3)
	if not check(n.completada and n.get_node("PanelControl/Sprite2D").frame == 1, "Panel acepta los cuatro encendidos"): return
	if not check(not n.get_node("Robots/Robot01").activo and not n.get_node("Descargas/Descarga01").habilitada, "Peligros neutralizados al completar"): return
	if not check(not n.interactuar(), "Circuito final no cambia accidentalmente"): return
	await frames(200)
	if not check(current_scene.scene_file_path == "res://nivel_03.tscn", "Completar lleva al nivel 03"): return
	print("CONTROL TESTS PASSED")
	quit()
