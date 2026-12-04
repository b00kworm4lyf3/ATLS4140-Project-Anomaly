extends PanelContainer

signal hot_bar_use(index: int)

const Slot = preload("res://Inventory/slot.tscn")

@export var start_index: int = 0
@export var end_index: int = 5
@export var selection_keys: Array[Key] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]
@export var vertical : bool

var selected_index: int = 0
var inventory_data_reference: InventoryData

@onready var box_container: BoxContainer = $MarginContainer/BoxContainer

func _ready() -> void:
	box_container.vertical = vertical

#func _unhandled_key_input(event: InputEvent) -> void:
	#if not event.is_pressed() or event.is_echo():
		#return
		#
	#var key_position = selection_keys.find(event.keycode)
	#if key_position != -1 and key_position < h_box_container.get_child_count():
		#select_slot(key_position)
	
#func select_slot(local_index: int) -> void:
	#selected_index = local_index
	#update_slot_selected()
	#slot_selected.emit(start_index + selected_index)

func set_inventory_data(inventory_data: InventoryData) -> void:
		inventory_data.inventory_updated.connect(populate_hot_bar)
		populate_hot_bar(inventory_data)
		hot_bar_use.connect(inventory_data.use_data_slot)
		

func populate_hot_bar(inventory_data: InventoryData) -> void:
	for child in box_container.get_children():
			child.queue_free()
		
	for slot_data in inventory_data.slot_datas.slice(start_index, end_index):
		var slot = Slot.instantiate()
		box_container.add_child(slot)
		
		if slot_data:
			slot.set_slot_data(slot_data)
			
#func update_slot_selected() -> void:
	#var slots = h_box_container.get_children()
	#for i in range(slots.size()):
		#slots[i].modulate = 
