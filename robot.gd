extends Area2D

@export var amplitud: float = 40.0
@export var rapidez: float = 35.0
@onready var inicio: float = position.x
var activo: bool = true
## Los robots anchos se alcanzan desde un poco más lejos.
var alcance_extra: float = 0.0
var direccion: float = 1.0
var tiempo: float = 0.0

func _physics_process(delta: float) -> void:
	if not activo:
		return
	tiempo += delta
	position.x += rapidez * direccion * delta
	if position.x >= inicio + amplitud:
		position.x = inicio + amplitud
		direccion = -1.0
	elif position.x <= inicio - amplitud:
		position.x = inicio - amplitud
		direccion = 1.0
	$Sprite2D.flip_h = direccion < 0.0
	$Sprite2D.frame = int(tiempo * 7.0) % 2
	danar_contacto()

func danar_contacto() -> void:
	for cuerpo in get_overlapping_bodies():
		if cuerpo.is_in_group("jugador"):
			cuerpo.recibir_dano(global_position.x)

## Explica el enemigo la primera vez que aparece en la partida.
static var presentados: Dictionary = {}
func presentar(texto: String) -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador != null and not presentados.has(texto):
		presentados[texto] = true
		jugador.mensaje.emit(texto)

func deshabilitar(restaurado: bool = false) -> bool:
	if not activo:
		return false
	activo = false
	$Sprite2D.frame = 3 if restaurado else 2
	$Luz.color = Color(0.4, 1, 0.7) if restaurado else Color(0.38, 0.43, 0.43)
	$Luz.energy = 0.55 if restaurado else 0.1
	set_deferred("monitoring", false)
	set_physics_process(false)
	return true
