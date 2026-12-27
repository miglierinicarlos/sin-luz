extends Node2D
## Paseo final: la camioneta cruza Córdoba de noche y la luz vuelve a su paso.
## No se juega; E, Esc o el botón lo saltean.
const RAPIDEZ := 74.0
const PISO := 296.0
const LLEGADA := 1640.0
const FRENADO := 150.0
## Textura, posición en el recorrido, corrimiento, nombre, frase del chofer y cuánto antes se enciende.
const LUGARES := [
	["hombre", 400.0, 0.0, "El Hombre Urbano", "Mirá, ese también|va apurado.", 215.0],
	["arco", 960.0, 0.0, "Arco de Córdoba", "Agachate, que con el|balde no pasamos.", 125.0],
	["catedral", LLEGADA, 60.0, "La Catedral", "Y pensar que te|sacaste un 4.", 125.0],
	["letras", LLEGADA, -190.0, "", "", 125.0],
]
@onready var camioneta: Node2D = $Camioneta
@onready var balde: Node2D = $Camioneta/Balde
@onready var pasajero: Sprite2D = $Camioneta/Pasajero
var recorrido: float = 0.0
var tiempo: float = 0.0
var texturas: Array[Texture2D] = []
var luces: Array[float] = [0.0, 0.0, 0.0, 0.0]
var dichos: int = 0
var llego: bool = false
var a_pie: bool = false
var saliendo: bool = false
var casas: Array[Dictionary] = []

func _ready() -> void:
	$Saltear.theme = preload("res://estilo_ui.gd").tema()
	$Saltear.pressed.connect(terminar)
	for lugar in LUGARES:
		texturas.append(load("res://assets/paseo_%s.png" % lugar[0]))
	# Casas de fondo, siempre iguales.
	var azar := RandomNumberGenerator.new()
	azar.seed = 5
	var x := -500.0
	while x < 1700.0:
		var ancho := azar.randf_range(58.0, 96.0)
		var ventanas: Array[bool] = []
		for i in range(40):
			ventanas.append(azar.randf() < 0.8)
		casas.append({"x": x, "ancho": floorf(ancho), "alto": floorf(azar.randf_range(62.0, 128.0)), "tono": azar.randi() % 3, "ventanas": ventanas})
		x += ancho + 5.0

func _process(delta: float) -> void:
	tiempo += delta
	var rapidez := RAPIDEZ * clampf((LLEGADA - recorrido) / FRENADO, 0.12, 1.0)
	recorrido = minf(LLEGADA, recorrido + rapidez * delta)
	for i in range(LUGARES.size()):
		if recorrido > LUGARES[i][1] - LUGARES[i][5]:
			luces[i] = minf(1.0, luces[i] + delta * 0.9)
	_hablar()
	if not llego:
		# Se agacha para pasar por el Arco.
		var bajo := absf(recorrido - LUGARES[1][1]) < 150.0
		balde.position.y = move_toward(balde.position.y, -26.0 if bajo else -72.0, delta * 42.0)
		if recorrido >= LLEGADA - 0.5:
			llego = true
			_bajar()
	camioneta.position.y = PISO - 37.0 + (roundf(0.6 * sin(tiempo * 9.0)) if not llego else 0.0)
	if not a_pie:
		pasajero.position = balde.position + Vector2(0, -16)
	queue_redraw()

func _hablar() -> void:
	if dichos < 3 and recorrido > LUGARES[dichos][1] - LUGARES[dichos][5] - 25.0:
		var lugar: Array = LUGARES[dichos]
		dichos += 1
		camioneta.decir(lugar[4])
		$Lugar.text = lugar[3]
		$Lugar.modulate.a = 0.0
		var t := create_tween()
		t.tween_property($Lugar, "modulate:a", 1.0, 0.6)
		t.tween_interval(3.0)
		t.tween_callback(camioneta.decir.bind(""))
		if dichos < 3:
			t.tween_property($Lugar, "modulate:a", 0.0, 0.6)

func _bajar() -> void:
	var t := create_tween()
	t.tween_interval(0.5)
	t.tween_property(balde, "position:y", 24.0, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(_a_pie)
	t.tween_property(pasajero, "position:x", balde.position.x + 46.0, 0.6)
	t.tween_callback(_saludar)
	t.tween_interval(3.0)
	t.tween_callback(terminar)

func _a_pie() -> void:
	a_pie = true
	pasajero.position.y = 22.0
	pasajero.frame = 4
	pasajero.flip_h = false

func _saludar() -> void:
	pasajero.frame = 0
	pasajero.flip_h = true
	$Sonido.efecto("bocina", -8.0)

func terminar() -> void:
	if saliendo:
		return
	saliendo = true
	get_tree().change_scene_to_file("res://final.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_E, KEY_ESCAPE]:
			terminar()
		elif event.physical_keycode == KEY_M:
			AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))

## La cámara acompaña a la camioneta, que va hacia la izquierda.
func _en_pantalla(x: float, profundidad: float = 1.0) -> float:
	return 320.0 + (recorrido - x) * profundidad

func _draw() -> void:
	for y in range(0, 300, 6):
		draw_rect(Rect2(0, y, 640, 6), Color("#0f1630").lerp(Color("#4b3a63"), y / 300.0))
	for i in range(70):
		var p := Vector2(fposmod(i * 97.3 + recorrido * 0.02, 640.0), fposmod(i * 53.7, 150.0))
		draw_rect(Rect2(p.floor(), Vector2(1, 1)), Color(0.85, 0.9, 1.0, 0.35 + 0.25 * sin(tiempo * 0.8 + i)))
	draw_circle(Vector2(96, 54), 15.0, Color("#e8e6d0"))
	draw_circle(Vector2(89, 50), 14.0, Color("#1a1f3e"))
	# Sierras.
	var sierra := PackedVector2Array([Vector2(0, 300)])
	for x in range(0, 660, 20):
		var u := x - recorrido * 0.12
		sierra.append(Vector2(x, 200.0 + 16.0 * sin(u * 0.013) + 9.0 * sin(u * 0.031 + 1.0)))
	sierra.append(Vector2(640, 300))
	draw_colored_polygon(sierra, Color("#1d2040"))
	_dibujar_casas()
	for i in range(LUGARES.size()):
		_dibujar_lugar(i)
	_dibujar_calle()
	if llego or luces[2] > 0.6:
		_dibujar_papelitos()

func _dibujar_casas() -> void:
	for casa in casas:
		var x := roundf(_en_pantalla(casa.x, 0.45) - 150.0)
		if x > 650.0 or x + casa.ancho < -10.0:
			continue
		var y: float = PISO - 6.0 - casa.alto
		var luz := smoothstep(300.0, 420.0, x + casa.ancho / 2.0) if not llego else 1.0
		draw_rect(Rect2(x, y, casa.ancho, casa.alto), [Color("#262845"), Color("#2c2a48"), Color("#232c48")][casa.tono].lightened(0.06 * luz))
		draw_rect(Rect2(x - 1, y - 3, casa.ancho + 2, 3), Color("#3a3a58"))
		var i := 0
		for vy in range(int(y) + 10, int(PISO) - 24, 20):
			for vx in range(8, int(casa.ancho) - 12, 16):
				var prende: bool = casa.ventanas[i % 40]
				draw_rect(Rect2(x + vx, vy, 8, 11), Color("#151a30").lerp(Color("#ffca6b"), luz * 0.75 if prende else 0.0))
				i += 1

func _dibujar_lugar(i: int) -> void:
	var lugar: Array = LUGARES[i]
	var tex := texturas[i]
	var tam := Vector2(tex.get_width() / 2.0, tex.get_height())
	var x := roundf(_en_pantalla(lugar[1]) + lugar[2] - tam.x / 2.0)
	if x > 640.0 or x + tam.x < 0.0:
		return
	var destino := Rect2(Vector2(x, PISO - 4.0 - tam.y), tam)
	# Resplandor que crece despacio detrás de cada lugar.
	if i != 3:
		for k in range(4):
			draw_circle(destino.get_center() + Vector2(0, 20), tam.y * (0.42 + k * 0.10), Color(1.0, 0.75, 0.4, 0.035 * luces[i]))
	draw_texture_rect_region(tex, destino, Rect2(Vector2.ZERO, tam))
	draw_texture_rect_region(tex, destino, Rect2(Vector2(tam.x, 0), tam), Color(1, 1, 1, luces[i]))

func _dibujar_calle() -> void:
	draw_rect(Rect2(0, PISO - 5, 640, 5), Color("#5b5b70"))
	draw_rect(Rect2(0, PISO, 640, 64), Color("#24263a"))
	draw_rect(Rect2(0, PISO, 640, 2), Color("#8a8aa0"))
	for k in range(9):
		draw_rect(Rect2(roundf(fposmod(k * 80.0 + recorrido, 720.0) - 60.0), PISO + 26, 38, 3), Color("#c9b45e"))
	# Farolas: se prenden cuando pasa la camioneta.
	for k in range(-2, 12):
		var x := roundf(_en_pantalla(k * 190.0 + 105.0))
		# La número 9 taparía las letras.
		if k == 9 or x < -40.0 or x > 680.0:
			continue
		var luz := smoothstep(290.0, 360.0, x) if not llego else 1.0
		draw_rect(Rect2(x, PISO - 118, 3, 114), Color("#12162a"))
		draw_rect(Rect2(x - 14, PISO - 118, 16, 3), Color("#12162a"))
		draw_rect(Rect2(x - 15, PISO - 115, 9, 3), Color("#3a3f54").lerp(Color("#fff0b8"), luz))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 15, PISO - 112), Vector2(x - 6, PISO - 112), Vector2(x + 24, PISO), Vector2(x - 45, PISO)]), Color(1.0, 0.9, 0.6, 0.08 * luz))

func _dibujar_papelitos() -> void:
	var colores := [Color("#ffb03a"), Color("#5cd0ff"), Color("#ff7a9a"), Color("#8fe08a")]
	for i in range(46):
		var y := fposmod(i * 41.0 + tiempo * (26.0 + i % 5 * 5.0), 300.0)
		var x := fposmod(i * 83.0, 640.0) + 9.0 * sin(tiempo * 1.4 + i)
		draw_rect(Rect2(Vector2(x, y).round(), Vector2(3, 2)), Color(colores[i % 4], 0.85 * luces[2]))
