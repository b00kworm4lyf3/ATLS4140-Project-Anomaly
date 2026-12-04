extends Node3D

const InspectableScene = preload("res://inspectable.tscn")

@onready var player: CharacterBody3D = $CharacterBody3D
@onready var item_inventory: HotBar = $UI/InventoryInterface/ItemHotBar
@onready var tool_inventory: HotBar = $UI/InventoryInterface/ToolHotBar
@onready var inspect_overlay: CanvasLayer = $inspectOverlay
@onready var item_label: Label = $UI/ItemOrToolName
@onready var timer: Timer = $UI/Timer


func _ready() -> void:
	player.inspect_req.connect(inspect_overlay.open)
	item_inventory.set_inventory_data(player.inventory_data)
	tool_inventory.set_inventory_data(player.tool_data)
	item_inventory.slot_selected_name.connect(_show_item_name)
	tool_inventory.slot_selected_name.connect(_show_item_name)
	inspect_overlay.exit.connect(player.end_inspect)
	
func _unhandled_input(event: InputEvent) -> void:
	if !event.is_action_pressed("drop_item"):
		return
	var drop_index: int = item_inventory.start_index + item_inventory.selected_index
	var drop_slot: SlotData = player.inventory_data.grab_slot_data(drop_index)
	if(drop_slot != null):
		_on_inventory_interface_drop_slot_data(drop_slot)
	
func _show_item_name(item_name: String) -> void:
	if(item_name.is_empty()):
		item_label.hide()
		return
	item_label.text = item_name
	item_label.show()
	timer.start()
	await timer.timeout
	item_label.hide()

func _on_inventory_interface_drop_slot_data(slot_data: SlotData) -> void:
	var inspectable = InspectableScene.instantiate()
	inspectable.item_data = slot_data.item_data
	inspectable.curse = slot_data.curse
	inspectable.position = player.get_drop_position()
	add_child(inspectable)
