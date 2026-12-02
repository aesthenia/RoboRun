class_name Enemy
extends AnimatableBody3D

signal hp_changed(hp: int, max_hp: int)
signal died

@export var stats: EnemyStats

var hp := 0
var flash_mat: ShaderMaterial
var max_hp: int:
	get:
		return stats.max_hp
var contact_damage: int:
	get:
		return stats.contact_damage


func _ready() -> void:
	hp = max_hp
	var m := get_node_or_null("Model")
	if m:
		flash_mat = Fx.make_flash_material(m)


func fx_point() -> Vector3:
	return global_position + Vector3.UP * 0.8


func take_hit(dmg: int) -> void:
	if hp <= 0:
		return
	hp = max(hp - dmg, 0)
	hp_changed.emit(hp, max_hp)
	flash()
	Fx.flash(flash_mat)
	Fx.burst("hit", fx_point())
	if hp <= 0:
		died.emit()
		on_death()
	else:
		on_hurt()


func on_hurt() -> void:
	Audio.play_at("boss_hit", global_position, -4.0)


func on_death() -> void:
	Audio.play_at("explosion", global_position)
	Fx.burst("death", fx_point())
	Fx.shake(Fx.CFG.shake_kill, Fx.CFG.shake_kill_time)
	Fx.hit_stop()
	queue_free()


func flash() -> void:
	var m := get_node_or_null("Model") as Node3D
	if m == null:
		return
	var tw := create_tween()
	tw.tween_property(m, "scale", m.scale * 0.85, 0.06)
	tw.tween_property(m, "scale", m.scale, 0.1)
