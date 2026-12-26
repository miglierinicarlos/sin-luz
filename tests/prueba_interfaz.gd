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

func escape() -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = KEY_ESCAPE
	evento.keycode = KEY_ESCAPE
	evento.pressed = true
	Input.parse_input_event(evento)
	var salida := InputEventKey.new()
	salida.physical_keycode = KEY_ESCAPE
	salida.keycode = KEY_ESCAPE
	salida.pressed = false
	Input.parse_input_event(salida)

func test() -> void:
	change_scene_to_file("res://menu.tscn")
	await frames(5)
	var menu = current_scene
	if not check(menu.scene_file_path == "res://menu.tscn" and not paused, "Menu principal inicia sin pausa"): return
	menu.get_node("Botones/Configurar").pressed.emit()
	await frames(2)
	if not check(menu.get_node("AjustesPanel").visible, "Configuracion abre desde menu"): return
	menu.get_node("AjustesPanel/Panel/Master").value = 50
	menu.get_node("AjustesPanel/Panel/Efectos").value = 35
	menu.get_node("AjustesPanel/Panel/Ambiente").value = 20
	menu.get_node("AjustesPanel/Panel/Musica").value = 40
	await frames(2)
	var conf = root.get_node("Ajustes")
	if not check(conf.volumenes["Master"] == 50 and absf(AudioServer.get_bus_volume_db(0) - linear_to_db(0.5)) < 0.01, "Volumen general aplicado"): return
	if not check(conf.volumenes["Efectos"] == 35 and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Efectos")) - linear_to_db(0.35)) < 0.01, "Efectos tienen bus separado"): return
	if not check(conf.volumenes["Ambiente"] == 20 and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambiente")) - linear_to_db(0.2)) < 0.01, "Ambiente tiene bus separado"): return
	if not check(conf.volumenes["Musica"] == 40 and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musica")) - linear_to_db(0.4)) < 0.01, "Musica tiene bus separado"): return
	escape()
	await frames(2)
	if not check(not menu.get_node("AjustesPanel").visible and menu.get_node("Botones").visible, "Escape cierra configuracion"): return
	menu.get_node("Botones/Jugar").pressed.emit()
	await frames(5)
	if not check(current_scene.scene_file_path == "res://intro.tscn", "Nueva partida muestra la intro"): return
	for i in range(current_scene.CUADROS.size()):
		current_scene.avanzar()
		if not check(current_scene.cuadro == i, "Primer toque completa el texto %d" % (i + 1)): return
		current_scene.avanzar()
	await frames(65)
	if not check(current_scene.scene_file_path == "res://nivel_01.tscn", "Al terminar la intro arranca el nivel 01"): return
	change_scene_to_file("res://intro.tscn")
	await frames(5)
	escape()
	await frames(65)
	if not check(current_scene.scene_file_path == "res://nivel_01.tscn", "Escape saltea la intro"): return
	var nivel = current_scene
	var p: CharacterBody2D = nivel.get_node("Jugador")
	escape()
	await frames(3)
	if not check(paused and nivel.get_node("Pausa/Overlay").visible, "Escape pausa el juego"): return
	var antes := p.position
	Input.action_press("ui_right")
	await frames(20)
	Input.action_release("ui_right")
	if not check(p.position == antes, "Fisica congelada durante pausa"): return
	nivel.get_node("Pausa/Overlay/Panel/Botones/Configurar").pressed.emit()
	await frames(2)
	if not check(nivel.get_node("Pausa/Overlay/AjustesPanel").visible and paused, "Ajustes disponibles durante pausa"): return
	nivel.get_node("Pausa/Overlay/AjustesPanel/Panel/Efectos").value = 65
	await frames(2)
	if not check(conf.volumenes["Efectos"] == 65, "Volumen cambia durante pausa"): return
	escape()
	await frames(2)
	if not check(paused and not nivel.get_node("Pausa/Overlay/AjustesPanel").visible, "Escape vuelve a pausa"): return
	escape()
	await frames(3)
	if not check(not paused and not nivel.get_node("Pausa/Overlay").visible, "Escape reanuda"): return
	escape()
	await frames(2)
	nivel.get_node("Pausa/Overlay/Panel/Botones/Menu").pressed.emit()
	await frames(2)
	if not check(nivel.get_node("Pausa/Overlay/Confirmacion").visible, "Volver al menu requiere confirmacion"): return
	nivel.get_node("Pausa/Overlay/Confirmacion/Cancelar").pressed.emit()
	await frames(2)
	if not check(paused and not nivel.get_node("Pausa/Overlay/Confirmacion").visible, "Cancelar conserva partida"): return
	nivel.get_node("Pausa/Overlay/Panel/Botones/Menu").pressed.emit()
	nivel.get_node("Pausa/Overlay/Confirmacion/Salir").pressed.emit()
	await frames(8)
	if not check(current_scene.scene_file_path == "res://menu.tscn" and not paused, "Confirmar vuelve al menu sin pausa"): return
	if not check(conf.volumenes["Efectos"] == 65, "Volumen persiste entre escenas"): return
	print("UI TESTS PASSED")
	quit()
