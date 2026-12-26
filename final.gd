extends Control
const Estilo = preload("res://estilo_ui.gd")

func _ready() -> void:
	theme = Estilo.tema()
	$Botones/Menu.pressed.connect(_ir.bind("res://menu.tscn"))
	$Botones/Repetir.pressed.connect(_ir.bind("res://nivel_01.tscn"))
	$Botones/Menu.grab_focus()

func _ir(escena: String) -> void:
	get_tree().change_scene_to_file(escena)
