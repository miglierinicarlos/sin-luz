extends Node2D
## La calle: pelea final contra la Sobrecarga. Tres térmicas, una por vuelta.
## Al ganar, la camioneta de EPAC viene a buscar al protagonista.
const DISTANCIA := 47.0
const CENTRO := 450.0
const OSCURO := Color(0.42, 0.45, 0.58)
@onready var jugador: CharacterBody2D = $Jugador
@onready var jefe: Area2D = $Robots/Sobrecarga
@onready var aviso: Label = $HUD/Aviso
@onready var fondo_aviso: ColorRect = $HUD/FondoAviso
var completada: bool = false
var aviso_restante: float = 0.0
var en_balde: bool = false
var saliendo: bool = false

func _ready() -> void:
	var camera: Camera2D = jugador.get_node("Camera2D")
	camera.limit_left = 0
	camera.limit_right = 900
	camera.limit_top = 190
	camera.limit_bottom = 660
	camera.reset_smoothing()
	jugador.vida_cambiada.connect(_vida)
	jugador.mensaje.connect(_mostrar_aviso.bind(2.5))
	jefe.golpeado.connect(_golpe)
	jefe.recuperado.connect(_preparar)
	jefe.derrotado.connect(_completar, CONNECT_DEFERRED)
	$Sonido.ambiente()
	$Oscuridad.color = OSCURO
	$CallePrendida.modulate.a = 0.0
	_preparar()
	_golpe(jefe.restantes)
	_mostrar_aviso("¡El transformador no aguantó tanta luz y cobró vida!", 4.5)

func _process(delta: float) -> void:
	aviso_restante = maxf(0.0, aviso_restante - delta)
	if completada:
		aviso.text = "¡Volvió la luz en todo el barrio! Ahora sí." if aviso_restante > 0.0 else "E · Saltear"
		if en_balde:
			jugador.global_position = $Camioneta/Balde.global_position + Vector2(0, -16)
		elif jugador.guiado:
			var falta := CENTRO - jugador.position.x
			jugador.rumbo = signf(falta) if absf(falta) > 4.0 else 0.0
	elif aviso_restante <= 0.0:
		if jefe.vulnerable():
			aviso.text = "¡Está aturdido! Pegale con X"
		elif _termica_cercana() != null:
			aviso.text = "E · Bajar la térmica"
		else:
			aviso.text = ""
	fondo_aviso.visible = not aviso.text.is_empty()

## Deja lista una térmica distinta en cada vuelta.
func _preparar() -> void:
	var termicas := $Termicas.get_children()
	for i in range(termicas.size()):
		termicas[i].preparar(i == jefe.GOLPES - jefe.restantes)
	$HUD/Objetivo.text = "Bajá la térmica encendida"

func _termica_cercana() -> Node2D:
	for termica in $Termicas.get_children():
		if termica.lista and jugador.global_position.distance_to(termica.global_position) <= DISTANCIA:
			return termica
	return null

func interactuar() -> bool:
	var termica := _termica_cercana()
	if completada:
		_ir_al_paseo()
		return true
	if termica == null or jefe.estado == jefe.SUBE:
		return false
	termica.preparar(false)
	jefe.cortocircuito()
	$Sonido.efecto("puerta", -3.0)
	$HUD/Objetivo.text = "¡Pegale antes de que se recupere!"
	_mostrar_aviso("¡Cortocircuito! Está cayendo.", 1.2)
	return true

func _golpe(restantes: int) -> void:
	$HUD/Corte/Barra.size.x = 170.0 * restantes / jefe.GOLPES
	$HUD/Corte/Barra.color = [Color("#ff6a4a"), Color("#ff6a4a"), Color("#ffb03a"), Color("#5cd0ff")][restantes]

func _completar() -> void:
	completada = true
	aviso_restante = 3.0
	jugador.guiado = true
	jugador.set_process_unhandled_key_input(false)
	$HUD/Objetivo.text = "ENERGÍA RESTABLECIDA"
	$HUD/Objetivo.modulate = Color(0.59, 0.95, 0.72)
	$HUD/Entradas.text = "Y mañana, parcial"
	$Sonido.efecto("fusible", -2.0)
	# Los tweens pertenecen al nivel: respetan la pausa y se cancelan si se vuelve al menú.
	var tween := create_tween().set_parallel()
	tween.tween_property(jefe, "scale", Vector2.ZERO, 1.2)
	tween.tween_property(jefe.get_node("Luz"), "energy", 0.0, 1.2)
	tween.tween_property($CallePrendida, "modulate:a", 1.0, 2.0).set_delay(0.8)
	tween.tween_property($Oscuridad, "color", Color.WHITE, 2.0).set_delay(0.8)
	_escena_final()

func _escena_final() -> void:
	var camioneta: Node2D = $Camioneta
	var balde: Node2D = $Camioneta/Balde
	var t := create_tween()
	t.tween_interval(1.8)
	t.tween_callback(camioneta.show)
	t.tween_callback($Sonido.efecto.bind("bocina", -6.0))
	t.tween_property(camioneta, "position:x", CENTRO - balde.position.x, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_callback(_mirar_al_chofer)
	t.tween_callback(camioneta.decir.bind("Veo que arreglaste|el problema."))
	t.tween_interval(2.6)
	t.tween_callback(camioneta.decir.bind("¡Subí que te llevo!"))
	t.tween_property(balde, "position:y", 24.0, 1.0)
	t.tween_interval(0.9)
	t.tween_callback(_subir_al_balde)
	t.tween_interval(0.4)
	t.tween_callback(camioneta.decir.bind(""))
	t.tween_property(balde, "position:y", -72.0, 1.4).set_trans(Tween.TRANS_SINE)
	t.tween_callback($Sonido.efecto.bind("bocina", -8.0))
	t.tween_property(camioneta, "position:x", -260.0, 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(_ir_al_paseo)

func _mirar_al_chofer() -> void:
	jugador.mirando = -1.0
	jugador.sprite.flip_h = true
	jugador.apagar_linterna()

func _subir_al_balde() -> void:
	jugador.set_physics_process(false)
	jugador.sprite.frame = 0
	jugador.polvo.clear()
	jugador.queue_redraw()
	$Sonido.efecto("salto", -6.0)
	en_balde = true

func _ir_al_paseo() -> void:
	if saliendo:
		return
	saliendo = true
	get_tree().change_scene_to_file("res://paseo.tscn")

func _vida(v: int) -> void:
	for i in range(3):
		$HUD/Corazones.get_child(i).frame = 0 if i < v else 1

func _mostrar_aviso(mensaje: String, duracion: float) -> void:
	aviso.text = mensaje
	aviso_restante = duracion

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_M:
			AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		elif event.physical_keycode == KEY_E:
			interactuar()
