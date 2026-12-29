class_name MiningController
extends Node
## Aplica a ferramenta no bloco apontado enquanto o botão está pressionado.

signal tool_rejected

var world: WorldView
var player: Node2D
var inventory: Inventory
var tool_level: int = 0
var damage_per_second: float = MiningRules.DAMAGE_PER_SECOND
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("mine"):
		mine_step(player.get_global_mouse_position(), delta)


func mine_step(aim: Vector2, delta: float) -> MiningRules.Result:
	var cell: Vector2i = BlockTargeting.cell_at(aim)
	var block: BlockState = world.grid.get_block(cell)
	var result: MiningRules.Result = MiningRules.strike(world.grid, world.definition_of,
		player.global_position, aim, tool_level, damage_per_second * delta)
	if result == MiningRules.Result.DAMAGED:
		world.refresh_block(cell)
	elif result == MiningRules.Result.DESTROYED:
		var definition: BlockDefinition = world.definition_of(block)
		world.remove_block(cell)
		var drops: Dictionary[StringName, int] = MiningRules.roll_drops(definition, _rng)
		for item_id: StringName in drops:
			inventory.add(item_id, drops[item_id])
	elif result == MiningRules.Result.INSUFFICIENT_TOOL:
		tool_rejected.emit()
	return result
