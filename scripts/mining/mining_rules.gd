class_name MiningRules
extends RefCounted
## Dano em blocos e sorteio de drops, sem nós.

const DAMAGE_PER_SECOND: float = 4.0  # ferramenta inicial
const TOOL_ID: StringName = &"pickaxe"

enum Result { NO_TARGET, OUT_OF_RANGE, BLOCKED, INSUFFICIENT_TOOL, INVALID_DAMAGE, DAMAGED, DESTROYED, CARGO_REFUSED, IGNITED, UNBREAKABLE }


static func tool_can_mine(definition: BlockDefinition, tool_id: StringName, level: int) -> bool:
	var right_tool: bool = definition.required_tool_id == &"" or definition.required_tool_id == tool_id
	return right_tool and level >= definition.minimum_tool_level


## Valida e aplica um golpe. Em DESTROYED, quem chama remove o bloco e entrega block.drops.
## Se accepts recusar a carga, o golpe final não acontece e o sorteio fica guardado.
static func strike(grid: WorldGrid, definition_of: Callable, origin: Vector2, aim: Vector2,
		tool_level: int, amount: float, rng: RandomNumberGenerator, accepts: Callable) -> Result:
	match BlockTargeting.evaluate(grid, origin, aim):
		BlockTargeting.Result.NO_BLOCK:
			return Result.NO_TARGET
		BlockTargeting.Result.OUT_OF_RANGE:
			return Result.OUT_OF_RANGE
		BlockTargeting.Result.BLOCKED:
			return Result.BLOCKED
	var block: BlockState = grid.get_block(BlockTargeting.cell_at(aim))
	if block.is_destroyed:
		return Result.NO_TARGET
	if definition_of.call(block).unbreakable:
		return Result.UNBREAKABLE
	if not tool_can_mine(definition_of.call(block), TOOL_ID, tool_level):
		return Result.INSUFFICIENT_TOOL
	if not is_finite(amount) or amount <= 0.0:
		return Result.INVALID_DAMAGE
	if definition_of.call(block).fuse_time > 0.0:
		return Result.IGNITED
	if amount >= block.current_health:
		if not block.drops_rolled:
			block.drops = roll_drops(definition_of.call(block), rng)
			block.drops_rolled = true
		if not accepts.call(block.drops):
			return Result.CARGO_REFUSED
	return Result.DESTROYED if damage(block, amount) else Result.DAMAGED


## Devolve true quando o golpe destrói o bloco.
static func damage(block: BlockState, amount: float) -> bool:
	if block.is_destroyed or not is_finite(amount) or amount <= 0.0:
		return false
	block.current_health = maxf(block.current_health - amount, 0.0)
	block.is_destroyed = block.current_health <= 0.0
	return block.is_destroyed


static func roll_drops(definition: BlockDefinition, rng: RandomNumberGenerator) -> Dictionary[StringName, int]:
	var result: Dictionary[StringName, int] = {}
	for entry: DropEntry in definition.drops:
		if entry == null or not entry.is_valid():
			push_error("Drop inválido no bloco '%s'" % definition.id)
			continue
		if rng.randf() <= entry.chance:
			result[entry.item_id] = result.get(entry.item_id, 0) + entry.roll(rng)
	return result
