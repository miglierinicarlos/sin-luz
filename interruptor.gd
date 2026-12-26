extends Node2D
## Corta la corriente de un canal durante unos segundos.
@export var agua: NodePath
@export var segundos: float = 6.0
@onready var canal: Node2D = get_node(agua)

func _ready() -> void:
	$Cartel.text = "CORTE %d s" % int(segundos)

func accionar() -> void:
	canal.cortar(segundos)

func _process(_delta: float) -> void:
	var cortada: bool = not canal.con_corriente()
	$Sprite2D.frame = 1 if cortada else 0
	$Luz.color = Color(0.45, 1.0, 0.7) if cortada else Color(1.0, 0.6, 0.3)
	$Barra.size.x = 40.0 * (1.0 if canal.apagada else canal.corte / canal.duracion)
