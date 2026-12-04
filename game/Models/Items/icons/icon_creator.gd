extends Node3D

@onready var sub_viewport = $SubViewport
@onready var mesh_instance_3D = $SubViewport/Node3D/MeshInstance3D

@export var mesh_to_snapshot: ArrayMesh
@export var snapshot_name: String
@export var mesh_rotation_degrees: Vector3 = Vector3.ZERO

func _ready():
	mesh_instance_3D.mesh = mesh_to_snapshot
	mesh_instance_3D.rotation_degrees = mesh_rotation_degrees
	await get_tree().create_timer(0.5).timeout
	var image = sub_viewport.get_viewport().get_texture().get_image()
	var image_path = "Models/Items/icons/%s.png" % snapshot_name
	image.save_png(image_path)
	
