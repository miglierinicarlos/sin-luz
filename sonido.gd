extends Node

const RUTA := "res://assets/audio/"
const GANANCIA_EFECTOS_DB := 6.0
const VOLUMEN_MOTOR_DB := -6.0
var motor: AudioStreamPlayer
var ventilacion: AudioStreamPlayer

func efecto(nombre: String, volumen: float = 0.0) -> void:
	var stream := load(RUTA + nombre + ".wav") as AudioStream
	if stream == null or DisplayServer.get_name() == "headless":
		return
	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	audio.bus = &"Efectos"
	audio.volume_db = minf(volumen + GANANCIA_EFECTOS_DB, 3.0)
	add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()

func ambiente() -> void:
	if is_instance_valid(motor) or DisplayServer.get_name() == "headless":
		return
	motor = AudioStreamPlayer.new()
	var stream := load(RUTA + "motor.wav") as AudioStreamWAV
	stream = stream.duplicate()
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	motor.stream = stream
	motor.bus = &"Ambiente"
	motor.volume_db = VOLUMEN_MOTOR_DB
	add_child(motor)
	motor.play()
	ventilacion = AudioStreamPlayer.new()
	var aire := load(RUTA + "ventilacion.wav") as AudioStreamWAV
	aire = aire.duplicate()
	aire.loop_mode = AudioStreamWAV.LOOP_FORWARD
	aire.loop_begin = 0
	aire.loop_end = int(aire.get_length() * aire.mix_rate)
	ventilacion.stream = aire
	ventilacion.bus = &"Ambiente"
	ventilacion.volume_db = -12.0
	add_child(ventilacion)
	ventilacion.play()

func _exit_tree() -> void:
	for audio in get_children():
		if audio is AudioStreamPlayer:
			audio.stop()
