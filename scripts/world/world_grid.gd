class_name WorldGrid
extends RefCounted
## Estado dos blocos, sem nós. A parte visual é reconstruída a partir daqui.

var _blocks: Dictionary[Vector2i, BlockState] = {}


func place(definition: BlockDefinition, cell: Vector2i) -> BlockState:
	var state: BlockState = BlockState.new()
	state.definition_id = definition.id
	state.grid_position = cell
	state.current_health = definition.max_health
	_blocks[cell] = state
	return state


func get_block(cell: Vector2i) -> BlockState:
	return _blocks.get(cell)


func remove(cell: Vector2i) -> bool:
	return _blocks.erase(cell)


func cells() -> Array[Vector2i]:
	return _blocks.keys()
