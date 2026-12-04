extends Node3D

@export var player: CharacterBody3D
@onready var inspect_overlay: CanvasLayer = $inspectOverlay


func _ready() -> void:
	player.inspect_req.connect(inspect_overlay.open)
	inspect_overlay.exit.connect(player.end_inspect)
