extends Node2D
## Sala de teste da Fase 2. Medidas em tiles. Será substituída pelo mundo gerado.

const TILE: int = 16
const DIRT: BlockDefinition = preload("res://resources/blocks/dirt.tres")
const STONE: BlockDefinition = preload("res://resources/blocks/stone.tres")
const COPPER: BlockDefinition = preload("res://resources/blocks/copper_ore.tres")
# Área de mineração: D = terra, S = pedra, C = cobre.
const MINE_ORIGIN: Vector2i = Vector2i(46, 30)
const MINE_ROWS: Array[String] = ["DDDDCDDSSDDD", "DSSDDDCCSSSD"]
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
	_add_mine()
	var factor: int = ViewScale.camera(get_viewport().get_visible_rect().size, 180.0)
	($Player/Camera as Camera2D).zoom = Vector2.ONE * factor


func _add_mine() -> void:
	var world: WorldView = WorldView.new()
	world.name = "World"
	add_child(world)
	var legend: Dictionary[String, BlockDefinition] = {"D": DIRT, "S": STONE, "C": COPPER}
	for y: int in MINE_ROWS.size():
		for x: int in MINE_ROWS[y].length():
			world.add_block(legend[MINE_ROWS[y][x]], MINE_ORIGIN + Vector2i(x, y))
	var highlight: TargetHighlight = TargetHighlight.new()
	highlight.world = world
	highlight.player = $Player
	add_child(highlight)
	var inventory: Inventory = Inventory.new()
	var mining: MiningController = MiningController.new()
	mining.name = "Mining"
	mining.world = world
	mining.player = $Player
	mining.inventory = inventory
	add_child(mining)
	var hud: Hud = Hud.new()
	add_child(hud)
	hud.setup(inventory)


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
	var visual: TextureRect = TextureRect.new()
	visual.texture = DIRT.texture if not one_way else preload("res://assets/sprites/world/platform.png")
	visual.stretch_mode = TextureRect.STRETCH_TILE
	visual.position = -size / 2.0
	visual.size = Vector2(size.x, visual.texture.get_height() if one_way else size.y)
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(visual)
	add_child(body)
