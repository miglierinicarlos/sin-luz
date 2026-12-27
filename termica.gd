extends Node2D
## Llave térmica de la calle: solo una está lista por vez.
var lista: bool = false

func preparar(valor: bool) -> void:
	lista = valor
	$Sprite2D.frame = 0 if valor else 1
	$Cartel.visible = valor
	$Luz.color = Color(1.0, 0.75, 0.35) if valor else Color(0.45, 0.6, 0.7)
	$Luz.energy = 1.0 if valor else 0.25
