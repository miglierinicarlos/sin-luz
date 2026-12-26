extends SceneTree
## Un jugador automático completa el nivel 5 con los controles y la física reales.
var n: Node
var p: CharacterBody2D

func _initialize() -> void:
	call_deferred("test")

func frames(c: int) -> void:
	for i in range(c):
		await physics_frame

func check(ok: bool, mensaje: String) -> bool:
	print("PASS " if ok else "FAIL ", mensaje)
	if not ok:
		print("  jugador en ", p.position, " vida ", p.vida, " aviso: ", n.aviso.text)
		quit(1)
	return ok

func soltar() -> void:
	for a in ["ui_right", "ui_left", "ui_accept"]:
		Input.action_release(a)

## Camina hasta x, saltando paredes y golpeando lo que tenga cerca.
func ir_a(x: float, limite: int = 900) -> bool:
	var dir := signf(x - p.position.x)
	Input.action_press("ui_right" if dir > 0 else "ui_left")
	var ok := false
	for i in range(limite):
		await physics_frame
		if (x - p.position.x) * dir <= 0.0:
			ok = true
			break
		for r in get_nodes_in_group("robot"):
			if r.activo and absf(r.global_position.x - p.position.x) < 42.0:
				p.golpear()
		if p.is_on_wall() and p.is_on_floor():
			Input.action_press("ui_accept")
		else:
			Input.action_release("ui_accept")
	soltar()
	await frames(2)
	return ok

func saltar_a(x: float) -> bool:
	var dir := signf(x - p.position.x)
	Input.action_press("ui_right" if dir > 0 else "ui_left")
	Input.action_press("ui_accept")
	await frames(3)
	Input.action_release("ui_accept")
	for i in range(80):
		await physics_frame
		if (x - p.position.x) * dir <= 0.0:
			soltar()
		if p.is_on_floor():
			break
	soltar()
	await frames(2)
	return p.is_on_floor()

func esperar(condicion: Callable) -> void:
	for i in range(700):
		await physics_frame
		if condicion.call():
			return

## Espera a que el Centinela choque y le pega por atras.
func pelear() -> bool:
	var c: Area2D = n.centinela
	var antes: int = c.restantes
	for i in range(1500):
		await physics_frame
		if c.restantes < antes:
			break
		# Positivo: el jugador esta detras del robot.
		var atras: float = (c.global_position.x - p.global_position.x) * c.direccion
		Input.action_release("ui_left")
		Input.action_release("ui_right")
		if c.estado == c.MAREADO:
			soltar()
			if atras > 8.0 and atras < 56.0 and p.mirando == c.direccion:
				p.golpear()
			elif atras < 38.0:
				Input.action_press("ui_right" if c.direccion < 0 else "ui_left")
			else:
				Input.action_press("ui_right" if c.direccion > 0 else "ui_left")
		elif c.estado == c.EMBESTIDA and atras < 0.0 and atras > -85.0:
			Input.action_press("ui_accept")
	soltar()
	# Alejarse para la proxima embestida.
	if c.activo:
		await ir_a(p.position.x + 130.0 * signf(2030.0 - p.position.x), 90)
	return c.restantes == antes - 1

func test() -> void:
	change_scene_to_file("res://nivel_05.tscn")
	await frames(40)
	n = current_scene
	p = n.jugador
	var m1: Node2D = n.get_node("Moviles/M1")
	var c: Area2D = n.centinela
	await ir_a(420)
	await frames(30)
	if not check(p.vida == 2 and p.position.x < 100, "El agua alta electrocuta"): return
	await ir_a(388)
	await saltar_a(525)
	await ir_a(560)
	await saltar_a(675)
	await ir_a(710)
	await saltar_a(825)
	if not check(p.vida == 2 and absf(p.position.y - 495.0) < 3.0, "Llega a la bomba 1 por arriba"): return
	if not check(n.interactuar() and not n.interactuar(), "La bomba 1 arranca una sola vez"): return
	await frames(120)
	if not check(n.nivel_agua > 560.0 and n.nivel_agua < 600.0, "El agua baja de a poco"): return
	await frames(140)
	# Volver a la entrada caminando por el fondo recien descubierto.
	if not check(await ir_a(300) and p.vida == 2, "Se puede volver a la entrada"): return
	if not check(await ir_a(1040) and p.vida == 2 and n.control == 0, "Pasa bajo el muro y toma el punto de control 1"): return
	if not check(await ir_a(1180), "Pasa la arana"): return
	var antes: int = p.vida
	await esperar(func(): return m1.position.x < 1269.0)
	await saltar_a(m1.position.x)
	await esperar(func(): return m1.position.x > 1396.0)
	await saltar_a(1510)
	if not check(p.vida == antes and absf(p.position.y - 550.0) < 3.0, "Llega a la bomba 2 en plataforma"): return
	if not check(n.interactuar(), "La bomba 2 arranca"): return
	await frames(260)
	if not check(await ir_a(1040) and p.vida == antes, "Se puede volver desde la bomba 2"): return
	await ir_a(1790)
	await frames(40)
	if not check(p.vida == antes and n.control == 1, "Se abre la sala del fondo, punto de control 2"): return
	# Centinela
	if not check(not n.interactuar() and n.get_node("Compuerta").position.y == 590.0, "La compuerta esta cerrada"): return
	c.set_physics_process(false)
	p.vida = 3
	p.position = Vector2(c.position.x + 45.0 * c.direccion, 625)
	p.mirando = -c.direccion
	await frames(5)
	p.golpear()
	if not check(c.restantes == 3 and c.activo, "De frente el blindaje aguanta"): return
	p.position = Vector2(1840, 625)
	c.position.x = 2100
	c.set_physics_process(true)
	for i in range(3):
		if not check(await pelear(), "Golpe %d por atras (vida %d)" % [i + 1, p.vida]): return
	if not check(not c.activo, "Centinela fuera de servicio"): return
	await frames(90)
	if not check(await ir_a(2300), "La compuerta se abre"): return
	if not check(n.interactuar(), "El tablero responde"): return
	await frames(240)
	if not check(n.completada and n.sectores == 4, "Vuelven los cuatro sectores"): return
	await ir_a(2355)
	if not check(n.interactuar(), "El ascensor arranca"): return
	await frames(215)
	if not check(current_scene.scene_file_path == "res://final.tscn", "El ascensor lleva al final"): return
	current_scene.get_node("Botones/Menu").pressed.emit()
	await frames(5)
	if not check(current_scene.scene_file_path == "res://menu.tscn", "El final vuelve al menu"): return
	print("PUMP TESTS PASSED")
	quit()
