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

func tocar(dedo: int, nombre: String, pulsado: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = dedo
	e.position = root.get_node("Tactil").BOTONES[nombre][0]
	e.pressed = pulsado
	root.push_input(e, true)

func test() -> void:
	var tactil = root.get_node("Tactil")
	change_scene_to_file("res://nivel_01.tscn")
	await frames(50)
	var p: CharacterBody2D = current_scene.get_node("Jugador")
	if not check(not tactil.visible and current_scene.get_node("HUD/Controles").visible, "En la compu no aparecen"): return
	tocar(0, "derecha", true)
	tocar(0, "derecha", false)
	await frames(3)
	if not check(tactil.visible and not current_scene.get_node("HUD/Controles").visible, "Aparecen al primer toque"): return
	var x := p.position.x
	tocar(0, "derecha", true)
	await frames(10)
	if not check(p.position.x > x + 10, "Mantener la flecha camina"): return
	tocar(1, "saltar", true)
	await frames(4)
	if not check(p.velocity.y < 0 and p.velocity.x > 0, "Dos dedos: camina y salta"): return
	tocar(1, "saltar", false)
	var arrastre := InputEventScreenDrag.new()
	arrastre.index = 0
	arrastre.position = tactil.BOTONES["izquierda"][0]
	root.push_input(arrastre, true)
	await frames(3)
	if not check(p.velocity.x < 0, "Deslizar cambia de direccion"): return
	tocar(0, "izquierda", false)
	await frames(50)
	if not check(p.velocity.x == 0 and tactil.dedos.is_empty(), "Soltar frena"): return
	var luz: bool = p.get_node("Linterna").visible
	tocar(0, "linterna", true)
	tocar(0, "linterna", false)
	tocar(1, "golpear", true)
	await frames(3)
	if not check(p.get_node("Linterna").visible != luz and p.get_node("Herramienta").visible, "Linterna y golpe"): return
	tocar(1, "golpear", false)
	tocar(2, "derecha", true)
	tocar(0, "pausa", true)
	await frames(4)
	if not check(paused and not tactil.visible and not Input.is_action_pressed("ui_right"), "Pausa oculta y suelta todo"): return
	current_scene.get_node("Pausa").reanudar()
	await frames(3)
	if not check(tactil.visible and not paused, "Reanudar los muestra"): return
	change_scene_to_file("res://nivel_02.tscn")
	await frames(50)
	p = current_scene.get_node("Jugador")
	p.position = Vector2(430, 430)
	await frames(5)
	tocar(0, "usar", true)
	await frames(3)
	if not check(current_scene.reles[0].estado and p.get_node("Camera2D").limit_bottom == 650, "Usar enciende el rele A"): return
	tocar(0, "usar", false)
	change_scene_to_file("res://menu.tscn")
	await frames(5)
	if not check(not tactil.visible, "No aparecen en el menu"): return
	print("TOUCH TESTS PASSED")
	quit()
