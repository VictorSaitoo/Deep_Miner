class_name MiningController
extends Node
## Aplica a ferramenta no bloco apontado enquanto o botão está pressionado.

signal tool_rejected(level: int)  # nível de picareta que o bloco pede
signal unbreakable_struck(block_id: StringName, cell: Vector2i)
signal cargo_refused
signal block_destroyed
signal block_struck
signal block_mined(block_id: StringName, cell: Vector2i)
signal item_collected(item_id: StringName, amount: int)
signal dynamite_struck(cell: Vector2i, fuse: float)
signal crystal_collected(crystal: ConsumableDefinition)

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
		player.global_position, aim, tool_level, damage_per_second * delta, _rng, inventory.can_accept)
	if result == MiningRules.Result.DAMAGED:
		world.refresh_block(cell)
		block_struck.emit()
	elif result == MiningRules.Result.DESTROYED:
		world.remove_block(cell)
		block_destroyed.emit()
		block_mined.emit(block.definition_id, cell)
		for item_id: StringName in block.drops:
			var crystal: ConsumableDefinition = ConsumableCatalog.find(item_id)
			if crystal != null:
				crystal_collected.emit(crystal)
			elif inventory.add(item_id, block.drops[item_id]):
				item_collected.emit(item_id, block.drops[item_id])
	elif result == MiningRules.Result.IGNITED:
		dynamite_struck.emit(cell, world.definition_of(block).fuse_time)
	elif result == MiningRules.Result.CARGO_REFUSED:
		cargo_refused.emit()
	elif result == MiningRules.Result.INSUFFICIENT_TOOL:
		tool_rejected.emit(world.definition_of(block).minimum_tool_level)
	elif result == MiningRules.Result.UNBREAKABLE:
		unbreakable_struck.emit(block.definition_id, cell)
	return result
