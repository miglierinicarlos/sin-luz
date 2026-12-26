extends Node
## Música de fondo en bucle. Es un autoload: elige la pista según la escena
## y no se corta entre niveles ni en pausa.
const TRANQUILA := "res://assets/audio/musica.wav"
const CUARTETO := "res://assets/audio/cuarteto.wav"
const VOLUMENES := {TRANQUILA: -9.0, CUARTETO: -13.0}
const CON_CUARTETO := ["res://nivel_03.tscn", "res://final.tscn"]
var reproductor: AudioStreamPlayer
var pista: String = ""
var escena: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() != "headless":
		reproductor = AudioStreamPlayer.new()
		reproductor.bus = &"Musica"
		add_child(reproductor)
	_poner(TRANQUILA)

func _process(_delta: float) -> void:
	var actual := get_tree().current_scene
	if actual != null and actual != escena:
		escena = actual
		_poner(CUARTETO if actual.scene_file_path in CON_CUARTETO else TRANQUILA)

func _poner(nueva: String) -> void:
	if nueva == pista:
		return
	pista = nueva
	if reproductor == null:
		return
	var stream := (load(pista) as AudioStreamWAV).duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	reproductor.stream = stream
	reproductor.volume_db = VOLUMENES[pista]
	reproductor.play()
