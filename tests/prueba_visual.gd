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

func test() -> void:
	change_scene_to_file("res://nivel_01.tscn")
	await frames(55)
	var nivel = current_scene
	var p = nivel.get_node("Jugador")
	var sprite: Sprite2D = p.get_node("Sprite2D")
	var decor = nivel.get_node("Decoracion")
	if not check(sprite.hframes == 15 and sprite.texture.get_width() == 480, "Hoja original de 15 poses"): return
	if not check(sprite.frame in [0,1], "Animacion quieta"): return
	Input.action_press("ui_right")
	await frames(8)
	if not check(sprite.frame >= 2 and sprite.frame <= 9, "Animacion caminar"): return
	Input.action_release("ui_right")
	Input.action_press("ui_accept")
	await frames(2)
	Input.action_release("ui_accept")
	if not check(sprite.frame == 10, "Animacion salto ascendente"): return
	await frames(25)
	if not check(sprite.frame == 11, "Animacion caida"): return
	await frames(30)
	p.golpear()
	await frames(2)
	if not check(sprite.frame >= 12 and sprite.frame <= 14 and p.get_node("Herramienta").visible, "Animacion de ataque"): return
	await frames(16)
	if not check(not p.get_node("Herramienta").visible, "Herramienta vuelve a ocultarse"): return
	p.position = Vector2(1060, 465)
	await frames(70)
	var fondo: Sprite2D = decor.get_node("FondoProfundo")
	var desplazamiento: float = fondo.position.x
	if not check(desplazamiento > 0 and desplazamiento < 700, "Parallax con desplazamiento parcial"): return
	var tiempo: float = decor.tiempo
	paused = true
	await frames(8)
	if not check(decor.tiempo == tiempo, "Particulas respetan pausa"): return
	paused = false
	if not check(nivel.get_node("Transicion").get_child_count() == 0, "Fundido termina y libera overlay"): return
	change_scene_to_file("res://nivel_02.tscn")
	await frames(50)
	if not check(current_scene.get_node("Decoracion").sala_control, "Segundo nivel con ambientacion propia"): return
	var sonido := load("res://assets/audio/ventilacion.wav") as AudioStreamWAV
	if not check(sonido != null and sonido.get_length() >= 5.9, "Ventilacion original importada"): return
	var musica := load("res://assets/audio/musica.wav") as AudioStreamWAV
	if not check(musica != null and musica.get_length() >= 31.9, "Musica original importada"): return
	var musica_fondo = root.get_node("Musica")
	for caso in [["menu", "TRANQUILA"], ["intro", "TRANQUILA"], ["nivel_01", "TRANQUILA"], ["nivel_02", "TRANQUILA"], ["nivel_03", "CUARTETO"], ["nivel_04", "INDUSTRIAL"], ["nivel_05", "INDUSTRIAL"], ["nivel_06", "INDUSTRIAL"], ["paseo", "CUARTETO"], ["final", "CUARTETO"], ["menu", "TRANQUILA"]]:
		change_scene_to_file("res://%s.tscn" % caso[0])
		await frames(5)
		var esperada: String = {"TRANQUILA": musica_fondo.TRANQUILA, "CUARTETO": musica_fondo.CUARTETO, "INDUSTRIAL": musica_fondo.INDUSTRIAL}[caso[1]]
		if not check(musica_fondo.pista == esperada and load(esperada) is AudioStreamWAV, "Musica de %s: %s" % caso): return
	# Cada pintada aparece con la linterna y se borra sin ella.
	for i in [1, 4]:
		change_scene_to_file("res://nivel_0%d.tscn" % i)
		await frames(20)
		var jugador = current_scene.get_node("Jugador")
		jugador.set_physics_process(false)
		for nombre in ["Pintada1", "Pintada2"]:
			var pintada = current_scene.get_node(nombre)
			jugador.position = Vector2(pintada.position.x - 80.0, 515.0)
			jugador.mirando = 1.0
			jugador.get_node("Linterna").show()
			await frames(2)
			var con_luz: bool = pintada.alumbrada()
			jugador.get_node("Linterna").hide()
			if not check(con_luz and not pintada.alumbrada(), "Nivel %d: %s depende de la linterna" % [i, nombre]): return
	print("VISUAL TESTS PASSED")
	quit()
