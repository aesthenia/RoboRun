extends Node

signal enabled_changed(on: bool)
signal fps_toggled(on: bool)

const CFG: JuiceSettings = preload("res://data/juice.tres")
const FLASH_MATERIAL: ShaderMaterial = preload("res://shaders/hit_flash_material.tres")
const BURSTS := {
	"hit": preload("res://scenes/fx/hit.tscn"),
	"death": preload("res://scenes/fx/death.tscn"),
	"explosion": preload("res://scenes/fx/explosion.tscn"),
	"coin": preload("res://scenes/fx/coin.tscn"),
	"hurt": preload("res://scenes/fx/hurt.tscn"),
	"heal": preload("res://scenes/fx/heal.tscn"),
	"dust": preload("res://scenes/fx/dust.tscn"),
	"confetti": preload("res://scenes/fx/confetti.tscn"),
}

var enabled := true
var show_fps := false
var frozen := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().scene_changed.connect(_reset_time)


func set_enabled(on: bool) -> void:
	enabled = on
	enabled_changed.emit(on)


func set_show_fps(on: bool) -> void:
	show_fps = on
	fps_toggled.emit(on)


func burst(name: String, position: Vector3) -> void:
	if not enabled or get_tree().current_scene == null:
		return
	var p: Node3D = BURSTS[name].instantiate()
	p.position = position
	get_tree().current_scene.add_child(p)


func shake(strength: float, time: float) -> void:
	if not enabled:
		return
	var cam := get_viewport().get_camera_3d()
	if cam and cam.has_method("shake"):
		cam.shake(strength, time)


func shake_near(position: Vector3, strength: float, time: float, max_distance: float) -> void:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if p == null:
		return
	var k := 1.0 - p.global_position.distance_to(position) / max_distance
	if k > 0.0:
		shake(strength * k, time)


func hit_stop(time := -1.0) -> void:
	if not enabled or frozen or get_tree().paused:
		return
	frozen = true
	Engine.time_scale = 0.0
	await get_tree().create_timer(CFG.hit_stop_time if time < 0.0 else time, true, false, true).timeout
	_reset_time()


func _reset_time() -> void:
	Engine.time_scale = 1.0
	frozen = false


func make_flash_material(root: Node) -> ShaderMaterial:
	var mat: ShaderMaterial = FLASH_MATERIAL.duplicate()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		m.material_overlay = mat
	return mat


func flash(mat: ShaderMaterial, color := Color(1.6, 1.6, 1.6)) -> void:
	if mat == null or not enabled:
		return
	mat.set_shader_parameter("flash_color", color)
	mat.set_shader_parameter("flash_amount", 1.0)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tw.bind_node(get_tree().current_scene)
	tw.tween_interval(CFG.flash_hold)
	tw.tween_method(func(v): mat.set_shader_parameter("flash_amount", v), 1.0, 0.0, CFG.flash_fade)
