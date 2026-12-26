extends SceneTree
var p: CharacterBody2D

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

func poner(x: float, y: float = 515.0) -> void:
	p.position = Vector2(x, y)
	p.velocity = Vector2.ZERO
	p.vida = 3
	p.invulnerable = 0.0

func test() -> void:
	change_scene_to_file("res://nivel_02.tscn")
	await frames(40)
	p = current_scene.get_node("Jugador")
	var dron = current_scene.get_node("Robots/Robot01")
	var rapido = current_scene.get_node("Robots/Robot02")
	var lanzador = current_scene.get_node("Robots/Robot03")
	# Correcaminos: patrulla de punta a punta sin trabarse.
	var x_min := INF
	var x_max := -INF
	for i in range(600):
		await physics_frame
		x_min = minf(x_min, rapido.position.x)
		x_max = maxf(x_max, rapido.position.x)
	if not check(x_max - x_min > rapido.amplitud, "Correcaminos patrulla su zona"): return
	# Correcaminos: avisa y despues supera la velocidad del jugador.
	poner(rapido.position.x - 120.0)
	await frames(3)
	if not check(rapido.aviso > 0.0, "Correcaminos avisa antes de embestir"): return
	var maxima := 0.0
	for i in range(60):
		var antes: float = rapido.position.x
		await physics_frame
		maxima = maxf(maxima, absf(rapido.position.x - antes) * 60.0)
	if not check(maxima > p.VELOCIDAD, "Correcaminos embiste mas rapido que el jugador"): return
	# Lanzador: tira, dana, y la tuerca se puede romper.
	poner(1650.0)
	var tuerca: Node = null
	for i in range(200):
		await physics_frame
		tuerca = get_first_node_in_group("proyectil")
		if tuerca != null:
			break
	if not check(tuerca != null, "Lanzador tira una tuerca"): return
	await frames(60)
	if not check(p.vida == 2, "La tuerca quita un corazon"): return
	poner(1650.0)
	p.mirando = 1.0
	var rota := false
	for i in range(300):
		await physics_frame
		tuerca = get_first_node_in_group("proyectil")
		if tuerca != null and tuerca.position.x - p.position.x < 40.0:
			p.golpear()
			await frames(2)
			rota = not is_instance_valid(tuerca)
			break
	if not check(rota and p.vida == 3, "La llave rompe la tuerca"): return
	# Dron: hay momentos para pasar por abajo y momentos para pegarle.
	poner(100.0)
	var alto := INF
	var bajo := -INF
	for i in range(200):
		await physics_frame
		alto = minf(alto, dron.position.y)
		bajo = maxf(bajo, dron.position.y)
	if not check(alto + 12.0 < 501.0 and bajo + 12.0 > 501.0, "El dron sube y baja"): return
	for r in [dron, rapido, lanzador]:
		for i in range(300):
			if r.position.y > 490.0:
				break
			await physics_frame
		poner(r.position.x - 30.0)
		p.mirando = 1.0
		p.espera_golpe = 0.0
		if not check(p.golpear() == 1 and not r.activo, "%s se desactiva con la llave" % r.name): return
	print("ENEMY TESTS PASSED")
	quit()
