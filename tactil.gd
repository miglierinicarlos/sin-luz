extends CanvasLayer
## Controles táctiles. Autoload: aparecen solos en celulares o al primer toque,
## y solamente mientras se juega un nivel sin pausa.
const MARGEN := 9.0
const PISO_CAMARA := 650
## nombre: [centro, radio, letra, texto, acción o tecla]
const BOTONES := {
	"izquierda": [Vector2(46, 315), 32.0, "<", "", "ui_left"],
	"derecha": [Vector2(124, 315), 32.0, ">", "", "ui_right"],
	"saltar": [Vector2(594, 315), 34.0, "", "SALTAR", "ui_accept"],
	"usar": [Vector2(518, 319), 27.0, "E", "usar", KEY_E],
	"golpear": [Vector2(453, 324), 25.0, "X", "golpear", KEY_X],
	"linterna": [Vector2(24, 72), 17.0, "F", "luz", KEY_F],
	"pausa": [Vector2(616, 72), 17.0, "II", "", KEY_ESCAPE],
}
var activo: bool = false
var dedos: Dictionary = {}
var lienzo: Node2D
var escena: Node

func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	activo = OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile")
	lienzo = Node2D.new()
	lienzo.draw.connect(_dibujar)
	add_child(lienzo)
	hide()

func _process(_delta: float) -> void:
	var actual := get_tree().current_scene
	var jugando := activo and is_instance_valid(actual) and actual.has_node("Jugador") and not get_tree().paused
	if jugando and actual != escena:
		escena = actual
		_adaptar(actual)
	if visible != jugando:
		_soltar_todo()
		visible = jugando

## Deja lugar para los botones: sube la imagen y oculta la ayuda del teclado.
func _adaptar(nivel: Node) -> void:
	_soltar_todo()
	nivel.get_node("HUD/Controles").hide()
	nivel.get_node("HUD/Pie").hide()
	var camara: Camera2D = nivel.get_node("Jugador/Camera2D")
	camara.limit_bottom = nivel.piso_tactil if "piso_tactil" in nivel else PISO_CAMARA
	camara.reset_smoothing()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		activo = true
		if visible:
			_asignar(event.index, _boton_en(event.position) if event.pressed else "")
	elif event is InputEventScreenDrag and visible and dedos.has(event.index):
		# Deslizar solo sirve para pasar de una flecha a la otra.
		var destino := _boton_en(event.position)
		if dedos[event.index] in ["izquierda", "derecha"] and destino in ["izquierda", "derecha"]:
			_asignar(event.index, destino)

func _boton_en(posicion: Vector2) -> String:
	var elegido := ""
	var mejor := MARGEN
	for nombre in BOTONES:
		var d: float = posicion.distance_to(BOTONES[nombre][0]) - BOTONES[nombre][1]
		if d <= mejor:
			mejor = d
			elegido = nombre
	return elegido

func _asignar(dedo: int, nombre: String) -> void:
	var anterior: String = dedos.get(dedo, "")
	if anterior == nombre:
		return
	dedos.erase(dedo)
	if anterior != "" and not anterior in dedos.values():
		_enviar(anterior, false)
	if nombre != "":
		var ya_pulsado := nombre in dedos.values()
		dedos[dedo] = nombre
		if not ya_pulsado:
			_enviar(nombre, true)
	lienzo.queue_redraw()

func _soltar_todo() -> void:
	for dedo in dedos.keys():
		_asignar(dedo, "")

func _enviar(nombre: String, pulsado: bool) -> void:
	var destino: Variant = BOTONES[nombre][4]
	if destino is String:
		if pulsado:
			Input.action_press(destino)
		else:
			Input.action_release(destino)
	else:
		var evento := InputEventKey.new()
		evento.physical_keycode = destino
		evento.keycode = destino
		evento.pressed = pulsado
		Input.parse_input_event(evento)

func _dibujar() -> void:
	var fuente := ThemeDB.fallback_font
	for nombre in BOTONES:
		var b: Array = BOTONES[nombre]
		var c: Vector2 = b[0]
		var r: float = b[1]
		var pulsado: bool = nombre in dedos.values()
		lienzo.draw_circle(c, r, Color(0.83, 0.65, 0.33, 0.75) if pulsado else Color(0.10, 0.17, 0.21, 0.72))
		lienzo.draw_arc(c, r, 0.0, TAU, 40, Color(0.93, 0.76, 0.39, 0.9), 1.5)
		var blanco := Color(0.95, 0.96, 0.94)
		if b[2] in ["<", ">"]:
			var s := -1.0 if b[2] == "<" else 1.0
			lienzo.draw_colored_polygon(PackedVector2Array([c + Vector2(13 * s, 0), c + Vector2(-8 * s, -13), c + Vector2(-8 * s, 13)]), blanco)
		elif b[2] == "II":
			lienzo.draw_rect(Rect2(c + Vector2(-6, -7), Vector2(4, 14)), blanco)
			lienzo.draw_rect(Rect2(c + Vector2(2, -7), Vector2(4, 14)), blanco)
		else:
			var chico := r < 20.0
			if b[2] != "":
				lienzo.draw_string(fuente, c + Vector2(-r, 1 if chico else 3), b[2], HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, 12 if chico else 18, blanco)
			var base := 5.0 if b[2] == "" else (10.0 if chico else 15.0)
			lienzo.draw_string(fuente, c + Vector2(-r, base), b[3], HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, 13 if b[2] == "" else (8 if chico else 10), blanco)
