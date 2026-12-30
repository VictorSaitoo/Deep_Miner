class_name Inventory
extends RefCounted
## Mochila da expedição, limitada por peso (decisão 006). Tudo ou nada.

signal changed(item_id: StringName, amount: int)

var capacity: int = 100
var held: StringName = &""  # cristal no espaço portátil
var _items: Dictionary[StringName, int] = {}


## Um cristal por vez, se couber no peso.
func hold(consumable: ConsumableDefinition) -> bool:
	if held != &"" or current_weight() + consumable.weight > capacity:
		return false
	held = consumable.id
	return true


func current_weight() -> int:
	var total: int = ConsumableCatalog.find(held).weight if held != &"" else 0
	for item_id: StringName in _items:
		total += _items[item_id] * ItemCatalog.weight_of(item_id)
	return total


func can_add(item_id: StringName, amount: int) -> bool:
	return can_accept({item_id: amount})


func add(item_id: StringName, amount: int) -> bool:
	if not can_add(item_id, amount):
		return false
	_items[item_id] = count(item_id) + amount
	changed.emit(item_id, _items[item_id])
	return true


## Devolve quanto foi de fato removido.
func remove(item_id: StringName, amount: int) -> int:
	var taken: int = mini(amount, count(item_id))
	if taken <= 0:
		return 0
	_items[item_id] = count(item_id) - taken
	changed.emit(item_id, _items[item_id])
	return taken


## O drop inteiro cabe? Item sem peso válido é recusado.
func can_accept(drops: Dictionary[StringName, int]) -> bool:
	var extra: int = 0
	for item_id: StringName in drops:
		if ConsumableCatalog.find(item_id) != null:
			continue  # cristal nunca é recusado: se não couber, ativa na hora
		var weight: int = ItemCatalog.weight_of(item_id)
		if weight <= 0 or drops[item_id] <= 0:
			return false
		extra += weight * drops[item_id]
	return current_weight() + extra <= capacity


func count(item_id: StringName) -> int:
	return _items.get(item_id, 0)
