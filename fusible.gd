extends Area2D
signal recuperado(id: int)

@export var id: int = 0
var tomado: bool = false
var tiempo: float = 0.0

func _ready() -> void:
	body_entered.connect(_al_entrar)

func _process(delta: float) -> void:
	tiempo += delta
	$Sprite2D.position.y = sin(tiempo * 2.8) * 2.0
	$Luz.energy = 0.8 + sin(tiempo * 2.8) * 0.10

func _al_entrar(body: Node2D) -> void:
	if tomado or not body.is_in_group("jugador"):
		return
	tomado = true
	hide()
	set_deferred("monitoring", false)
	set_process(false)
	recuperado.emit(id)
