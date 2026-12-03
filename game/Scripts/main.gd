extends Node3D

const PickUp = preload("res://Models/pick_up/pick_up.tscn")

@onready var player: CharacterBody3D = $CharacterBody3D
@onready var item_inventory: PanelContainer = $UI/InventoryInterface/ItemHotBar
@onready var tool_inventory: PanelContainer = $UI/InventoryInterface/ToolHotBar
@onready var inspect_overlay: CanvasLayer = $inspectOverlay


func _ready() -> void:
	player.inspect_req.connect(inspect_overlay.open)
	item_inventory.set_inventory_data(player.inventory_data)
	tool_inventory.set_inventory_data(player.tool_data)
	inspect_overlay.exit.connect(player.end_inspect)

func _on_inventory_interface_drop_slot_data(slot_data: SlotData) -> void:
	var pick_up = PickUp.instantiate()
	pick_up.slot_data = slot_data
	pick_up.position = player.get_drop_position()
	add_child(pick_up)
