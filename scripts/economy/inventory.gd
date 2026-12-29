class_name Inventory
extends RefCounted
## Itens coletados, sem limite de capacidade no MVP (decisão 003).

signal changed(item_id: StringName, amount: int)

var _items: Dictionary[StringName, int] = {}


func add(item_id: StringName, amount: int) -> void:
	if item_id == &"" or amount <= 0:
		return
	_items[item_id] = count(item_id) + amount
	changed.emit(item_id, _items[item_id])


## Devolve quanto foi de fato removido.
func remove(item_id: StringName, amount: int) -> int:
	var taken: int = mini(amount, count(item_id))
	if taken <= 0:
		return 0
	_items[item_id] = count(item_id) - taken
	changed.emit(item_id, _items[item_id])
	return taken


## Ponto único de recusa de carga. Sem limite até a mochila (Etapa 13).
func can_accept(drops: Dictionary[StringName, int]) -> bool:
	return drops.values().all(func(amount: int) -> bool: return amount > 0)


func count(item_id: StringName) -> int:
	return _items.get(item_id, 0)
