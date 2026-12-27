extends Control
const Estilo = preload("res://estilo_ui.gd")

func _ready() -> void:
	theme = Estilo.tema()
	var partida := get_node("/root/Partida")
	if partida.nivel > 0:
		var veces: String = "sin caerte nunca" if partida.caidas == 0 else ("con 1 caída" if partida.caidas == 1 else "con %d caídas" % partida.caidas)
		$Subtitulo.text = "Arreglaste la luz en %s, %s.\n" % [partida.texto_tiempo(partida.tiempo), veces] + $Subtitulo.text
		partida.terminar()
	$Botones/Menu.pressed.connect(_ir.bind("res://menu.tscn"))
	$Botones/Repetir.pressed.connect(_repetir)
	$Botones/Menu.grab_focus()

func _repetir() -> void:
	get_node("/root/Partida").nueva()
	_ir("res://nivel_01.tscn")

func _ir(escena: String) -> void:
	get_tree().change_scene_to_file(escena)
