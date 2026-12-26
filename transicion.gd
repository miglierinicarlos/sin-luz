extends CanvasLayer
## Fundido de entrada, puramente visual; no cambia tiempos de gameplay.
func _ready() -> void:
	layer = 30
	var velo := ColorRect.new()
	velo.color = Color(0.035, 0.055, 0.075, 1.0)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(velo)
	var tween := create_tween()
	tween.tween_property(velo, "color:a", 0.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(velo.queue_free)
