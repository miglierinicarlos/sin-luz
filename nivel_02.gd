extends Node2D

const DISTANCIA_RELE := 47.0
const DISTANCIA_PANEL := 64.0
const ESPERA_SIGUIENTE := 3.0
@onready var jugador: CharacterBody2D = $Jugador
@onready var reles: Array[Node] = $Reles.get_children()
@onready var panel: Node2D = $PanelControl
@onready var aviso: Label = $HUD/Aviso
@onready var fondo_aviso: ColorRect = $HUD/FondoAviso
var completada: bool = false
var aviso_restante: float = 0.0

func _ready() -> void:
	var camera: Camera2D = jugador.get_node("Camera2D")
	camera.limit_left = 0
	camera.limit_right = 1920
	camera.limit_top = 190
	camera.limit_bottom = 590
	camera.reset_smoothing()
	jugador.apagar_linterna()
	jugador.vida_cambiada.connect(_vida)
	jugador.mensaje.connect(_mensaje_jugador)
	$Sonido.ambiente()
	_actualizar_panel()
	_mostrar_aviso("Levantá la perilla de los cuatro relés y andá al panel final.", 5.0)

func _process(delta: float) -> void:
	aviso_restante = maxf(0.0, aviso_restante - delta)
	_actualizar_luces(_rele_cercano())
	if completada:
		aviso.text = "¡Tablero encendido! · Vamos a la sala de turbinas"
	elif aviso_restante <= 0.0:
		var cercano := _rele_cercano()
		if cercano != null:
			aviso.text = ("Relé %s ya está encendido" if cercano.estado else "E · Levantar la perilla del relé %s") % cercano.identificador
		elif _cerca_panel():
			aviso.text = "E · Verificar circuito"
		else:
			aviso.text = ""
	fondo_aviso.visible = not aviso.text.is_empty()

func _rele_cercano() -> Node2D:
	var elegido: Node2D
	var distancia := DISTANCIA_RELE
	for rele in $Reles.get_children():
		var d: float = jugador.global_position.distance_to(rele.global_position)
		if d <= distancia:
			distancia = d
			elegido = rele
	return elegido

func _cerca_panel() -> bool:
	return jugador.global_position.distance_to(panel.global_position) <= DISTANCIA_PANEL

func encendidos() -> int:
	return reles.filter(func(r): return r.estado).size()

func circuito_correcto() -> bool:
	return reles.all(func(r): return r.estado)

func interactuar() -> bool:
	if completada:
		return false
	var cercano := _rele_cercano()
	if cercano != null:
		if cercano.estado:
			return false
		cercano.encender()
		$Sonido.efecto("rele", -3)
		_actualizar_panel()
		_mostrar_aviso("¡Los cuatro encendidos! Andá al panel final" if circuito_correcto() else "Relé %s encendido · %d de 4" % [cercano.identificador, encendidos()], 2.0)
		return true
	if _cerca_panel():
		return verificar()
	return false

func verificar() -> bool:
	if completada or not _cerca_panel():
		return false
	if not circuito_correcto():
		$Sonido.efecto("rele", -4)
		_mostrar_aviso("Todavía no: hay %d de 4 relés encendidos." % encendidos(), 3.5)
		return false
	completada = true
	$PanelControl/Sprite2D.frame = 1
	$PanelControl/Luz.color = Color(0.45, 1, 0.7)
	$PanelControl/Luz.energy = 1.1
	$HUD/Objetivo.text = "TABLERO ENCENDIDO"
	$HUD/Objetivo.modulate = Color(0.59, 0.95, 0.72)
	for robot in get_tree().get_nodes_in_group("robot"):
		robot.deshabilitar(true)
	for peligro in get_tree().get_nodes_in_group("descarga"):
		peligro.desactivar()
	$Sonido.efecto("puerta", -4)
	# El tween pertenece al nivel: respeta la pausa y se cancela si se vuelve al menú.
	create_tween().tween_callback(_ir_a_turbinas).set_delay(ESPERA_SIGUIENTE)
	return true

func _ir_a_turbinas() -> void:
	get_tree().change_scene_to_file("res://nivel_03.tscn")

func _actualizar_panel() -> void:
	$HUD/Objetivo.text = "¡Listo! Andá al panel final" if circuito_correcto() else "Encendé los cuatro relés"
	_actualizar_luces(null)

## El borde amarillo marca el relé apagado que se puede encender con E.
func _actualizar_luces(cercano: Node2D) -> void:
	for rele in reles:
		var luz: ColorRect = $HUD.get_node("Luz" + rele.identificador)
		luz.color = Color("#f3c85f") if rele == cercano and not rele.estado else Color("#31424b")
		luz.get_node("Interior").color = Color("#2f7a58") if rele.estado else Color("#1a252d")
		luz.get_node("Texto").text = "%s %s" % [rele.identificador, "ON" if rele.estado else "OFF"]

func _vida(v: int) -> void:
	for i in range(3):
		var corazon: Sprite2D = $HUD/Corazones.get_child(i)
		corazon.frame = 0 if i < v else 1

func _mensaje_jugador(mensaje: String) -> void:
	_mostrar_aviso(mensaje, 2.0)

func _mostrar_aviso(mensaje: String, duracion: float) -> void:
	aviso.text = mensaje
	aviso_restante = duracion
	fondo_aviso.show()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_M:
			AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		elif event.physical_keycode == KEY_E:
			interactuar()
