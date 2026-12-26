extends SceneTree
## Un jugador automático completa el nivel 4 con los controles y la física reales.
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

func test() -> void:
	change_scene_to_file("res://nivel_04.tscn")
	await frames(40)
	n = current_scene
	p = n.jugador
	var m1: Node2D = n.get_node("Moviles/M1")
	var m2: Node2D = n.get_node("Moviles/M2")
	var columna: Node2D = n.get_node("Moviles/Columna")
	if not check(p.is_on_floor() and p.get_node("Linterna").visible, "Inicia con la linterna"): return
	await ir_a(470)
	await frames(30)
	if not check(p.vida == 2 and p.position.x < 100, "El agua con corriente quita un corazon"): return
	await ir_a(405)
	if not check(n.interactuar() and not n.get_node("Aguas/A").con_corriente(), "El interruptor corta la corriente"): return
	if not check(await ir_a(850) and p.vida == 2, "Cruza el canal a tiempo"): return
	print("  sobran %.1f s" % n.get_node("Aguas/A").corte)
	await frames(10)
	if not check(n.control == 0 and p.punto_inicio.x == 850, "Punto de control 1"): return
	# Volver: el segundo interruptor permite cruzar hacia la entrada.
	await esperar(func(): return n.get_node("Aguas/A").con_corriente())
	await ir_a(790)
	n.interactuar()
	if not check(await ir_a(400) and p.vida == 2, "Se puede volver por el canal"): return
	n.interactuar()
	await ir_a(885)
	# Plataformas moviles
	await esperar(func(): return m1.position.x < 976.0)
	await saltar_a(m1.position.x)
	var relativo := p.position.x - m1.position.x
	await frames(60)
	if not check(p.is_on_floor() and absf(p.position.x - m1.position.x - relativo) < 6.0, "La plataforma lleva al jugador"): return
	await esperar(func(): return m1.position.x > 1118.0)
	await saltar_a(1225)
	if not check(p.is_on_floor() and absf(p.position.x - 1230.0) < 45.0, "Llega a la isla"): return
	await esperar(func(): return m2.position.x < 1342.0)
	await saltar_a(m2.position.x)
	await esperar(func(): return m2.position.x > 1456.0)
	await saltar_a(1550)
	await frames(10)
	if not check(n.control == 1 and p.vida == 2, "Cruza la fosa y llega al punto de control 2"): return
	# Vuelta por las plataformas
	await ir_a(1534)
	await esperar(func(): return m2.position.x > 1456.0)
	await saltar_a(m2.position.x)
	await esperar(func(): return m2.position.x < 1342.0)
	if not check(await saltar_a(1235) and absf(p.position.x - 1230.0) < 45.0 and p.vida == 2, "Se puede volver por la fosa"): return
	await esperar(func(): return m2.position.x < 1342.0)
	await saltar_a(m2.position.x)
	await esperar(func(): return m2.position.x > 1456.0)
	await saltar_a(1550)
	# Arañas
	var arana: Node2D = n.get_node("Robots/Arana1")
	var x := arana.position.x
	await frames(30)
	if not check(arana.alumbrada and arana.position.x == x, "Alumbrada se frena"): return
	p.get_node("Linterna").hide()
	await frames(20)
	if not check(absf(arana.position.x - x) > 20.0, "A oscuras persigue"): return
	p.get_node("Linterna").show()
	if not check(await ir_a(1925) and not arana.activo and n.control == 2, "Pasa el nido y llega al punto de control 3"): return
	# Tramo final
	var antes: int = p.vida
	n.interactuar()
	await ir_a(2050)
	await frames(12)
	await ir_a(2165)
	await esperar(func(): return columna.position.y > 662.0)
	Input.action_press("ui_right")
	await frames(18)
	soltar()
	await esperar(func(): return columna.position.y < 583.0)
	if not check(await ir_a(2268) and p.vida == antes, "Cruza el canal hondo con la columna"): return
	print("  sobran %.1f s" % n.get_node("Aguas/B").corte)
	await esperar(func(): return n.get_node("Aguas/B").con_corriente())
	n.interactuar()
	if not check(await ir_a(1900) and p.vida == antes, "Se puede volver por el canal hondo"): return
	p.position = Vector2(2320, 515)
	await frames(5)
	if not check(n.interactuar() and n.completada and not n.get_node("Aguas/Fosa").con_corriente(), "El tablero completa el nivel"): return
	await frames(230)
	if not check(current_scene.scene_file_path == "res://final.tscn", "Completar lleva a la pantalla final"): return
	current_scene.get_node("Botones/Menu").pressed.emit()
	await frames(5)
	if not check(current_scene.scene_file_path == "res://menu.tscn", "El final vuelve al menu"): return
	print("TUNNEL TESTS PASSED")
	quit()
