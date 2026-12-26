extends Node2D
## Túneles: agua electrificada, plataformas móviles y arañas que se frenan con la linterna.
const DISTANCIA := 47.0
const ESPERA_APAGON := 2.5
const ESPERA_BOMBEO := 4.0
const OSCURO := Color(0.17, 0.19, 0.27)
const CLARO := Color(0.95, 0.98, 1.0)
## En táctil la cámara baja más, para que los botones no tapen el canal hondo.
var piso_tactil: int = 720
@onready var jugador: CharacterBody2D = $Jugador
@onready var tablero: Node2D = $Tablero
@onready var aviso: Label = $HUD/Aviso
@onready var fondo_aviso: ColorRect = $HUD/FondoAviso
var completada: bool = false
var apagon: bool = false
var aviso_restante: float = 0.0
var control: int = -1

func _ready() -> void:
	var camera: Camera2D = jugador.get_node("Camera2D")
	camera.limit_left = 0
	camera.limit_right = 2400
	camera.limit_top = 190
	camera.limit_bottom = 660
	camera.reset_smoothing()
	jugador.vida_cambiada.connect(_vida)
	jugador.mensaje.connect(_mostrar_aviso.bind(2.5))
	$Sonido.ambiente()
	$Oscuridad.color = OSCURO
	_mostrar_aviso("Solo te queda la linterna. Buscá el tablero principal.", 5.0)

func _process(delta: float) -> void:
	aviso_restante = maxf(0.0, aviso_restante - delta)
	if completada:
		$Oscuridad.color = $Oscuridad.color.lerp(OSCURO if apagon else CLARO, minf(1.0, delta * 2.0))
		aviso.text = "Sin bomba no hay luz. Y la bomba está bajo el agua." if apagon else "¡Cable reparado! · Ahora sí, volvió la luz"
	elif aviso_restante <= 0.0:
		var cercano := _interruptor_cercano()
		if cercano != null:
			aviso.text = "E · Cortar la corriente (%d s)" % int(cercano.segundos)
		elif _cerca_tablero():
			aviso.text = "E · Conectar el tablero principal"
		else:
			aviso.text = ""
	fondo_aviso.visible = not aviso.text.is_empty()
	_actualizar_corte()
	_revisar_control()

func _actualizar_corte() -> void:
	var restante := 0.0
	var fraccion := 0.0
	for agua in $Aguas.get_children():
		if agua.corte > restante:
			restante = agua.corte
			fraccion = agua.corte / agua.duracion
	$HUD/Corte/Barra.size.x = 170.0 * fraccion
	$HUD/Corte/Barra.color = Color("#7fe0a8") if fraccion > 0.35 else Color("#ff8a55")
	$HUD/Corte/Texto.text = "Corriente cortada: %d s" % ceili(restante) if restante > 0.0 else ("Sin corriente" if completada else "Agua con corriente")

func _revisar_control() -> void:
	var puntos := $Controles.get_children()
	for i in range(control + 1, puntos.size()):
		if absf(jugador.global_position.x - puntos[i].position.x) < 22.0 and jugador.is_on_floor() and absf(jugador.global_position.y - 515.0) < 6.0:
			control = i
			puntos[i].activar()
			jugador.punto_inicio = Vector2(puntos[i].position.x, 515.0)
			$Sonido.efecto("fusible", -10.0)
			_mostrar_aviso("Punto de control %d de %d" % [i + 1, puntos.size()], 1.8)

func _interruptor_cercano() -> Node2D:
	for interruptor in $Interruptores.get_children():
		if jugador.global_position.distance_to(interruptor.global_position) <= DISTANCIA:
			return interruptor
	return null

func _cerca_tablero() -> bool:
	return jugador.global_position.distance_to(tablero.global_position) <= DISTANCIA

func interactuar() -> bool:
	if completada:
		return false
	var cercano := _interruptor_cercano()
	if cercano != null:
		cercano.accionar()
		$Sonido.efecto("rele", -3.0)
		_mostrar_aviso("¡Corriente cortada! Cruzá antes de que vuelva.", 2.0)
		return true
	if _cerca_tablero():
		_completar()
		return true
	return false

func _completar() -> void:
	completada = true
	tablero.get_node("Sprite2D").frame = 1
	tablero.get_node("Luz").color = Color(0.45, 1.0, 0.7)
	for agua in $Aguas.get_children():
		agua.apagada = true
	for robot in get_tree().get_nodes_in_group("robot"):
		robot.deshabilitar(true)
	$HUD/Objetivo.text = "ENERGÍA RESTABLECIDA"
	$HUD/Objetivo.modulate = Color(0.59, 0.95, 0.72)
	$Sonido.efecto("puerta", -3.0)
	# El tween pertenece al nivel: respeta la pausa y se cancela si se vuelve al menú.
	create_tween().tween_callback(_apagon).set_delay(ESPERA_APAGON)

func _apagon() -> void:
	apagon = true
	$HUD/Objetivo.text = "FALTA LA BOMBA"
	$HUD/Objetivo.modulate = Color(1.0, 0.67, 0.41)
	$Sonido.efecto("puerta", 0.0)
	create_tween().tween_callback(_ir_al_bombeo).set_delay(ESPERA_BOMBEO)

func _ir_al_bombeo() -> void:
	get_tree().change_scene_to_file("res://nivel_05.tscn")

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
