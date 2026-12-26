extends Node2D

const OSCURIDAD := Color(0.31, 0.34, 0.43)
const ENERGIA := Color(0.90, 0.95, 1.0)
const TOTAL := 3
const DISTANCIA_GENERADOR := 68.0
const TOTAL_LAMPARAS := 8
const ENERGIA_LAMPARA := 1.1
const RADIO_LUZ := preload("res://assets/luz_radial.png")

@onready var jugador: CharacterBody2D = $Jugador
@onready var generador: Area2D = $Generador
@onready var ambiente: CanvasModulate = $Oscuridad
@onready var objetivo: Label = $HUD/Objetivo
@onready var contador: Label = $HUD/Contador
@onready var aviso: Label = $HUD/Aviso
@onready var panel_aviso: ColorRect = $HUD/PanelAviso
@onready var luces: Node2D = $LucesEmergencia
@onready var lamparas: Node2D = $Lamparas
@onready var puerta: Node2D = $Puerta
@onready var sonido: Node = $Sonido

var fusibles: Dictionary = {}
var completada: bool = false
var tiempo: float = 0.0
var aviso_restante: float = 0.0
var lamparas_encendidas: int = 0

func _ready() -> void:
	ambiente.color = OSCURIDAD
	_crear_pared(-10.0)
	_crear_pared(2410.0)
	jugador.vida_cambiada.connect(_actualizar_vida)
	jugador.mensaje.connect(_mensaje_jugador)
	_actualizar_vida(jugador.vida)
	sonido.ambiente()
	for fusible in $Fusibles.get_children():
		fusible.recuperado.connect(_recuperar)
	_actualizar_hud()
	_mostrar_aviso("La central está a oscuras. Buscá los 3 fusibles.", 4.0)

func _process(delta: float) -> void:
	tiempo += delta
	aviso_restante = maxf(0.0, aviso_restante - delta)
	if not completada:
		# Luz de emergencia suave, sin destellos rápidos.
		for i in range(luces.get_child_count()):
			var luz: PointLight2D = luces.get_child(i)
			luz.energy = 0.38 + 0.16 * sin(tiempo * 2.0 + i * 1.7)
	else:
		# La central se aclara a medida que vuelve la energía, no de golpe.
		var progreso := float(lamparas_encendidas) / TOTAL_LAMPARAS
		var destino := OSCURIDAD.lerp(ENERGIA, progreso)
		ambiente.color = ambiente.color.lerp(destino, minf(1.0, delta * 3.0))
	if puerta.abierta and _cerca_puerta():
		aviso.text = "E  ·  Entrar a la sala de control"
	elif aviso_restante <= 0.0:
		if completada:
			aviso.text = ""
		elif _cerca_generador():
			aviso.text = "E  ·  Restaurar energía" if fusibles.size() == TOTAL else "Generador sin fusibles  ·  Faltan %d" % (TOTAL - fusibles.size())
		else:
			aviso.text = ""
	panel_aviso.visible = not aviso.text.is_empty()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E:
			if puerta.abierta and _cerca_puerta():
				intentar_entrar()
			elif _cerca_generador():
				intentar_activar()
			elif _cerca_puerta():
				_mostrar_aviso("Salida bloqueada. Restaurá la energía.", 2.0)
		elif event.physical_keycode == KEY_M:
			AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))

func _cerca_generador() -> bool:
	return jugador.global_position.distance_to(generador.global_position) <= DISTANCIA_GENERADOR

func _recuperar(id: int) -> void:
	if completada or fusibles.has(id):
		return
	fusibles[id] = true
	sonido.efecto("fusible", -4.0)
	_actualizar_hud()
	if fusibles.size() == TOTAL:
		_mostrar_aviso("¡Los 3 fusibles! Llegá al generador a la derecha.", 4.0)
	else:
		_mostrar_aviso("Fusible recuperado  ·  %d / %d" % [fusibles.size(), TOTAL], 2.0)

func intentar_activar() -> bool:
	if completada or not _cerca_generador():
		return false
	if fusibles.size() != TOTAL:
		_mostrar_aviso("Faltan %d fusibles para activar el generador." % (TOTAL - fusibles.size()), 2.5)
		return false
	completada = true
	$Generador/Sprite2D.frame = 1
	$Generador/Luz.color = Color(0.43, 1, 0.7)
	$Generador/Luz.energy = 1.2
	$Chispas.hide()
	$LucesEmergencia.hide()
	for robot in get_tree().get_nodes_in_group("robot"):
		robot.deshabilitar(true)
	for peligro in get_tree().get_nodes_in_group("descarga"):
		peligro.desactivar()
	sonido.efecto("puerta", -7.0)
	jugador.apagar_linterna()
	_encender_lamparas()
	_actualizar_hud()
	_mostrar_aviso("¡ENERGÍA RESTAURADA!  ·  La salida se está abriendo", 10.0)
	return true

func _actualizar_hud() -> void:
	contador.text = "%d / %d" % [fusibles.size(), TOTAL]
	for i in range(TOTAL):
		var ranura: ColorRect = $HUD/Ranuras.get_child(i)
		ranura.color = Color(0.94, 0.73, 0.34) if i < fusibles.size() else Color(0.19, 0.25, 0.29)
	if completada:
		objetivo.text = "Energía restaurada: andá a la salida"
		objetivo.modulate = Color(0.59, 0.95, 0.72)
	elif fusibles.size() == TOTAL:
		objetivo.text = "Activá el generador al final del recorrido"
	else:
		objetivo.text = "Recuperá los tres fusibles"

func _mostrar_aviso(mensaje: String, duracion: float) -> void:
	aviso.text = mensaje
	aviso_restante = duracion
	panel_aviso.show()

# Encendido en cascada, desde el generador hacia la entrada.
func _encender_lamparas() -> void:
	for i in range(TOTAL_LAMPARAS - 1, -1, -1):
		var x := 77.0 + i * 320.0
		var luz := PointLight2D.new()
		luz.name = "Luz%02d" % (i + 1)
		luz.texture = RADIO_LUZ
		luz.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		luz.texture_scale = 1.3
		luz.color = Color(1.0, 0.86, 0.58)
		luz.energy = 0.0
		luz.position = Vector2(x, 420)
		lamparas.add_child(luz)

		# El tubo visible coincide con cada artefacto del fondo, en y=357.
		var tubo := ColorRect.new()
		tubo.name = "Tubo%02d" % (i + 1)
		tubo.position = Vector2(x - 11.0, 357.0)
		tubo.size = Vector2(22, 3)
		tubo.color = Color(1.0, 0.91, 0.64)
		tubo.modulate.a = 0.0
		tubo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var material_tubo := CanvasItemMaterial.new()
		material_tubo.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		tubo.material = material_tubo
		lamparas.add_child(tubo)

		lamparas_encendidas += 1
		sonido.efecto("rele", -10.0)
		var animacion := create_tween().set_parallel(true)
		animacion.tween_property(luz, "energy", ENERGIA_LAMPARA, 0.3)
		animacion.tween_property(tubo, "modulate:a", 1.0, 0.3)
		await get_tree().create_timer(0.25, false).timeout
	puerta.abrir()
	_mostrar_aviso("Salida abierta  ·  Está a la derecha del generador", 4.0)

func _cerca_puerta() -> bool:
	return jugador.global_position.distance_to(puerta.global_position) <= 50.0

func intentar_entrar() -> bool:
	if not puerta.abierta or not _cerca_puerta():
		return false
	get_tree().change_scene_to_file("res://nivel_02.tscn")
	return true

func _actualizar_vida(v: int) -> void:
	for i in range(3):
		var corazon: Sprite2D = $HUD/Corazones.get_child(i)
		corazon.frame = 0 if i < v else 1

func _mensaje_jugador(mensaje: String) -> void:
	_mostrar_aviso(mensaje, 2.0)

# Límites exteriores: los dos huecos interiores siguen siendo un desafío.
func _crear_pared(x: float) -> void:
	var pared := StaticBody2D.new()
	pared.name = "ParedIzquierda" if x < 0.0 else "ParedDerecha"
	pared.position = Vector2(x, 300)
	var forma := CollisionShape2D.new()
	forma.name = "CollisionShape2D"
	var rectangulo := RectangleShape2D.new()
	rectangulo.size = Vector2(20, 1000)
	forma.shape = rectangulo
	pared.add_child(forma)
	add_child(pared)
