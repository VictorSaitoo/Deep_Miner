class_name Progress
extends RefCounted
## O que é permanente: cobre protegido, picareta e recorde. A gravação fica no SaveService.

const PICKAXE_DAMAGE: Array[float] = [4.0, 7.0]

const BOOTS_FACTOR: float = 0.75  # 25% menos dano
const ITEMS: Array[StringName] = [&"copper", &"iron"]

var bank: int = 0  # cobre
var bank_iron: int = 0
var has_boots: bool = false
var pickaxe_level: int = 0
var max_depth: int = 0


func deposit(inventory: Inventory) -> void:
	bank += inventory.remove(&"copper", inventory.count(&"copper"))
	bank_iron += inventory.remove(&"iron", inventory.count(&"iron"))


## Derrota: perde metade de cada item carregado (arredonda contra o jogador).
func apply_defeat(inventory: Inventory) -> Dictionary[StringName, int]:
	var lost: Dictionary[StringName, int] = {}
	for item_id: StringName in ITEMS:
		lost[item_id] = inventory.remove(item_id, ceili(inventory.count(item_id) / 2.0))
	return lost


func fall_damage(speed: float) -> int:
	var damage: int = FallDamage.for_speed(speed)
	return roundi(damage * BOOTS_FACTOR) if has_boots else damage


func owns(upgrade_id: StringName) -> bool:
	if upgrade_id == &"copper_pickaxe":
		return pickaxe_level >= 1
	return upgrade_id == &"boots" and has_boots


func can_buy(upgrade: UpgradeDefinition) -> bool:
	if not upgrade.id in [&"copper_pickaxe", &"boots"] or owns(upgrade.id) or upgrade.cost <= 0:
		return false
	if upgrade.cost_item == &"copper":
		return bank >= upgrade.cost
	return upgrade.cost_item == &"iron" and bank_iron >= upgrade.cost


func buy(upgrade: UpgradeDefinition) -> bool:
	if not can_buy(upgrade):
		return false
	if upgrade.cost_item == &"copper":
		bank -= upgrade.cost
	else:
		bank_iron -= upgrade.cost
	if upgrade.id == &"boots":
		has_boots = true
	else:
		pickaxe_level = 1
	return true


func damage_per_second() -> float:
	return PICKAXE_DAMAGE[pickaxe_level]
