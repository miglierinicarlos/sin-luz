extends "res://robot.gd"
## Centinela EPAC-04. Blindado de frente: embiste, choca, queda mareado y ahí se le pega por atrás.
signal golpeado(restantes: int)
signal derrotado
enum {PATRULLA, AVISO, EMBESTIDA, MAREADO}
const GOLPES := 3
const TIEMPO_AVISO := 0.75
const TIEMPO_MAREO := 2.8
const RAPIDEZ_EMBESTIDA := 205.0
var estado: int = PATRULLA
var reloj: float = 1.0
var restantes: int = GOLPES
var protegido: float = 0.0

func _ready() -> void:
	alcance_extra = 16.0

func _cambiar(nuevo: int, duracion: float) -> void:
	estado = nuevo
	reloj = duracion

func _physics_process(delta: float) -> void:
	if not activo:
		return
	tiempo += delta
	reloj -= delta
	protegido = maxf(0.0, protegido - delta)
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return
	var en_sala := absf(jugador.global_position.x - inicio) < amplitud + 32.0 and jugador.global_position.y > 540.0
	match estado:
		PATRULLA:
			if en_sala:
				presentar("Centinela EPAC-04: blindado. Hacelo chocar y pegale por atrás.")
				if reloj <= 0.0:
					var lado := signf(jugador.global_position.x - global_position.x)
					direccion = lado if lado != 0.0 else direccion
					_cambiar(AVISO, TIEMPO_AVISO)
			if estado == PATRULLA and _avanzar(rapidez * delta):
				direccion = -direccion
		AVISO:
			if reloj <= 0.0:
				_cambiar(EMBESTIDA, 0.0)
		EMBESTIDA:
			if _avanzar((RAPIDEZ_EMBESTIDA + 15.0 * (GOLPES - restantes)) * delta):
				_cambiar(MAREADO, TIEMPO_MAREO)
				jugador._sfx("blindaje", -4.0)
		MAREADO:
			if reloj <= 0.0:
				_cambiar(PATRULLA, 0.9)
				direccion = -direccion
	$Sprite2D.flip_h = direccion < 0.0
	$Sprite2D.frame = 4 if estado == MAREADO else (5 if estado == AVISO else int(tiempo * (16.0 if estado == EMBESTIDA else 6.0)) % 2)
	$Luz.color = Color(1.0, 0.85, 0.4) if estado == MAREADO else Color(1.0, 0.35, 0.25)
	$Luz.energy = 1.4 if estado == AVISO or estado == EMBESTIDA else 0.8
	if estado != MAREADO and protegido <= 0.0:
		danar_contacto()

## Avanza y devuelve true si llegó a la pared.
func _avanzar(paso: float) -> bool:
	var destino := position.x + paso * direccion
	position.x = clampf(destino, inicio - amplitud, inicio + amplitud)
	return absf(destino - inicio) >= amplitud

func deshabilitar(restaurado: bool = false) -> bool:
	if not activo or restaurado:
		return super(restaurado)
	if protegido > 0.0:
		return false
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	if (jugador.global_position.x - global_position.x) * direccion > 0.0:
		jugador._sfx("blindaje", -2.0)
		jugador.mensaje.emit("¡Clanc! De frente tiene blindaje. Pegale por atrás.")
		return false
	restantes -= 1
	protegido = 0.9
	golpeado.emit(restantes)
	jugador._sfx("fusible", -5.0)
	if restantes <= 0:
		derrotado.emit()
		return super()
	jugador.mensaje.emit("¡Le diste! Faltan %d." % restantes if restantes > 1 else "¡Le diste! Falta uno.")
	if estado == MAREADO:
		# Un golpe por choque: se recupera, pero deja tiempo para alejarse.
		reloj = 0.9
		protegido = 1.5
	return false
