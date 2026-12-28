class_name Hud
extends CanvasLayer

var _label: Label = Label.new()


func setup(inventory: Inventory) -> void:
	_label.position = Vector2(20, 6)
	_label.add_theme_font_size_override("font_size", 10)
	_label.text = "Cobre: %d" % inventory.count(&"copper")
	add_child(_label)
	inventory.changed.connect(_on_changed)


func _on_changed(item_id: StringName, amount: int) -> void:
	if item_id == &"copper":
		_label.text = "Cobre: %d" % amount
