extends SceneTree
## Un jugador automático le gana a la Sobrecarga con los controles y la física reales.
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

## Juega como una persona: esquiva rayos y chispas mientras va hacia x.
func esquivar_hasta(x: float, listo: Callable, limite: int = 1500) -> bool:
	for i in range(limite):
		await physics_frame
		if listo.call():
			soltar()
			return true
		var dir := signf(x - p.position.x) if absf(x - p.position.x) > 6.0 else 0.0
		var saltar := false
		for a in n.get_node("Ataques").get_children():
			var d: float = a.position.x - p.position.x
			if a.is_in_group("proyectil"):
				if absf(d) < 46.0 and d * a.velocidad < 0.0 and p.position.y > 505.0:
					saltar = true
			elif absf(d) < 28.0:
				dir = -signf(d) if d != 0.0 else (1.0 if p.position.x < 450.0 else -1.0)
			elif absf(d) < 50.0 and d * dir > 0.0:
				dir = 0.0
		mover(dir, saltar)
	soltar()
	return false

func mover(dir: float, saltar: bool) -> void:
	for par in [["ui_right", dir > 0.0], ["ui_left", dir < 0.0], ["ui_accept", saltar]]:
		if par[1] and not Input.is_action_pressed(par[0]):
			Input.action_press(par[0])
		elif not par[1]:
			Input.action_release(par[0])

func test() -> void:
	var partida = root.get_node("Partida")
	partida.nueva()
	change_scene_to_file("res://nivel_06.tscn")
	await frames(20)
	n = current_scene
	p = n.jugador
	var jefe: Area2D = n.jefe
	if not check(partida.nivel == 6, "Recuerda el nivel 6"): return
	if not check(not jefe.deshabilitar() and jefe.restantes == 3, "Flotando no se lo puede lastimar"): return
	# Un rayo avisa antes de lastimar.
	for i in range(400):
		await physics_frame
		if n.get_node("Ataques").get_child_count() > 0:
			break
	await frames(40)
	if not check(p.vida == 3, "El rayo avisa antes de caer"): return
	await frames(30)
	if not check(p.vida == 2, "El rayo quita un corazon"): return
	p.vida = 3
	for vuelta in range(3):
		var t: Node2D = n.get_node("Termicas").get_child(vuelta)
		if not check(t.lista, "Termica %d lista" % (vuelta + 1)): return
		var alto: bool = t.position.y < 480.0
		var cerca := func(): return absf(p.position.x - t.position.x) < 30.0 and p.is_on_floor() and n.get_node("Ataques").get_child_count() == 0
		if not check(await esquivar_hasta(t.position.x, cerca), "Llega a la termica %d (vida %d)" % [vuelta + 1, p.vida]): return
		if alto:
			Input.action_press("ui_accept")
			await frames(3)
			Input.action_release("ui_accept")
			for i in range(60):
				await physics_frame
				if p.is_on_floor():
					break
			if not check(absf(p.position.y - 465.0) < 3.0, "Sube al balcon de un salto"): return
		if not check(n.interactuar(), "La termica lo hace caer"): return
		var lado := signf(p.position.x - jefe.position.x)
		var a_tiro := func(): return jefe.vulnerable() and absf(p.position.x - jefe.position.x) < 50.0 and p.position.y > 500.0
		if not check(await esquivar_hasta(jefe.position.x + 25.0 * lado, a_tiro, 380), "Llega antes de que se recupere (quedan %.1f s)" % jefe.reloj): return
		p.golpear()
		if not check(jefe.restantes == 2 - vuelta, "Golpe %d (vida %d)" % [vuelta + 1, p.vida]): return
		await esperar(func(): return not jefe.activo or jefe.estado == jefe.FLOTA)
	await frames(5)
	if not check(n.completada and not jefe.activo, "Sobrecarga derrotada"): return
	partida.tiempo = 872.0
	partida.caidas = 9
	await esperar(func(): return n.en_balde)
	if not check(n.en_balde and absf(p.position.x - 450.0) < 6.0 and not p.is_physics_processing(), "Camina al centro y se sube al balde"): return
	for i in range(500):
		await physics_frame
		if current_scene != n:
			break
	await frames(5)
	if not check(current_scene.scene_file_path == "res://paseo.tscn", "La camioneta sale de paseo"): return
	var paseo = current_scene
	await esperar(func(): return paseo.luces[0] >= 1.0)
	if not check(paseo.luces[0] == 1.0 and paseo.luces[1] == 0.0, "La luz vuelve de a un lugar"): return
	await esperar(func(): return paseo.luces[1] >= 1.0)
	if not check(paseo.balde.position.y > -40.0, "Baja el balde para pasar por el Arco"): return
	await esperar(func(): return paseo.luces[2] >= 1.0)
	await esperar(func(): return paseo.a_pie)
	if not check(paseo.dichos == 3 and paseo.a_pie, "Se baja en la plaza"): return
	await esperar(func(): return current_scene != paseo)
	await frames(5)
	if not check(current_scene.scene_file_path == "res://final.tscn", "Lleva a la pantalla final"): return
	if not check(current_scene.get_node("Subtitulo").text.begins_with("Arreglaste la luz en 14:32, con 9 caídas."), "El final muestra tiempo y caidas"): return
	if not check(partida.mejor == 872.0 and not partida.hay_partida(), "Guarda el mejor tiempo"): return
	# La escena del final se puede saltear.
	change_scene_to_file("res://nivel_06.tscn")
	await frames(10)
	n = current_scene
	n.jefe.restantes = 1
	n.jefe.estado = n.jefe.ATURDIDO
	n.jefe.deshabilitar()
	await frames(5)
	n.interactuar()
	await frames(5)
	if not check(current_scene.scene_file_path == "res://paseo.tscn", "Con E se saltea la despedida"): return
	current_scene.get_node("Saltear").pressed.emit()
	await frames(5)
	if not check(current_scene.scene_file_path == "res://final.tscn", "El boton saltea el paseo"): return
	# Partida guardada, en un archivo aparte del real.
	partida.ruta = "user://prueba_partida.cfg"
	partida.en_disco = true
	partida.nivel = 3
	partida.caidas = 4
	partida.guardar()
	partida.nivel = 0
	partida.caidas = 0
	partida.cargar()
	partida.en_disco = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(partida.ruta))
	if not check(partida.nivel == 3 and partida.caidas == 4, "Guarda y carga la partida"): return
	change_scene_to_file("res://menu.tscn")
	await frames(5)
	if not check(current_scene.get_node("Botones/Continuar").visible, "El menu ofrece continuar"): return
	current_scene.get_node("Botones/Continuar").pressed.emit()
	await frames(5)
	if not check(current_scene.scene_file_path == "res://nivel_03.tscn" and partida.caidas == 4, "Continuar abre el nivel guardado"): return
	print("OVERLOAD TESTS PASSED")
	quit()
