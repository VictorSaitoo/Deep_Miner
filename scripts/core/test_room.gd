extends Node2D
## Sala de teste da Fase 2. Medidas em tiles. Será substituída pelo mundo gerado.

const TILE: int = 16
const SOLIDS: Array[Rect2i] = [
	Rect2i(0, 32, 60, 2), Rect2i(0, 0, 1, 32), Rect2i(59, 0, 1, 32),
	Rect2i(10, 30, 4, 2), Rect2i(16, 28, 4, 4), Rect2i(40, 31, 6, 1),
]
const PLATFORMS: Array[Rect2i] = [Rect2i(23, 26, 6, 1), Rect2i(31, 24, 6, 1)]


func _ready() -> void:
	for rect: Rect2i in SOLIDS:
		_add_block(rect, false)
	for rect: Rect2i in PLATFORMS:
		_add_block(rect, true)


func _add_block(tiles: Rect2i, one_way: bool) -> void:
	var size: Vector2 = Vector2(tiles.size * TILE)
	var body: StaticBody2D = StaticBody2D.new()
	body.position = Vector2(tiles.position * TILE) + size / 2.0
	body.collision_layer = 2 if one_way else 1
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.one_way_collision = one_way
	body.add_child(collision)
	var visual: ColorRect = ColorRect.new()
	visual.size = size if not one_way else Vector2(size.x, 4.0)
	visual.position = -size / 2.0
	visual.color = Color("8a5a3b") if not one_way else Color("b9925a")
	body.add_child(visual)
	add_child(body)
