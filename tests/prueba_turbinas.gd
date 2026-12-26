extends SceneTree
## Un jugador automático recorre el nivel 3 con los controles y la física reales.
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
		quit(1)
	return ok

func ir_a(x: float) -> bool:
	var dir := signf(x - p.position.x)
	Input.action_press("ui_right" if dir > 0 else "ui_left")
	var ok := false
	for i in range(1500):
		await physics_frame
		if (x - p.position.x) * dir <= 0.0 and p.is_on_floor():
			ok = true
			break
		var saltar := p.is_on_wall()
		for hueco in [620.0, 680.0, 1050.0, 1250.0, 1300.0, 1925.0, 1975.0, 1985.0, 2115.0]:
			var d: float = (hueco - p.position.x) * dir
			if d > 0.0 and d < 14.0:
				saltar = true
		for r in get_nodes_in_group("robot"):
			if absf(r.position.x - p.position.x) < 40.0 and r.activo:
				p.golpear()
		for t in get_nodes_in_group("proyectil"):
			if absf(t.position.x - p.position.x) < 48.0:
				p.golpear()
		for z in get_nodes_in_group("descarga"):
			var dz: float = (z.position.x - p.position.x) * dir
			if z.habilitada and dz > 26.0 and dz < 42.0:
				saltar = true
		if saltar and p.is_on_floor():
			Input.action_press("ui_accept")
		else:
			Input.action_release("ui_accept")
	for a in ["ui_right", "ui_left", "ui_accept"]:
		Input.action_release(a)
	await frames(3)
	return ok

func recorrer(orden: Array) -> bool:
	change_scene_to_file("res://nivel_03.tscn")
	await frames(40)
	n = current_scene
	p = n.get_node("Jugador")
	for i in orden:
		var t: Node2D = n.get_node("Turbinas/T%d" % i)
		if not await ir_a(t.position.x) or not n.interactuar():
			print("  no llego a la turbina ", i, " desde ", p.position)
			return false
	print("  orden ", orden, " completada=", n.completada, " margen T1=%.1f T3=%.1f vida=%d" % [n.get_node("Turbinas/T1").restante, n.get_node("Turbinas/T3").restante, p.vida])
	return true

func test() -> void:
	for orden in [[1, 3, 2], [2, 1, 3], [2, 3, 1], [3, 1, 2], [3, 2, 1], [1, 2, 3]]:
		if not check(await recorrer(orden) and n.completada, "El orden %s completa el nivel" % str(orden)): return
		var minimo := INF
		for t in n.get_node("Turbinas").get_children():
			minimo = minf(minimo, t.restante)
		if not check(minimo > 3.0, "Sobran %.1f s" % minimo): return
	# Si se demora, la turbina se frena y el nivel no se completa.
	change_scene_to_file("res://nivel_03.tscn")
	await frames(40)
	var t1: Node2D = current_scene.get_node("Turbinas/T1")
	t1.arrancar()
	await frames(1510)
	if not check(not t1.girando() and not current_scene.completada, "Se frena a los 25 s"): return
	await recorrer([1, 2, 3])
	await frames(230)
	if not check(current_scene.scene_file_path == "res://final.tscn", "Completar lleva a la pantalla final"): return
	current_scene.get_node("Botones/Menu").pressed.emit()
	await frames(5)
	if not check(current_scene.scene_file_path == "res://menu.tscn", "El final vuelve al menu"): return
	print("TURBINE TESTS PASSED")
	quit()
