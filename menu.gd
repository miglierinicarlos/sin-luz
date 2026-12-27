extends Control
const Estilo = preload("res://estilo_ui.gd")
@onready var ajustes: Control = $AjustesPanel

func _ready() -> void:
	get_tree().paused = false
	theme = Estilo.tema()
	var partida := get_node("/root/Partida")
	$Botones/Continuar.visible = partida.hay_partida()
	$Botones/Continuar.text = "Continuar · Nivel %d" % partida.nivel
	$Botones/Continuar.pressed.connect(continuar)
	$Mejor.visible = partida.mejor > 0.0
	$Mejor.text = "Mejor tiempo: %s" % partida.texto_tiempo(partida.mejor)
	$Botones/Jugar.pressed.connect(iniciar)
	$Botones/Configurar.pressed.connect(_abrir_ajustes)
	$Botones/Salir.pressed.connect(func(): get_tree().quit())
	ajustes.cerrado.connect(_cerrar_ajustes)
	# En el navegador no hay ventana que cerrar.
	$Botones/Salir.visible = not OS.has_feature("web")
	($Botones/Continuar if partida.hay_partida() else $Botones/Jugar).grab_focus()

func continuar() -> void:
	get_tree().change_scene_to_file(get_node("/root/Partida").escena_guardada())

func iniciar() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://intro.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and ajustes.visible:
		ajustes.cerrar()
		get_viewport().set_input_as_handled()


func _abrir_ajustes() -> void:
	$Botones.hide()
	ajustes.abrir()

func _cerrar_ajustes() -> void:
	$Botones.show()
	$Botones/Configurar.grab_focus()
