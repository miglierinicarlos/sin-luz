extends Node2D

@export var identificador: String = "A"
@export var estado: bool = false

func _ready() -> void:
	actualizar()

func encender() -> void:
	estado = true
	actualizar()

func actualizar() -> void:
	$Sprite2D.frame = 1 if estado else 0
	$Luz.color = Color(0.46, 1.0, 0.72) if estado else Color(0.95, 0.63, 0.30)
	$Cartel.text = "%s: %s" % [identificador, "encendido" if estado else "apagado"]
