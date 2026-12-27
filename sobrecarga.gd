extends "res://robot.gd"
## Jefe final: el transformador del barrio con vida propia.
## Una térmica lo hace caer; en el piso queda aturdido y recién ahí la llave lo lastima.
signal golpeado(restantes: int)
signal derrotado
signal recuperado
enum {FLOTA, CARGA, CAE, ATURDIDO, SUBE}
const GOLPES := 3
const ALTURA := 392.0
const PISO := 500.0
const TIEMPO_ATURDIDO := 5.5
const Rayo := preload("res://rayo.gd")
const Chispa := preload("res://chispa_piso.gd")
var estado: int = FLOTA
var reloj: float = 2.5
var restantes: int = GOLPES
var turno: int = 0

func _ready() -> void:
	alcance_extra = 20.0
	var plano := CanvasItemMaterial.new()
	plano.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = plano

func _physics_process(delta: float) -> void:
	if not activo:
		return
	tiempo += delta
	reloj -= delta
	match estado:
		FLOTA:
			position = Vector2(inicio + 26.0 * sin(tiempo * 0.9), ALTURA + 5.0 * sin(tiempo * 2.0))
			if reloj <= 0.0:
				estado = CARGA
				reloj = 0.6
		CARGA:
			if reloj <= 0.0:
				_atacar()
				estado = FLOTA
				reloj = 1.7 + 0.35 * restantes
		CAE:
			position.y = move_toward(position.y, PISO, 260.0 * delta)
			if position.y >= PISO:
				estado = ATURDIDO
				reloj = TIEMPO_ATURDIDO
		ATURDIDO:
			if reloj <= 0.0:
				_subir()
		SUBE:
			position.y = move_toward(position.y, ALTURA, 120.0 * delta)
			if position.y <= ALTURA:
				estado = FLOTA
				reloj = 1.5
				recuperado.emit()
	$Luz.energy = 0.4 if vulnerable() else (1.5 if estado == CARGA else 1.0)
	queue_redraw()

func vulnerable() -> bool:
	return estado == ATURDIDO

func _subir() -> void:
	estado = SUBE

func _atacar() -> void:
	var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
	turno += 1
	var ataques := get_parent().get_parent().get_node("Ataques")
	if turno % 2 == 1:
		# Cuanto más golpeado, más rayos; siempre queda lugar entre uno y otro.
		var separaciones: Array = [[0.0, 130.0], [0.0, -120.0, 120.0], [0.0, -110.0, 110.0, 220.0]][GOLPES - restantes]
		for s in separaciones:
			var rayo := Rayo.new()
			rayo.position = Vector2(clampf(jugador.position.x + s, 20.0, 880.0), 530.0)
			ataques.add_child(rayo)
	else:
		for lado in [-1.0, 1.0]:
			var chispa := Chispa.new()
			chispa.position = Vector2(inicio + lado * 20.0, 518.0)
			chispa.velocidad = lado * (120.0 + 15.0 * (GOLPES - restantes))
			ataques.add_child(chispa)
	jugador._sfx("rele", -8.0)

## Lo llama el nivel cuando se baja una térmica.
func cortocircuito() -> void:
	estado = CAE
	for ataque in get_parent().get_parent().get_node("Ataques").get_children():
		ataque.queue_free()

func deshabilitar(restaurado: bool = false) -> bool:
	if not activo:
		return false
	if not vulnerable():
		return false
	restantes -= 1
	golpeado.emit(restantes)
	if restantes > 0:
		var jugador: Node2D = get_tree().get_first_node_in_group("jugador")
		jugador._sfx("fusible", -4.0)
		jugador.mensaje.emit("¡Le diste! Faltan %d." % restantes if restantes > 1 else "¡Le diste! Falta uno.")
		_subir()
		return false
	activo = false
	set_physics_process(false)
	derrotado.emit()
	return true

func _draw() -> void:
	var aturdido := estado == ATURDIDO or estado == CAE
	var color: Color = [Color("#ff6a4a"), Color("#ffb03a"), Color("#5cd0ff")][clampi(restantes - 1, 0, 2)]
	if aturdido:
		color = Color("#7f93a0")
	draw_circle(Vector2.ZERO, 40.0, Color(color, 0.13))
	draw_circle(Vector2.ZERO, 33.0, Color(color, 0.22))
	# Cuerpo de rayos: ondula despacio, sin destellos.
	var borde := PackedVector2Array()
	for k in range(24):
		var r := (28.0 if k % 2 == 0 else 20.0) + 3.0 * sin(tiempo * 4.0 + k * 1.7)
		borde.append(Vector2.from_angle(k * TAU / 24.0 + tiempo * 0.25) * r)
	draw_colored_polygon(borde, color)
	draw_circle(Vector2.ZERO, 19.0, color.lightened(0.55))
	var tinta := Color("#141a2a")
	if aturdido:
		for x in [-8.0, 8.0]:
			draw_line(Vector2(x - 4, -8), Vector2(x + 4, 0), tinta, 2.0)
			draw_line(Vector2(x + 4, -8), Vector2(x - 4, 0), tinta, 2.0)
		draw_arc(Vector2(0, 12), 5.0, PI, TAU, 10, tinta, 2.0)
	else:
		for s in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([Vector2(3 * s, -3), Vector2(13 * s, -9), Vector2(12 * s, 2), Vector2(5 * s, 3)]), tinta)
		var boca := 7.0 if estado == CARGA else 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(-10, 7), Vector2(-5, 9), Vector2(0, 7), Vector2(5, 9), Vector2(10, 7), Vector2(6, 9 + boca), Vector2(-6, 9 + boca)]), tinta)
