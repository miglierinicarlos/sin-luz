extends Node2D
## Tres turbinas que se frenan solas: hay que tenerlas girando a la vez.
## Todas duran lo mismo y sirve cualquier orden: el desafío es no demorarse.
const DISTANCIA_TURBINA := 47.0
const ESPERA_APAGON := 3.0
const ESPERA_TUNEL := 3.5
const OSCURO := Color(0.50, 0.50, 0.62)
const CLARO := Color(1.0, 0.98, 0.93)
@onready var jugador: CharacterBody2D = $Jugador
@onready var aviso: Label = $HUD/Aviso
@onready var fondo_aviso: ColorRect = $HUD/FondoAviso
var completada: bool = false
var aviso_restante: float = 0.0
var apagon: bool = false

func _ready() -> void:
	var camera: Camera2D = jugador.get_node("Camera2D")
	camera.limit_left = 0
	camera.limit_right = 2400
	camera.limit_top = 190
	camera.limit_bottom = 590
	camera.reset_smoothing()
	jugador.vida_cambiada.connect(_vida)
	jugador.mensaje.connect(_mostrar_aviso.bind(2.0))
	$Sonido.ambiente()
	$Oscuridad.color = OSCURO
	for turbina in $Turbinas.get_children():
		turbina.detenida.connect(_turbina_detenida)
	_mostrar_aviso("Arrancá las tres antes de que se frene la primera. ¡Apurate!", 6.0)

func _process(delta: float) -> void:
	aviso_restante = maxf(0.0, aviso_restante - delta)
	var destino := OSCURO.lerp(CLARO, girando() / 3.0) if not apagon else Color(0.16, 0.17, 0.24)
	$Oscuridad.color = $Oscuridad.color.lerp(destino, minf(1.0, delta * 3.0))
	for turbina in $Turbinas.get_children():
		var ficha: Node = $HUD.get_node("T%d" % turbina.numero)
		ficha.get_node("Barra").size.x = 60.0 * turbina.fraccion()
		ficha.get_node("Barra").color = Color("#7fe0a8") if turbina.fraccion() > 0.35 else Color("#ff8a55")
		ficha.get_node("Texto").text = "T%d  %s" % [turbina.numero, "OK" if turbina.fija else ("%d s" % ceili(turbina.restante) if turbina.girando() else "frenada")]
	if completada:
		aviso.text = "¡PUM! Se quemó el cable del túnel. Obvio." if apagon else "¡Las tres turbinas en marcha! · Volvió la luz al barrio"
	elif aviso_restante <= 0.0:
		var cercana := _turbina_cercana()
		aviso.text = "E · Arrancar turbina %d (gira %d s)" % [cercana.numero, int(cercana.duracion)] if cercana != null else ""
	fondo_aviso.visible = not aviso.text.is_empty()

func girando() -> int:
	var total := 0
	for turbina in $Turbinas.get_children():
		total += int(turbina.girando())
	return total

func _turbina_cercana() -> Node2D:
	for turbina in $Turbinas.get_children():
		if jugador.global_position.distance_to(turbina.global_position) <= DISTANCIA_TURBINA:
			return turbina
	return null

func interactuar() -> bool:
	var cercana := _turbina_cercana()
	if completada or cercana == null:
		return false
	cercana.arrancar()
	$Sonido.efecto("puerta", -6.0)
	if girando() == 3:
		_completar()
	else:
		_mostrar_aviso("Turbina %d en marcha · %d de 3" % [cercana.numero, girando()], 1.6)
	return true

func _completar() -> void:
	completada = true
	for turbina in $Turbinas.get_children():
		turbina.fijar()
	$HUD/Objetivo.text = "ENERGÍA RESTABLECIDA"
	$HUD/Objetivo.modulate = Color(0.59, 0.95, 0.72)
	for robot in get_tree().get_nodes_in_group("robot"):
		robot.deshabilitar(true)
	for peligro in get_tree().get_nodes_in_group("descarga"):
		peligro.desactivar()
	$Sonido.efecto("fusible", -3.0)
	# El tween pertenece al nivel: respeta la pausa y se cancela si se vuelve al menú.
	create_tween().tween_callback(_apagon).set_delay(ESPERA_APAGON)

func _apagon() -> void:
	apagon = true
	$HUD/Objetivo.text = "OTRA VEZ SIN LUZ"
	$HUD/Objetivo.modulate = Color(1.0, 0.67, 0.41)
	$Sonido.efecto("puerta", 0.0)
	create_tween().tween_callback(_ir_al_tunel).set_delay(ESPERA_TUNEL)

func _ir_al_tunel() -> void:
	get_tree().change_scene_to_file("res://nivel_04.tscn")

func _turbina_detenida(turbina: Node2D) -> void:
	$Sonido.efecto("rele", -3.0)
	_mostrar_aviso("La turbina %d se frenó." % turbina.numero, 2.0)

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
