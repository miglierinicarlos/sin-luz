extends SceneTree

func _initialize() -> void:
	call_deferred("test")

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame

func check(ok: bool, message: String) -> bool:
	print("PASS " if ok else "FAIL ", message)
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

func test() -> void:
	var level = load("res://nivel_01.tscn").instantiate()
	root.add_child(level)
	var p: CharacterBody2D = level.get_node("Jugador")
	await frames(60)
	if not check(p.is_on_floor() and abs(p.position.y - 515.0) < 1.0, "Spawn and floor " + str(p.position)): return
	p.position.x = 150
	await jump_right(36)
	await frames(18)
	if not check(p.is_on_floor() and abs(p.position.y - 475.0) < 1.0, "Platform 1 " + str(p.position)): return
	p.position = Vector2(330, 475)
	await frames(5)
	await jump_right(37)
	await frames(18)
	if not check(p.is_on_floor() and abs(p.position.y - 430.0) < 1.0, "Platform 2 " + str(p.position)): return
	p.position = Vector2(660, 515)
	await frames(5)
	await jump_right(48)
	await frames(10)
	if not check(p.is_on_floor() and p.position.x > 755 and abs(p.position.y - 515.0) < 1.0, "Gap 1 " + str(p.position)): return
	p.position = Vector2(1410, 515)
	await frames(5)
	await jump_right(47)
	await frames(10)
	if not check(p.is_on_floor() and p.position.x > 1510 and abs(p.position.y - 515.0) < 1.0, "Gap 2 " + str(p.position)): return
	await frames(50)
	var camera: Camera2D = p.get_node("Camera2D")
	if not check(camera.get_screen_center_position().x > 1000, "Camera follows " + str(camera.get_screen_center_position())): return
	p.position = Vector2(727, 600)
	p.velocity = Vector2.ZERO
	await frames(100)
	if not check(abs(p.position.x - 100.0) < 1 and p.is_on_floor(), "Fall and respawn " + str(p.position)): return
	p.position = Vector2(20, 515)
	p.velocity = Vector2.ZERO
	Input.action_press("ui_left")
	await frames(60)
	Input.action_release("ui_left")
	if not check(p.position.x > 8 and p.position.x < 11 and p.is_on_floor(), "Pared izquierda " + str(p.position)): return
	level.get_node("Puerta").abrir()
	await frames(2)
	p.position = Vector2(2380, 515)
	p.velocity = Vector2.ZERO
	Input.action_press("ui_right")
	await frames(60)
	Input.action_release("ui_right")
	if not check(p.position.x > 2388 and p.position.x < 2392 and p.is_on_floor(), "Pared derecha " + str(p.position)): return
	print("ALL TESTS PASSED")
	quit()
