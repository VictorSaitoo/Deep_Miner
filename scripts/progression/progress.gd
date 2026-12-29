class_name Progress
extends RefCounted
## O que é permanente: cobre protegido, picareta e recorde. A gravação fica no SaveService.

const UPGRADE_COST: int = 15
const PICKAXE_DAMAGE: Array[float] = [4.0, 7.0]

var bank: int = 0
var pickaxe_level: int = 0
var max_depth: int = 0


func deposit(inventory: Inventory) -> void:
	var amount: int = inventory.count(&"copper")
	inventory.remove(&"copper", amount)
	bank += amount


## Derrota: perde metade do cobre carregado (arredonda contra o jogador).
func apply_defeat(inventory: Inventory) -> int:
	var lost: int = ceili(inventory.count(&"copper") / 2.0)
	inventory.remove(&"copper", lost)
	return lost


func buy_upgrade() -> bool:
	if pickaxe_level >= PICKAXE_DAMAGE.size() - 1 or bank < UPGRADE_COST:
		return false
	bank -= UPGRADE_COST
	pickaxe_level += 1
	return true


func damage_per_second() -> float:
	return PICKAXE_DAMAGE[pickaxe_level]
