extends Control

signal drop_slot_data(slot_data: SlotData)

var grabbed_slot_data: SlotData

@onready var tool_inventory: PanelContainer = $ToolHotBar
@onready var item_inventory: PanelContainer = $ItemHotBar

		
func set_item_inventory_data(inventory_data: InventoryData) -> void:
	item_inventory.set_inventory_data(inventory_data)
	
func set_tool_inventory_data(inventory_data: InventoryData) -> void:
	tool_inventory.set_inventory_data(inventory_data)
