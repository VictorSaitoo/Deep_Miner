class_name CrystalBuffs
extends RefCounted
## Efeitos ativos. Usar o mesmo cristal de novo reinicia o tempo; não acumula força.

var _remaining: Dictionary[StringName, float] = {}


func activate(consumable: ConsumableDefinition) -> void:
	_remaining[consumable.id] = consumable.duration


func tick(delta: float) -> void:
	for id: StringName in _remaining.keys():
		_remaining[id] -= delta
		if _remaining[id] <= 0.0:
			_remaining.erase(id)


func clear() -> void:
	_remaining.clear()


func speed() -> float:
	return _product(&"speed_factor")


func jump() -> float:
	return _product(&"jump_factor")


func mining() -> float:
	return _product(&"mining_factor")


func fall() -> float:
	return _product(&"fall_factor")


func describe() -> String:
	var parts: PackedStringArray = []
	for id: StringName in _remaining:
		parts.append("%s %ds" % [ConsumableCatalog.find(id).display_name, ceili(_remaining[id])])
	return ", ".join(parts)


func _product(property: StringName) -> float:
	var result: float = 1.0
	for id: StringName in _remaining:
		result *= float(ConsumableCatalog.find(id).get(property))
	return result
