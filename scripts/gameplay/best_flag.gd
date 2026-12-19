## A flag on the hill at your best distance, so you can see what to beat.
class_name BestFlag
extends Node3D

const POLE_HEIGHT := 3.2
const FLAG_COLOR := Color(1.0, 0.8, 0.1)
const SIDE_OFFSET := -1.8
const WAVE_SPEED := 3.0
const WAVE_ANGLE := 0.25

@export var run: RunController
@export var hill: Hill

var _cloth := MeshInstance3D.new()
var _label := Label3D.new()


func _ready() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.05
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = POLE_HEIGHT
	pole.mesh = pole_mesh
	pole.position.y = POLE_HEIGHT / 2.0
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.95, 0.95, 0.95)
	pole.material_override = white
	add_child(pole)
	var cloth_mesh := PrismMesh.new()
	cloth_mesh.size = Vector3(0.7, 1.2, 0.03)
	cloth_mesh.left_to_right = 0.0
	_cloth.mesh = cloth_mesh
	_cloth.rotation.z = -PI / 2.0
	_cloth.position = Vector3(0.6, POLE_HEIGHT - 0.35, 0.0)
	var cloth_material := StandardMaterial3D.new()
	cloth_material.albedo_color = FLAG_COLOR
	cloth_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cloth.material_override = cloth_material
	var hinge := Node3D.new()
	hinge.name = "Hinge"
	add_child(hinge)
	hinge.add_child(_cloth)
	_label.font_size = 72
	_label.outline_size = 18
	_label.modulate = FLAG_COLOR
	_label.position.y = POLE_HEIGHT + 0.6
	add_child(_label)


func _process(_delta: float) -> void:
	visible = run.previous_best_m > 0
	var x := float(run.previous_best_m)
	position = Vector3(x, hill.profile.height_at(x), SIDE_OFFSET)
	_label.text = "Best: %d m" % run.previous_best_m
	var seconds := Time.get_ticks_msec() / 1000.0
	($Hinge as Node3D).rotation.y = sin(seconds * WAVE_SPEED) * WAVE_ANGLE
