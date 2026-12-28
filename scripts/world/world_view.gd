class_name WorldView
extends Node2D
## Desenha e dá colisão aos blocos de um WorldGrid.

const TILE: int = 16

var grid: WorldGrid = WorldGrid.new()
var _definitions: Dictionary[StringName, BlockDefinition] = {}
var _bodies: Dictionary[Vector2i, StaticBody2D] = {}


func add_block(definition: BlockDefinition, cell: Vector2i) -> void:
	remove_block(cell)
	_definitions[definition.id] = definition
	grid.place(definition, cell)
	var body: StaticBody2D = StaticBody2D.new()
	body.position = Vector2(cell * TILE) + Vector2.ONE * TILE / 2.0
	if definition.collision_enabled:
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2.ONE * TILE
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = shape
		body.add_child(collision)
	var visual: ColorRect = ColorRect.new()
	visual.position = -Vector2.ONE * TILE / 2.0
	visual.size = Vector2.ONE * (TILE - 1)  # 1 px de fresta separa os blocos
	visual.color = definition.color
	body.add_child(visual)
	add_child(body)
	_bodies[cell] = body


func remove_block(cell: Vector2i) -> void:
	if grid.remove(cell):
		_bodies[cell].queue_free()
		_bodies.erase(cell)


func refresh_block(cell: Vector2i) -> void:
	var state: BlockState = grid.get_block(cell)
	var definition: BlockDefinition = definition_of(state)
	var lost: float = 1.0 - state.current_health / definition.max_health
	var visual: ColorRect = _bodies[cell].get_child(-1)
	visual.color = definition.color.darkened(lost * 0.7)


func definition_of(state: BlockState) -> BlockDefinition:
	return _definitions[state.definition_id]
