extends Area3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		GameManager.add_coin()
		Audio.play("pickup")
		Fx.burst("coin", global_position + Vector3.UP * 0.5)
		queue_free()
