class_name Progress
extends RefCounted
## O que é permanente: cobre protegido, picareta e recorde. A gravação fica no SaveService.

const UPGRADE_COST: int = 15
const PICKAXE_DAMAGE: Array[float] = [4.0, 7.0]

const BOOTS_COST: int = 12  # ferro
const BOOTS_FACTOR: float = 0.6  # 40% menos dano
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


func buy_boots() -> bool:
	if has_boots or bank_iron < BOOTS_COST:
		return false
	bank_iron -= BOOTS_COST
	has_boots = true
	return true


func fall_damage(speed: float) -> int:
	var damage: int = FallDamage.for_speed(speed)
	return roundi(damage * BOOTS_FACTOR) if has_boots else damage


func buy_upgrade() -> bool:
	if pickaxe_level >= PICKAXE_DAMAGE.size() - 1 or bank < UPGRADE_COST:
		return false
	bank -= UPGRADE_COST
	pickaxe_level += 1
	return true


func damage_per_second() -> float:
	return PICKAXE_DAMAGE[pickaxe_level]
