extends CanvasLayer
const Estilo = preload("res://estilo_ui.gd")

@onready var overlay: Control = $Overlay
@onready var ajustes: Control = $Overlay/AjustesPanel
@onready var confirmar: Control = $Overlay/Confirmacion
@onready var botones: Control = $Overlay/Panel/Botones

func _ready() -> void:
	overlay.theme = Estilo.tema()
	overlay.hide()
	confirmar.hide()
	botones.get_node("Continuar").pressed.connect(reanudar)
	botones.get_node("Configurar").pressed.connect(_abrir_ajustes)
	botones.get_node("Menu").pressed.connect(_confirmar_menu)
	confirmar.get_node("Cancelar").pressed.connect(_cancelar_menu)
	confirmar.get_node("Salir").pressed.connect(volver_menu)
	ajustes.cerrado.connect(_cerrar_ajustes)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		if ajustes.visible:
			ajustes.cerrar()
		elif confirmar.visible:
			_cancelar_menu()
		elif get_tree().paused:
			reanudar()
		else:
			pausar()
		get_viewport().set_input_as_handled()

func pausar() -> void:
	overlay.show()
	botones.show()
	get_tree().paused = true
	botones.get_node("Continuar").grab_focus()

func reanudar() -> void:
	overlay.hide()
	confirmar.hide()
	ajustes.hide()
	get_tree().paused = false

func _confirmar_menu() -> void:
	botones.hide()
	confirmar.show()
	confirmar.get_node("Cancelar").grab_focus()

func _cancelar_menu() -> void:
	confirmar.hide()
	botones.show()
	botones.get_node("Menu").grab_focus()

func volver_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")


func _abrir_ajustes() -> void:
	botones.hide()
	ajustes.abrir()

func _cerrar_ajustes() -> void:
	botones.show()
	botones.get_node("Configurar").grab_focus()
