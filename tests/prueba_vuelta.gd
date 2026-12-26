extends SceneTree
## Desde cualquier punto del piso se tiene que poder volver caminando y saltando al inicio.
const HUECOS := {1: [700.0, 755.0, 1450.0, 1510.0], 2: [620.0, 675.0, 1300.0, 1360.0], 3: [620.0, 680.0, 1240.0, 1300.0, 1925.0, 1985.0]}
const SALIDAS := {1: [400.0, 640.0, 1040.0, 1420.0, 1800.0, 2050.0, 2340.0], 2: [640.0, 560.0, 700.0, 1000.0, 1095.0, 1280.0, 1640.0, 1905.0], 3: [600.0, 900.0, 1150.0, 1400.0, 1900.0, 2215.0, 2385.0]}

func _initialize() -> void:
	call_deferred("test")

func frames(c: int) -> void:
	for i in range(c):
		await physics_frame

func volver(p: CharacterBody2D, huecos: Array) -> bool:
	Input.action_press("ui_left")
	var ok := false
	for i in range(1500):
		await physics_frame
		p.vida = 3
		if p.position.x <= 110.0:
			ok = true
			break
		var saltar := p.is_on_wall()
		for h in huecos:
			if p.position.x - h > 0.0 and p.position.x - h < 14.0:
				saltar = true
		if saltar and p.is_on_floor():
			Input.action_press("ui_accept")
		else:
			Input.action_release("ui_accept")
	Input.action_release("ui_left")
	Input.action_release("ui_accept")
	return ok

func test() -> void:
	var fallas := 0
	for nivel in [1, 2, 3]:
		for x in SALIDAS[nivel]:
			change_scene_to_file("res://nivel_0%d.tscn" % nivel)
			await frames(5)
			var p: CharacterBody2D = current_scene.get_node("Jugador")
			for r in get_nodes_in_group("robot"):
				r.deshabilitar()
			p.position = Vector2(x, 515)
			await frames(5)
			var ok := await volver(p, HUECOS[nivel])
			if not ok:
				fallas += 1
			print("PASS " if ok else "FAIL ", "Nivel %d: volver desde x=%d" % [nivel, x], "" if ok else " (trabado en %s)" % p.position)
	if fallas == 0:
		print("RETURN TESTS PASSED")
	quit(mini(fallas, 1))
