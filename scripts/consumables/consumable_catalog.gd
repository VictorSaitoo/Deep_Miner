class_name ConsumableCatalog
extends RefCounted

const ALL: Array[ConsumableDefinition] = [
	preload("res://resources/consumables/crystal_impulse.tres"),
	preload("res://resources/consumables/crystal_mining.tres"),
]


static func find(consumable_id: StringName) -> ConsumableDefinition:
	for consumable: ConsumableDefinition in ALL:
		if consumable.id == consumable_id:
			return consumable
	return null
