extends Node2D
## Cena principal: monta a mina gerada, a mineração e o HUD.

const TILE: int = 16
const SPAWN: Vector2 = Vector2(30 * TILE, WorldGenerator.SURFACE * TILE - 11)

@export var seed_value: int = 0  # 0 = sorteia uma seed

@onready var _player: CharacterBody2D = $Player


func _ready() -> void:
	if seed_value == 0:
		seed_value = randi_range(1, 999999)
	print("seed=%d gerador=v%d" % [seed_value, WorldGenerator.VERSION])
	_add_marker()
	var world: WorldView = WorldView.new()
	world.name = "World"
	add_child(world)
	var definitions: Dictionary[StringName, BlockDefinition] = {}
	for id: String in ["dirt", "stone", "copper_ore"]:
		definitions[StringName(id)] = load("res://resources/blocks/%s.tres" % id)
	var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value)
	for cell: Vector2i in cells:
		world.add_block(definitions[cells[cell]], cell)
	_add_bounds()

	_player.position = SPAWN
	var camera: Camera2D = _player.get_node("Camera")
	camera.limit_right = WorldGenerator.WIDTH * TILE
	camera.limit_bottom = WorldGenerator.HEIGHT * TILE

	var inventory: Inventory = Inventory.new()
	var mining: MiningController = MiningController.new()
	mining.world = world
	mining.player = _player
	mining.inventory = inventory
	add_child(mining)
	var highlight: TargetHighlight = TargetHighlight.new()
	highlight.world = world
	highlight.player = _player
	add_child(highlight)
	var hud: Hud = Hud.new()
	add_child(hud)
	hud.setup(inventory)
	var info: Label = Label.new()
	info.text = "Seed %d  |  R: voltar  N: nova mina" % seed_value
	info.position = Vector2(20, 20)
	info.add_theme_font_size_override("font_size", 8)
	hud.add_child(info)


# Atalhos provisórios, até o retorno da Fase 5.
func _unhandled_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_R:
		_player.position = SPAWN
		_player.velocity = Vector2.ZERO
	elif key.physical_keycode == KEY_N:
		get_tree().reload_current_scene()


func _add_marker() -> void:
	var marker: ColorRect = ColorRect.new()
	marker.position = Vector2(28 * TILE, (WorldGenerator.SURFACE - 3) * TILE)
	marker.size = Vector2(4 * TILE, 3 * TILE)
	marker.color = Color(0.3, 0.55, 0.6, 0.45)
	add_child(marker)


func _add_bounds() -> void:
	var w: float = WorldGenerator.WIDTH * TILE
	var h: float = WorldGenerator.HEIGHT * TILE
	for rect: Rect2 in [Rect2(-16, -64, 16, h + 80), Rect2(w, -64, 16, h + 80), Rect2(0, h, w, 16)]:
		var body: StaticBody2D = StaticBody2D.new()
		body.position = rect.get_center()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = rect.size
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
