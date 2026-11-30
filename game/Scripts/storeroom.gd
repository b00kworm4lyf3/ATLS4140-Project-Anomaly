#extends Node3D
#
#const INSPECTABLE := preload("res://inspectable.tscn")
#
#@export var items: Array[ItemData]
#
#func _ready() -> void:
	#var spots := $ItemSpots.get_children()
	#for i in mini(items.size(), spots.size()):
		#var inspectable := INSPECTABLE.instantiate()
		#inspectable.item_data = items[i]
		#spots[i].add_child(inspectable)
