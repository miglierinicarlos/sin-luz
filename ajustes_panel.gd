extends Control
signal cerrado
const Estilo = preload("res://estilo_ui.gd")
@onready var ajustes: Node = get_node("/root/Ajustes")

func _ready() -> void:
	theme = Estilo.tema()
	for nombre in ["Master", "Efectos", "Ambiente", "Musica"]:
		var slider: HSlider = get_node("Panel/" + nombre)
		slider.value_changed.connect(_cambiar.bind(nombre))
	$Panel/Volver.pressed.connect(cerrar)
	hide()

func abrir() -> void:
	for nombre in ["Master", "Efectos", "Ambiente", "Musica"]:
		var slider: HSlider = get_node("Panel/" + nombre)
		slider.set_value_no_signal(ajustes.volumenes[nombre])
		get_node("Panel/" + nombre + "Valor").text = str(roundi(slider.value)) + "%"
	show()
	$Panel/Master.grab_focus()

func cerrar() -> void:
	hide()
	cerrado.emit()

func _cambiar(valor: float, nombre: String) -> void:
	ajustes.establecer(nombre, valor)
	get_node("Panel/" + nombre + "Valor").text = str(roundi(valor)) + "%"
