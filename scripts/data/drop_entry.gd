class_name DropEntry
extends Resource

@export var item_id: StringName
@export_range(0.0, 1.0) var chance: float = 1.0
@export_range(1, 999) var min_amount: int = 1
@export_range(1, 999) var max_amount: int = 1

@export_range(0.0, 1.0) var rich_chance: float = 0.0  # bloco rico: solta rich_amount
@export_range(0, 999) var rich_amount: int = 0


func is_valid() -> bool:
	if rich_chance < 0.0 or rich_chance > 1.0 or (rich_chance > 0.0 and rich_amount < 1):
		return false
	return item_id != &"" and chance >= 0.0 and chance <= 1.0 and min_amount >= 1 and max_amount >= min_amount


func roll(rng: RandomNumberGenerator) -> int:
	if rich_chance > 0.0 and rng.randf() < rich_chance:
		return rich_amount
	return rng.randi_range(min_amount, max_amount)


## Linha da textura para esta quantidade: uma por quantidade, da menor para a maior.
func row(amount: int, rows: int) -> int:
	return clampi(amount - min_amount, 0, rows - 1)
