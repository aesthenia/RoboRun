extends Camera3D

var strength := 0.0
var duration := 0.0
var left := 0.0


func shake(amount: float, time: float) -> void:
	if amount >= strength * (left / maxf(duration, 0.001)):
		strength = amount
		duration = time
		left = time


func _process(delta: float) -> void:
	if left <= 0.0:
		h_offset = 0.0
		v_offset = 0.0
		return
	left -= delta
	var k := maxf(left / duration, 0.0)
	h_offset = randf_range(-1.0, 1.0) * strength * k * k
	v_offset = randf_range(-1.0, 1.0) * strength * k * k
