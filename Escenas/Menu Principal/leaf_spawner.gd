extends Node2D

@export var leaf_count: int = 80
@export var spawn_area: Vector2 = Vector2(1024, 600)
@export var fall_speed_min: float = 30.0
@export var fall_speed_max: float = 120.0
@export var wind_strength: float = 40.0
@export var rotation_speed_max: float = 2.0
@export var quad_size: Vector2 = Vector2(19, 19)

var velocities := []
var rotations := []
var multimesh := MultiMesh.new()

func _ready():
	randomize()

	var quad := QuadMesh.new()
	quad.size = quad_size

	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.mesh = quad
	multimesh.instance_count = leaf_count

	$MultiMeshInstance2D.multimesh = multimesh

	velocities.resize(leaf_count)
	rotations.resize(leaf_count)

	for i in range(leaf_count):
		_reset_leaf(i, true)


func _reset_leaf(i: int, initial: bool=false) -> void:
	var x = randf() * spawn_area.x

	var y = randf_range(-spawn_area.y * 0.5, spawn_area.y * 0.5) if initial \
		else randf_range(-spawn_area.y, -20.0)

	var pos = Vector2(x, y)

	var ang = randf_range(-PI, PI)
	var transform = Transform2D(ang, pos)
	multimesh.set_instance_transform_2d(i, transform)

	velocities[i] = randf_range(fall_speed_min, fall_speed_max)
	rotations[i] = randf_range(-rotation_speed_max, rotation_speed_max)


func _process(delta: float) -> void:
	var t_ms = Time.get_ticks_msec()
	var t = float(t_ms) * 0.001

	for i in range(leaf_count):
		var tr = multimesh.get_instance_transform_2d(i)
		var pos = tr.origin

		pos.y += velocities[i] * delta
		pos.x += sin(t + float(i) * 0.3) * wind_strength * delta
		pos.y += sin(t * 4.0 + float(i)) * (3.0 * (velocities[i] / fall_speed_max)) * delta

		tr = tr.rotated(rotations[i] * delta)
		tr.origin = pos
		multimesh.set_instance_transform_2d(i, tr)

		if pos.y > spawn_area.y + 100:
			_reset_leaf(i, false)
