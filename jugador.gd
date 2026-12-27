extends CharacterBody2D

signal vida_cambiada(vida_actual: int)
signal mensaje(texto: String)
const VIDA_MAX := 3
const INVULNERABILIDAD := 1.1
const ALCANCE := 43.0
var vida: int = VIDA_MAX
var invulnerable: float = 0.0
var espera_golpe: float = 0.0
var animacion_golpe: float = 0.0
var espera_paso: float = 0.0
var mirando: float = 1.0
## En las escenas guiadas camina solo hacia donde indica rumbo.
var guiado: bool = false
var rumbo: float = 0.0

const VELOCIDAD = 160.0
const SALTO = -335.0
const GRAVEDAD = 900.0
const COYOTE = 0.10
const BUFFER_SALTO = 0.12

@onready var sprite: Sprite2D = $Sprite2D
@onready var camara: Camera2D = $Camera2D
@onready var punto_inicio: Vector2 = global_position
var tiempo_coyote: float = 0.0
var tiempo_salto: float = 0.0
var tiempo_animacion: float = 0.0
var polvo: Array[Vector3] = []
var estaba_en_suelo: bool = false
var reloj_polvo: float = 0.0

func _physics_process(delta: float) -> void:
	invulnerable = maxf(0.0, invulnerable - delta)
	espera_golpe = maxf(0.0, espera_golpe - delta)
	animacion_golpe = maxf(0.0, animacion_golpe - delta)
	espera_paso = maxf(0.0, espera_paso - delta)
	sprite.modulate = Color(1, 0.52, 0.47) if invulnerable > 0.7 else Color.WHITE
	$Herramienta.visible = animacion_golpe > 0.0
	if is_on_floor():
		tiempo_coyote = COYOTE
	else:
		tiempo_coyote = maxf(0.0, tiempo_coyote - delta)
		velocity.y += GRAVEDAD * delta

	if Input.is_action_just_pressed("ui_accept") and not guiado:
		tiempo_salto = BUFFER_SALTO
	else:
		tiempo_salto = maxf(0.0, tiempo_salto - delta)

	if tiempo_coyote > 0.0 and tiempo_salto > 0.0:
		velocity.y = SALTO
		_sfx("salto", -6.0)
		tiempo_coyote = 0.0
		tiempo_salto = 0.0

	var direccion := rumbo if guiado else Input.get_axis("ui_left", "ui_right")
	velocity.x = direccion * VELOCIDAD
	move_and_slide()
	_animar(delta, direccion)
	_actualizar_polvo(delta, direccion)
	if is_on_floor() and direccion != 0.0 and absf(velocity.x) > 10.0 and espera_paso <= 0.0:
		_sfx("paso", -12.0)
		espera_paso = 0.28

	if global_position.y > 680.0 or global_position.x < -60.0 or global_position.x > 2460.0:
		_caer()

func _animar(delta: float, direccion: float) -> void:
	tiempo_animacion += delta
	if direccion != 0.0:
		mirando = signf(direccion)
		sprite.flip_h = direccion < 0.0
		$Linterna.rotation = PI if direccion < 0.0 else 0.0
	if animacion_golpe > 0.0:
		var pose := clampi(int((0.18 - animacion_golpe) * 18.0), 0, 2)
		sprite.frame = 12 + pose
		$Herramienta.position = Vector2(22 * mirando, -8 + pose * 5)
		$Herramienta.rotation = (float(pose) - 1.0) * 0.75 * mirando
	elif not is_on_floor():
		sprite.frame = 10 if velocity.y < 0 else 11
	elif direccion != 0.0:
		sprite.frame = 2 + int(tiempo_animacion * 13.0) % 8
	else:
		sprite.frame = int(tiempo_animacion * 2.0) % 2

func _actualizar_polvo(delta: float, direccion: float) -> void:
	reloj_polvo -= delta
	if is_on_floor() and (not estaba_en_suelo or (direccion != 0.0 and reloj_polvo <= 0.0)):
		var cantidad := 5 if not estaba_en_suelo else 2
		for i in range(cantidad):
			polvo.append(Vector3(global_position.x - direccion * 7.0 + i * 2.0 - cantidad, global_position.y + 13.0, 0.24 + i * 0.035))
		reloj_polvo = 0.14
	estaba_en_suelo = is_on_floor()
	for i in range(polvo.size() - 1, -1, -1):
		polvo[i].z -= delta
		polvo[i].y -= delta * 14.0
		if polvo[i].z <= 0.0:
			polvo.remove_at(i)
	queue_redraw()

func _draw() -> void:
	for p in polvo:
		var pos := to_local(Vector2(p.x, p.y)).round()
		draw_rect(Rect2(pos, Vector2(2, 2)), Color(0.74, 0.82, 0.78, clampf(p.z * 1.6, 0.0, 0.45)))

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R and is_on_floor():
			reaparecer()
		elif event.physical_keycode == KEY_F:
			$Linterna.visible = not $Linterna.visible
		elif event.physical_keycode == KEY_X:
			golpear()

func apagar_linterna() -> void:
	$Linterna.hide()

func _sfx(nombre: String, volumen: float = 0.0) -> void:
	var audio := get_tree().get_first_node_in_group("audio")
	if audio:
		audio.efecto(nombre, volumen)

func golpear() -> int:
	if espera_golpe > 0.0:
		return 0
	espera_golpe = 0.40
	animacion_golpe = 0.18
	$Herramienta.position = Vector2(22 * mirando, -3)
	$Herramienta.flip_h = mirando < 0.0
	$Herramienta.rotation = -0.75 * mirando
	$Herramienta.show()
	_sfx("golpe", -4.0)
	var golpes: int = 0
	for robot in get_tree().get_nodes_in_group("robot"):
		var d: Vector2 = robot.global_position - global_position
		if d.x * mirando >= -4.0 and d.x * mirando <= ALCANCE + robot.alcance_extra and absf(d.y) < 27.0:
			if robot.deshabilitar():
				golpes += 1
	for tuerca in get_tree().get_nodes_in_group("proyectil"):
		var d: Vector2 = tuerca.global_position - global_position
		if d.x * mirando >= -4.0 and d.x * mirando <= ALCANCE + 8.0 and absf(d.y) < 27.0:
			tuerca.queue_free()
	if golpes > 0:
		mensaje.emit("Robot desactivado")
	return golpes

func recibir_dano(_origen_x: float = 0.0) -> bool:
	if invulnerable > 0.0:
		return false
	vida -= 1
	invulnerable = INVULNERABILIDAD
	vida_cambiada.emit(vida)
	_sfx("dano", -3.0)
	if vida <= 0:
		_contar_caida()
		_derrota()
	else:
		mensaje.emit("¡Cuidado! Perdiste un corazón.")
	return true

## Agua con corriente: duele aunque haya protección, y devuelve al último punto de control.
func electrocutar() -> void:
	_caer("¡Electrocutado! El agua tiene corriente.")

func _caer(texto: String = "Caíste: un corazón menos y de vuelta al inicio.") -> void:
	_contar_caida()
	# La caída cuesta un corazón aunque esté activa la protección temporal.
	vida -= 1
	vida_cambiada.emit(vida)
	_sfx("dano", -4.0)
	if vida <= 0:
		_derrota()
	else:
		reaparecer()
		invulnerable = INVULNERABILIDAD
		mensaje.emit(texto)

func _contar_caida() -> void:
	get_node("/root/Partida").caidas += 1

func _derrota() -> void:
	vida = VIDA_MAX
	vida_cambiada.emit(vida)
	reaparecer()
	invulnerable = INVULNERABILIDAD
	mensaje.emit("Volvés a empezar con tres corazones.")

func reaparecer() -> void:
	polvo.clear()
	global_position = punto_inicio
	velocity = Vector2.ZERO
	tiempo_salto = 0.0
	tiempo_coyote = 0.0
	animacion_golpe = 0.0
	espera_golpe = 0.0
	reset_physics_interpolation()
	camara.reset_smoothing()
	camara.force_update_scroll()
