class_name MiningRules
extends RefCounted
## Dano em blocos e sorteio de drops, sem nós.

const DAMAGE_PER_SECOND: float = 4.0  # ferramenta inicial


## Devolve true quando o golpe destrói o bloco.
static func damage(block: BlockState, amount: float) -> bool:
	if block.is_destroyed:
		return false
	block.current_health = maxf(block.current_health - amount, 0.0)
	block.is_destroyed = block.current_health <= 0.0
	return block.is_destroyed


static func roll_drops(definition: BlockDefinition, rng: RandomNumberGenerator) -> Dictionary[StringName, int]:
	var result: Dictionary[StringName, int] = {}
	for entry: DropEntry in definition.drops:
		if rng.randf() <= entry.chance:
			result[entry.item_id] = result.get(entry.item_id, 0) + rng.randi_range(entry.min_amount, entry.max_amount)
	return result
