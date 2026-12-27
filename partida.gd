extends Node
## Autoload: recuerda el nivel alcanzado, el tiempo jugado y las caídas.
const NIVELES := 6
const CADA := 10.0
var ruta: String = "user://partida.cfg"
var nivel: int = 0
var tiempo: float = 0.0
var caidas: int = 0
var mejor: float = 0.0
var escena: Node
var reloj: float = 0.0
## Las pruebas (headless) no tocan la partida real.
var en_disco: bool = DisplayServer.get_name() != "headless"

func _ready() -> void:
	if en_disco:
		cargar()

func _process(delta: float) -> void:
	# Autoload pausable: en pausa no corre el tiempo.
	var actual := get_tree().current_scene
	if actual == null or not actual.has_node("Jugador"):
		return
	if actual != escena:
		escena = actual
		nivel = clampi(int(actual.scene_file_path.get_file().trim_prefix("nivel_")), 1, NIVELES)
		guardar()
	if not ("completada" in actual and actual.completada):
		tiempo += delta
	reloj += delta
	if reloj >= CADA:
		reloj = 0.0
		guardar()

func nueva() -> void:
	nivel = 0
	tiempo = 0.0
	caidas = 0
	guardar()

func terminar() -> void:
	if nivel == 0:
		return
	if mejor <= 0.0 or tiempo < mejor:
		mejor = tiempo
	nivel = 0
	guardar()

func hay_partida() -> bool:
	return nivel > 0

func escena_guardada() -> String:
	return "res://nivel_%02d.tscn" % nivel

static func texto_tiempo(segundos: float) -> String:
	return "%d:%02d" % [int(segundos) / 60, int(segundos) % 60]

func guardar() -> void:
	if not en_disco:
		return
	var config := ConfigFile.new()
	for clave in ["nivel", "tiempo", "caidas", "mejor"]:
		config.set_value("partida", clave, get(clave))
	config.save(ruta)

func cargar() -> void:
	var config := ConfigFile.new()
	if config.load(ruta) != OK:
		return
	nivel = clampi(int(config.get_value("partida", "nivel", 0)), 0, NIVELES)
	tiempo = maxf(0.0, float(config.get_value("partida", "tiempo", 0.0)))
	caidas = maxi(0, int(config.get_value("partida", "caidas", 0)))
	mejor = maxf(0.0, float(config.get_value("partida", "mejor", 0.0)))
