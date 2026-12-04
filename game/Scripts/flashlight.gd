extends ItemDataEquip
class_name FlashLight

func use(target) -> void:
	target.toggle_flashlight()
