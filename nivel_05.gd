extends Node2D
## Estación de bombeo: dos bombas bajan el agua, el Centinela cuida el tablero y el ascensor sale a la calle.
const DISTANCIA := 47.0
const NIVELES := [545.0, 608.0, 665.0]
const DRENAJE := 4.0
const SECTORES := 4
const OSCURO := Color(0.20, 0.23, 0.27)
const CLARO := Color(0.95, 0.98, 1.0)
var piso_tactil: int = 740
@onready var jugador: CharacterBody2D = $Jugador
@onready var centinela: Area2D = $Robots/Centinela
@onready var aviso: Label = $HUD/Aviso
@onready var fondo_aviso: ColorRect = $HUD/FondoAviso
var nivel_agua: float = NIVELES[0]
var etapa: int = 0
var sectores: int = 0
var restaurando: bool = false
var completada: bool = false
var subiendo: bool = false
var control: int = -1
var aviso_restante: float = 0.0

func _ready() -> void:
	var camera: Camera2D = jugador.get_node("Camera2D")
	camera.limit_left = 0
	camera.limit_right = 2400
	camera.limit_top = 190
	camera.limit_bottom = 700
	camera.reset_smoothing()
	jugador.vida_cambiada.connect(_vida)
	jugador.mensaje.connect(_mostrar_aviso.bind(2.5))
	centinela.derrotado.connect(_abrir_compuerta, CONNECT_DEFERRED)
	$Sonido.ambiente()
	$Oscuridad.color = OSCURO
	_mover_agua(nivel_agua)
	_mostrar_aviso("Todo inundado. Hay que prender las bombas.", 5.0)

func _process(delta: float) -> void:
	aviso_restante = maxf(0.0, aviso_restante - delta)
	$Oscuridad.color = $Oscuridad.color.lerp(OSCURO.lerp(CLARO, sectores / float(SECTORES)), minf(1.0, delta * 3.0))
	if aviso_restante <= 0.0:
		var bomba := _bomba_cercana()
		if subiendo:
			aviso.text = "¡A la calle!"
		elif bomba != null:
			aviso.text = "E · Encender la bomba %d" % bomba.numero
		elif not restaurando and _cerca($Tablero):
			aviso.text = "E · Restaurar la red de distribución"
		elif completada and _cerca($Ascensor):
			aviso.text = "E · Subir en el ascensor"
		else:
			aviso.text = ""
	fondo_aviso.visible = not aviso.text.is_empty()
	_actualizar_hud()
	_revisar_control()

func _actualizar_hud() -> void:
	var barra: ColorRect = $HUD/Corte/Barra
	if etapa == 2 and control == 1:
		$HUD/Corte/Texto.text = "Centinela EPAC-04" if centinela.activo else "Centinela fuera de servicio"
		barra.size.x = 170.0 * centinela.restantes / centinela.GOLPES if centinela.activo else 0.0
		barra.color = Color("#ff8a55")
	else:
		$HUD/Corte/Texto.text = ["Nivel del agua: alto", "Nivel del agua: medio", "Agua drenada"][etapa]
		barra.size.x = 170.0 * clampf((640.0 - nivel_agua) / 95.0, 0.0, 1.0)
		barra.color = Color("#5cc4e0")

func _mover_agua(y: float) -> void:
	nivel_agua = y
	for agua in $Aguas.get_children():
		var techo: float = agua.get_meta("techo")
		var fondo: float = agua.get_meta("fondo")
		agua.position.y = maxf(y, techo)
		agua.profundidad = fondo - agua.position.y
		if agua.profundidad <= 2.0:
			agua.hide()
			agua.set_physics_process(false)

func _revisar_control() -> void:
	var puntos := $Controles.get_children()
	for i in range(control + 1, puntos.size()):
		var d: Vector2 = jugador.global_position - puntos[i].position
		if absf(d.x) < 22.0 and absf(d.y) < 8.0 and jugador.is_on_floor():
			control = i
			puntos[i].activar()
			jugador.punto_inicio = puntos[i].position
			$Sonido.efecto("fusible", -10.0)
			_mostrar_aviso("Punto de control %d de %d" % [i + 1, puntos.size()], 1.8)

func _cerca(nodo: Node2D) -> bool:
	return jugador.global_position.distance_to(nodo.global_position) <= DISTANCIA

func _bomba_cercana() -> Node2D:
	for bomba in $Bombas.get_children():
		if not bomba.encendida and _cerca(bomba):
			return bomba
	return null

func interactuar() -> bool:
	if subiendo:
		return false
	var bomba := _bomba_cercana()
	if bomba != null:
		bomba.encender()
		etapa = bomba.numero
		$Sonido.efecto("puerta", -4.0)
		create_tween().tween_method(_mover_agua, nivel_agua, NIVELES[etapa], DRENAJE)
		if etapa == 2:
			_drenado()
		$HUD/Objetivo.text = "Buscá la segunda bomba" if etapa == 1 else "Llegá al tablero"
		_mostrar_aviso("¡La bomba arrancó! Esperá a que baje el agua.", DRENAJE)
		return true
	if not restaurando and not centinela.activo and _cerca($Tablero):
		_restaurar()
		return true
	if completada and _cerca($Ascensor):
		_subir()
		return true
	return false

func _drenado() -> void:
	$HUD/Entradas.text = "El Centinela tiene la espalda débil"

func _abrir_compuerta() -> void:
	$Sonido.efecto("puerta", -2.0)
	$HUD/Objetivo.text = "Restaurá la red"
	$HUD/Entradas.text = "Conectá el tablero y subí"
	_mostrar_aviso("¡Centinela fuera de servicio! Se abrió la compuerta.", 3.0)
	create_tween().tween_property($Compuerta, "position:y", $Compuerta.position.y - 100.0, 1.2)

func _restaurar() -> void:
	restaurando = true
	$Tablero/Sprite2D.frame = 1
	$Tablero/Luz.color = Color(0.45, 1.0, 0.7)
	var tween := create_tween()
	for i in range(SECTORES):
		tween.tween_callback(_encender_sector)
		tween.tween_interval(0.9)
	tween.tween_callback(_completar)

func _encender_sector() -> void:
	sectores += 1
	$Sonido.efecto("rele", -2.0)
	var lamparas := $Lamparas.get_children()
	lamparas[lamparas.size() - sectores].fija = true
	_mostrar_aviso("Sector %d de %d con luz" % [sectores, SECTORES], 1.2)

func _completar() -> void:
	completada = true
	$HUD/Objetivo.text = "ENERGÍA RESTABLECIDA"
	$HUD/Objetivo.modulate = Color(0.59, 0.95, 0.72)
	$Ascensor/Luz.color = Color(0.45, 1.0, 0.7)
	$Sonido.efecto("fusible", -3.0)
	_mostrar_aviso("¡Volvió la luz! El ascensor sube a la calle.", 2.5)

func _subir() -> void:
	subiendo = true
	aviso_restante = 0.0
	jugador.set_physics_process(false)
	jugador.set_process_unhandled_key_input(false)
	jugador.position = $Ascensor.position + Vector2(0, 5)
	$Sonido.efecto("puerta", -3.0)
	# Los tweens pertenecen al nivel: respetan la pausa y se cancelan si se vuelve al menú.
	var tween := create_tween().set_parallel()
	tween.tween_property($Ascensor, "position:y", $Ascensor.position.y - 260.0, 3.2)
	tween.tween_property(jugador, "position:y", jugador.position.y - 260.0, 3.2)
	tween.chain().tween_callback(_ir_a_la_calle)

func _ir_a_la_calle() -> void:
	get_tree().change_scene_to_file("res://nivel_06.tscn")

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
