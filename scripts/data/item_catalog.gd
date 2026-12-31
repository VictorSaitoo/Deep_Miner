class_name ItemCatalog
extends RefCounted
## Itens do jogo. Um item novo é um .tres a mais nesta lista.

const ALL: Array[ItemDefinition] = [
	preload("res://resources/items/copper.tres"),
	preload("res://resources/items/iron.tres"),
	preload("res://resources/items/gold.tres"),
	preload("res://resources/items/coal.tres"),
	preload("res://resources/items/quartz.tres"),
	preload("res://resources/items/scrap.tres"),
	preload("res://resources/items/copper_ingot.tres"),
	preload("res://resources/items/iron_ingot.tres"),
	preload("res://resources/items/steel.tres"),
	preload("res://resources/items/gold_ingot.tres"),
]


static func ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for item: ItemDefinition in ALL:
		result.append(item.id)
	return result


## Zero quando o item é desconhecido ou não tem peso válido.
static func weight_of(item_id: StringName) -> int:
	for item: ItemDefinition in ALL:
		if item.id == item_id:
			return maxi(item.weight_per_unit, 0)
	return 0


static func find(item_id: StringName) -> ItemDefinition:
	for item: ItemDefinition in ALL:
		if item.id == item_id:
			return item
	return null


## Nome em minúsculas, para frases da interface.
static func label(item_id: StringName) -> String:
	for item: ItemDefinition in ALL:
		if item.id == item_id:
			return item.display_name.to_lower()
	return String(item_id)


static func describe(amounts: Dictionary) -> String:
	var parts: PackedStringArray = []
	for item_id: StringName in ids():
		if amounts.get(item_id, 0) > 0:
			parts.append("%d de %s" % [amounts[item_id], label(item_id)])
	return "nada" if parts.is_empty() else ", ".join(parts)
