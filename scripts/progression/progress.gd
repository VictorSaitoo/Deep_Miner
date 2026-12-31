class_name Progress
extends RefCounted
## O que é permanente: itens protegidos, melhorias e recorde. A gravação fica no SaveService.

var storage: Dictionary[StringName, int] = {}
var upgrades: Dictionary[StringName, int] = {}  # id -> nível
var max_depth: int = 0
var forges: Array[Dictionary] = []  # trabalhos em andamento (ver Forge)
var elevator_found: bool = false
var mine: Dictionary = {}  # a mina atual, como está no save (ver MineSave); vazia = criar outra

var bank: int:  # cobre protegido
	get:
		return stored(&"copper")
	set(value):
		storage[&"copper"] = value
var bank_iron: int:
	get:
		return stored(&"iron")
	set(value):
		storage[&"iron"] = value
var pickaxe_level: int:
	get:
		return level(&"copper_pickaxe")
	set(value):
		upgrades[&"copper_pickaxe"] = value
var has_boots: bool:
	get:
		return level(&"boots") > 0
	set(value):
		upgrades[&"boots"] = 1 if value else 0


func stored(item_id: StringName) -> int:
	return storage.get(item_id, 0)


func level(upgrade_id: StringName) -> int:
	return upgrades.get(upgrade_id, 0)


func deposit(inventory: Inventory) -> void:
	for item_id: StringName in ItemCatalog.ids():
		storage[item_id] = stored(item_id) + inventory.remove(item_id, inventory.count(item_id))


## Derrota: perde tudo o que carrega, ou menos com o amuleto (arredonda contra o jogador).
func apply_defeat(inventory: Inventory) -> Dictionary[StringName, int]:
	var lost: Dictionary[StringName, int] = {}
	for item_id: StringName in ItemCatalog.ids():
		lost[item_id] = inventory.remove(item_id, ceili(inventory.count(item_id) * stat(&"amulet")))
	return lost


func can_pay(cost: Dictionary) -> bool:
	return cost.keys().all(func(item_id: StringName) -> bool: return stored(item_id) >= cost[item_id])


func _pay(cost: Dictionary) -> void:
	for item_id: StringName in cost:
		storage[item_id] = stored(item_id) - cost[item_id]


## Feito na hora, sem forja (a bússola).
func craft(recipe: RecipeDefinition) -> bool:
	if not recipe.is_valid() or recipe.seconds > 0.0 or not can_pay(recipe.inputs):
		return false
	_pay(recipe.inputs)
	storage[recipe.output] = stored(recipe.output) + 1
	return true


## O elevador só pode ser consertado depois de encontrado.
func is_offered(upgrade: UpgradeDefinition) -> bool:
	return upgrade.id != &"elevator" or elevator_found


func can_buy(upgrade: UpgradeDefinition) -> bool:
	if not is_offered(upgrade):
		return false
	if not upgrade.is_valid() or UpgradeCatalog.find(upgrade.id) == null or level(upgrade.id) >= upgrade.max_level():
		return false
	return can_pay(upgrade.costs[level(upgrade.id)])


func buy(upgrade: UpgradeDefinition) -> bool:
	if not can_buy(upgrade):
		return false
	_pay(upgrade.costs[level(upgrade.id)])
	upgrades[upgrade.id] = level(upgrade.id) + 1
	return true


func stat(upgrade_id: StringName) -> float:
	return UpgradeCatalog.find(upgrade_id).values[level(upgrade_id)]


func capacity() -> int:
	return int(stat(&"backpack"))


func damage_per_second() -> float:
	return stat(&"copper_pickaxe")


## height em blocos, desde o ponto mais alto.
func fall_damage(height: float) -> int:
	return roundi(FallDamage.for_height(height) * stat(&"boots"))
