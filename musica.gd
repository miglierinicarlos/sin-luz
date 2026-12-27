extends Node
## Música de fondo en bucle. Es un autoload: elige la pista según la escena
## y no se corta entre niveles ni en pausa.
const TRANQUILA := "res://assets/audio/musica.wav"
const CUARTETO := "res://assets/audio/cuarteto.wav"
const INDUSTRIAL := "res://assets/audio/industrial.wav"
const VOLUMENES := {TRANQUILA: -9.0, CUARTETO: -13.0, INDUSTRIAL: -15.0}
const POR_ESCENA := {
	"res://nivel_03.tscn": CUARTETO, "res://final.tscn": CUARTETO, "res://paseo.tscn": CUARTETO,
	"res://nivel_04.tscn": INDUSTRIAL, "res://nivel_05.tscn": INDUSTRIAL, "res://nivel_06.tscn": INDUSTRIAL,
}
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
		_poner(POR_ESCENA.get(actual.scene_file_path, TRANQUILA))
		# La pelea final usa la misma pista, más acelerada.
		if reproductor != null:
			reproductor.pitch_scale = 1.15 if actual.scene_file_path == "res://nivel_06.tscn" else 1.0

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
