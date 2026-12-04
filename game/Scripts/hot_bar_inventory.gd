extends PanelContainer
class_name HotBar

signal hot_bar_use(index: int)

const Slot = preload("res://Inventory/slot.tscn")

signal slot_selected_name(item_name: String)

@export var start_index: int = 0
@export var end_index: int = 5
@export var selection_keys: Array[Key] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]
@export var is_tool_slot: bool
@export var vertical : bool

var selected_index: int = 0
var inventory_data_reference: InventoryData

@onready var box_container: BoxContainer = $MarginContainer/BoxContainer

func _ready() -> void:
	box_container.vertical = vertical

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
		
	var key_position = selection_keys.find(event.keycode)
	if key_position != -1 and key_position < end_index - start_index:
		if  is_tool_slot:
			hot_bar_use.emit(start_index + key_position)
		select_slot(key_position)
	
func select_slot(local_index: int) -> void:
	selected_index = local_index
	update_slot_selected()
	if(inventory_data_reference.slot_datas[start_index + selected_index]):
		slot_selected_name.emit(inventory_data_reference.slot_datas[start_index + selected_index].item_data.name)
	else:
		slot_selected_name.emit("")

func set_inventory_data(inventory_data: InventoryData) -> void:
		inventory_data.inventory_updated.connect(populate_hot_bar)
		inventory_data_reference = inventory_data
		populate_hot_bar(inventory_data)
		hot_bar_use.connect(inventory_data.use_data_slot)
		

func populate_hot_bar(inventory_data: InventoryData) -> void:
	for child in box_container.get_children():
			box_container.remove_child(child)
			child.queue_free()
		
	for slot_data in inventory_data.slot_datas.slice(start_index, end_index):
		var slot = Slot.instantiate()
		box_container.add_child(slot)
		
		if slot_data:
			slot.set_slot_data(slot_data)
			
	update_slot_selected()
			
func update_slot_selected() -> void:
	var slots = box_container.get_children()
	for i in range(slots.size()):
		if(!is_tool_slot):
			slots[i].set_highlighted(i == selected_index)
