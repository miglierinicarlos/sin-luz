extends Control
## Historia inicial. Espacio, Enter, E o clic avanzan; Esc la saltea.
const LETRAS_POR_SEGUNDO := 42.0
const DESTINO := "res://nivel_01.tscn"
const CUADROS := [
	["intro_1", "Córdoba capital, una tarde de verano. Cuarenta grados a la sombra."],
	["intro_2", "Sos estudiante de ingeniería y mañana tenés un parcial.\nMate, apuntes y la compu: todo bajo control."],
	["intro_3", "¡PUM! Se cortó la luz en todo el barrio.\n—¡Nooo, justo hoy! ¡Qué bajón!"],
	["intro_4", "—EPAC, buenas tardes. Las cuadrillas están todas ocupadas.\n—¿Y cuánto van a tardar?   —Y... téngame paciencia."],
	["intro_5", "—Listo, voy yo. Total, Electrónica Digital la aprobé... con 4.\nCasco, linterna y llave inglesa. ¿Qué puede salir mal?"],
]
@onready var imagen: TextureRect = $Imagen
@onready var texto: Label = $Texto
var cuadro: int = -1
var letras: float = 0.0
var terminando: bool = false

func _ready() -> void:
	$Saltar.theme = preload("res://estilo_ui.gd").tema()
	$Saltar.pressed.connect(empezar)
	if get_node("/root/Tactil").activo:
		$Ayuda.text = "Tocá la pantalla para seguir"
	avanzar()

func _process(delta: float) -> void:
	letras += delta * LETRAS_POR_SEGUNDO
	texto.visible_characters = mini(int(letras), texto.text.length())

func avanzar() -> void:
	if terminando:
		return
	# Si el texto todavía se está escribiendo, primero se completa.
	if cuadro >= 0 and letras < texto.text.length():
		letras = texto.text.length()
		return
	cuadro += 1
	if cuadro >= CUADROS.size():
		empezar()
		return
	imagen.texture = load("res://assets/%s.png" % CUADROS[cuadro][0])
	texto.text = CUADROS[cuadro][1]
	letras = 0.0
	texto.visible_characters = 0
	if cuadro == 2:
		$Sonido.efecto("puerta", -4.0)
	elif cuadro > 0:
		$Sonido.efecto("rele", -12.0)

func empezar() -> void:
	if terminando:
		return
	terminando = true
	get_node("/root/Partida").nueva()
	get_tree().change_scene_to_file(DESTINO)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			empezar()
		elif event.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E]:
			avanzar()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		avanzar()
