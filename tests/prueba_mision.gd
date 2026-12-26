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

func jump_right(n: int) -> void:
	Input.action_press("ui_right")
	Input.action_press("ui_accept")
	await frames(2)
	Input.action_release("ui_accept")
	await frames(n - 2)
	Input.action_release("ui_right")
	await frames(15)

func test() -> void:
	var nivel = load("res://nivel_01.tscn").instantiate()
	root.add_child(nivel)
	var jugador: CharacterBody2D = nivel.get_node("Jugador")
	await frames(60)
	if not check(nivel.fusibles.size() == 0 and not nivel.completada, "Mision inicia sin fusibles"): return
	if not check(nivel.get_node("Oscuridad").color.r < 0.4 and jugador.get_node("Linterna").visible, "Oscuridad y linterna activas"): return
	jugador.position = Vector2(2300, 515)
	await frames(5)
	if not check(not nivel.intentar_activar() and not nivel.completada, "Generador rechaza activacion sin fusibles"): return
	jugador.position = Vector2(150, 515)
	jugador.velocity = Vector2.ZERO
	await frames(5)
	await jump_right(56)
	if not check(nivel.fusibles.size() == 1 and nivel.get_node("Fusibles/Fusible01").tomado, "Fusible 1 recogido saltando"): return
	nivel._recuperar(1)
	if not check(nivel.fusibles.size() == 1, "No se cuenta dos veces el mismo fusible"): return
	jugador.position = Vector2(908, 475)
	jugador.velocity = Vector2.ZERO
	await frames(5)
	await jump_right(42)
	if not check(nivel.fusibles.size() == 2 and nivel.get_node("Fusibles/Fusible02").tomado, "Fusible 2 recogido saltando"): return
	jugador.position = Vector2(727, 650)
	jugador.velocity = Vector2.ZERO
	await frames(100)
	if not check(abs(jugador.position.x - 100.0) < 1 and nivel.fusibles.size() == 2, "Reaparicion conserva fusibles"): return
	jugador.position = Vector2(1698, 475)
	jugador.velocity = Vector2.ZERO
	await frames(5)
	await jump_right(42)
	if not check(nivel.fusibles.size() == 3 and nivel.get_node("HUD/Contador").text == "3 / 3", "Fusible 3 y contador"): return
	if not check(not nivel.intentar_activar(), "No se activa a distancia"): return
	jugador.position = Vector2(2300, 515)
	await frames(5)
	var evento := InputEventKey.new()
	evento.physical_keycode = KEY_E
	evento.pressed = true
	Input.parse_input_event(evento)
	await frames(10)
	if not check(nivel.completada and nivel.get_node("Generador/Sprite2D").frame == 1, "Tecla E activa generador"): return
	if not check(nivel.lamparas_encendidas == 1 and nivel.get_node("Lamparas").has_node("Luz08"), "Primera lampara encendida junto al generador"): return
	await frames(205)
	if not check(nivel.get_node("Oscuridad").color.r > 0.85 and not nivel.get_node("LucesEmergencia").visible and not jugador.get_node("Linterna").visible, "Luz restaurada y emergencia apagada"): return
	if not check(nivel.lamparas_encendidas == 8 and nivel.get_node("Lamparas").get_child_count() == 16, "Ocho lamparas y ocho tubos visibles"): return
	for i in range(1, 9):
		var luz: PointLight2D = nivel.get_node("Lamparas/Luz%02d" % i)
		var tubo: ColorRect = nivel.get_node("Lamparas/Tubo%02d" % i)
		if not check(absf(luz.energy - 1.1) < 0.01 and tubo.modulate.a > 0.99, "Lampara %d encendida" % i): return
	if not check(not nivel.intentar_activar() and nivel.lamparas_encendidas == 8, "Mision no se repite accidentalmente"): return
	print("MISSION TESTS PASSED")
	quit()
