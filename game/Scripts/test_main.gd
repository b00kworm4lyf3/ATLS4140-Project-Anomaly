extends Node3D

<<<<<<< HEAD
@export var player: CharacterBody3D
=======
@onready var player: CharacterBody3D = $Player
>>>>>>> cc9ed7e47bd10768268db5dcedbd74bcfbdd410d
@onready var inspect_overlay: CanvasLayer = $inspectOverlay


func _ready() -> void:
	player.inspect_req.connect(inspect_overlay.open)
	inspect_overlay.exit.connect(player.end_inspect)
