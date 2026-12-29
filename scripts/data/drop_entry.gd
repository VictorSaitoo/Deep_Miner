class_name DropEntry
extends Resource

@export var item_id: StringName
@export_range(0.0, 1.0) var chance: float = 1.0
@export_range(1, 999) var min_amount: int = 1
@export_range(1, 999) var max_amount: int = 1


func is_valid() -> bool:
	return item_id != &"" and chance >= 0.0 and chance <= 1.0 and min_amount >= 1 and max_amount >= min_amount
