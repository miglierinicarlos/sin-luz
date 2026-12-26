extends Node
const ARCHIVO := "user://ajustes.cfg"
const BUSES := ["Master", "Efectos", "Ambiente", "Musica"]
var volumenes: Dictionary = {"Master": 100.0, "Efectos": 100.0, "Ambiente": 100.0, "Musica": 100.0}

func _ready() -> void:
	for nombre in BUSES:
		if AudioServer.get_bus_index(nombre) < 0:
			AudioServer.add_bus()
			var indice := AudioServer.bus_count - 1
			AudioServer.set_bus_name(indice, nombre)
			AudioServer.set_bus_send(indice, "Master")
	if DisplayServer.get_name() != "headless":
		var config := ConfigFile.new()
		if config.load(ARCHIVO) == OK:
			for nombre in BUSES:
				volumenes[nombre] = clampf(float(config.get_value("audio", nombre, 100.0)), 0.0, 100.0)
	for nombre in BUSES:
		establecer(nombre, volumenes[nombre], false)

func establecer(nombre: String, porcentaje: float, persistir: bool = true) -> void:
	if not volumenes.has(nombre):
		return
	porcentaje = clampf(porcentaje, 0.0, 100.0)
	volumenes[nombre] = porcentaje
	var indice := AudioServer.get_bus_index(nombre)
	AudioServer.set_bus_volume_db(indice, linear_to_db(maxf(porcentaje / 100.0, 0.0001)))
	if persistir and nombre == "Master":
		AudioServer.set_bus_mute(indice, false)
	if persistir and DisplayServer.get_name() != "headless":
		guardar()

func guardar() -> void:
	var config := ConfigFile.new()
	for nombre in BUSES:
		config.set_value("audio", nombre, volumenes[nombre])
	config.save(ARCHIVO)
