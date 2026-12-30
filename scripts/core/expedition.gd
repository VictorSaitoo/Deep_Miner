extends Node2D
## Cena principal: monta a mina gerada, a mineração e o HUD.

const TILE: int = 16
const SPAWN: Vector2 = Vector2(WorldGenerator.WIDTH * TILE / 2.0, WorldGenerator.SURFACE * TILE - 11)

@export var seed_value: int = 0  # 0 = sorteia uma seed
@export var save_path: String = "user://save.json"

@export var show_help: bool = true

const MAX_HEALTH: int = 100
const CAMERA_ZOOM: float = 1.5  # um upgrade futuro pode afastar
static var _help_shown: bool = false
static var _carry_over: StringName = &""  # cristal escolhido que segue para a mina nova

var health: int = MAX_HEALTH
var progress: Progress
var inventory: Inventory = Inventory.new()
var _mining: MiningController = MiningController.new()
var _hud: Hud = Hud.new()
var _saves: SaveService
var _world: WorldView = WorldView.new()
var _stats: Label = Label.new()
var _fog: FogOfWar = FogOfWar.new()
var _buffs: CrystalBuffs = CrystalBuffs.new()
var _shop: ShopPanel = ShopPanel.new()
var _saved_depth: int = 0
var _inside_base: bool = true  # começo, mina nova e renascimento já são dentro

@onready var _player: CharacterBody2D = $Player


func _ready() -> void:
	if seed_value == 0:
		seed_value = randi_range(1, 999999)
	print("seed=%d gerador=v%d" % [seed_value, WorldGenerator.VERSION])
	_add_cave_wall()
	_add_marker()
	var world: WorldView = _world
	world.name = "World"
	world.chunked = true
	world.occluders = true
	add_child(world)
	var definitions: Dictionary[StringName, BlockDefinition] = {}
	for id: String in ["dirt", "stone", "copper_ore", "iron_ore", "coal_ore", "quartz_ore", "impulse_crystal", "mining_crystal"]:
		definitions[StringName(id)] = load("res://resources/blocks/%s.tres" % id)
	var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value)
	for cell: Vector2i in cells:
		world.add_block(definitions[cells[cell]], cell)
	_add_bounds()
	_add_base_platform()

	_player.position = SPAWN
	_world.focus(_view_center())
	var camera: Camera2D = _player.get_node("Camera")
	camera.zoom = Vector2.ONE * CAMERA_ZOOM
	_player.z_index = 6
	camera.limit_right = WorldGenerator.WIDTH * TILE
	camera.limit_bottom = WorldGenerator.HEIGHT * TILE

	_saves = SaveService.new(save_path)
	progress = _saves.load_progress()
	_saved_depth = progress.max_depth
	_mining.tool_level = progress.pickaxe_level
	_mining.tool_rejected.connect(func() -> void: _hud.notify("Precisa da picareta de cobre."))
	_mining.world = world
	_mining.player = _player
	_mining.inventory = inventory
	inventory.capacity = progress.capacity()
	_mining.cargo_refused.connect(func() -> void: _hud.notify("Mochila cheia: não cabe. Volte à base."))
	_mining.damage_per_second = progress.damage_per_second()
	inventory.held = _carry_over
	_carry_over = &""
	_mining.crystal_collected.connect(_on_crystal_collected)
	add_child(_mining)
	_player.landed.connect(_on_landed)
	var highlight: TargetHighlight = TargetHighlight.new()
	highlight.world = world
	highlight.player = _player
	highlight.mining = _mining
	highlight.fog = _fog
	highlight.z_index = 10
	add_child(highlight)
	add_child(_fog)
	_fog.setup(Vector2i(WorldGenerator.WIDTH, WorldGenerator.HEIGHT), WorldGenerator.SURFACE)
	_fog.radius = progress.stat(&"lantern")
	_mining.block_destroyed.connect(_fog.invalidate)
	_fog.follow(world.grid, _player.position)
	add_child(_hud)
	_stats.position = Vector2(400, 6)
	_stats.add_theme_font_size_override("font_size", 9)
	_stats.visible = false
	_hud.add_child(_stats)
	_hud.setup(inventory)
	_hud.reset_confirmed.connect(_on_reset_confirmed)
	add_child(_shop)
	_shop.setup(progress)
	_shop.purchased.connect(_on_purchased)
	_shop.crystal_requested.connect(_take_crystal)
	if _saves.message != "":
		_hud.notify(_saves.message)
	if show_help and not _help_shown:
		_help_shown = true
		_hud.toggle_help()


# Entrar é pisar na base vindo de fora. Roda depois do dano de queda do quadro anterior.
func _physics_process(delta: float) -> void:
	_buffs.tick(delta)  # pausa junto com o jogo
	_player.speed_factor = _buffs.speed()
	_player.jump_factor = _buffs.jump()
	_mining.damage_per_second = progress.damage_per_second() * _buffs.mining()
	_world.focus(_view_center())  # antes de o jogador se mover
	_fog.follow(_world.grid, _player.position)
	if not _at_base():
		_inside_base = false
	elif not _inside_base and _player.is_on_floor():
		_inside_base = true
		return_to_base()


func _process(_delta: float) -> void:
	var depth: int = maxi(floori((_player.position.y + 11.0) / TILE) - WorldGenerator.SURFACE, 0)
	progress.max_depth = maxi(progress.max_depth, depth)
	# Grava o recorde em terra firme, para não perdê-lo num fechamento abrupto.
	if progress.max_depth > _saved_depth and _player.is_on_floor():
		_saved_depth = progress.max_depth
		_saves.save_progress(progress)
	var hint: String = "R: resgate (perde metade)"
	if _at_base():
		hint = "E: loja  N: nova mina"
	_stats.text = "FPS %d\nchunks %d" % [Engine.get_frames_per_second(), _world.loaded_chunks()]
	var crystals: PackedStringArray = []
	if inventory.held != &"":
		crystals.append("F: " + ConsumableCatalog.find(inventory.held).display_name)
	if _buffs.describe() != "":
		crystals.append("Ativo: " + _buffs.describe())
	_hud.refresh(health, progress, depth, seed_value, hint + "    Esc: ajuda", "  ".join(crystals))


# Centro da câmera, que para nas bordas do mapa.
func _view_center() -> Vector2:
	var half: Vector2 = WorldView.VIEW / CAMERA_ZOOM / 2.0
	var size: Vector2 = Vector2(WorldGenerator.WIDTH, WorldGenerator.HEIGHT) * TILE
	return _player.position.clamp(half, size - half)


# Sair ou trocar de mina salva o recorde.
func _exit_tree() -> void:
	if _at_base():
		_store_crystal()  # fechar o jogo na base não perde o cristal
	_saves.save_progress(progress)


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_F:
		use_crystal()
		return
	if key.physical_keycode == KEY_L:
		_fog.reduced = not _fog.reduced
		_fog.invalidate()
		_hud.notify("Escurecimento reduzido" if _fog.reduced else "Escurecimento normal")
	elif key.physical_keycode == KEY_F3:
		_stats.visible = not _stats.visible
	elif key.physical_keycode == KEY_R and not _at_base():
		defeat("Resgate")
	elif not _at_base():
		return
	elif key.physical_keycode == KEY_E:
		_shop.held = inventory.held
		_shop.open()
	elif key.physical_keycode == KEY_N:
		_carry_over = inventory.held
		inventory.held = &""
		return_to_base()
		get_tree().reload_current_scene()


func _on_purchased(upgrade: UpgradeDefinition) -> void:
	_mining.damage_per_second = progress.damage_per_second()
	_mining.tool_level = progress.pickaxe_level
	inventory.capacity = progress.capacity()
	_fog.radius = progress.stat(&"lantern")
	_fog.invalidate()
	_hud.notify("%s: comprado!" % upgrade.display_name)
	_saves.save_progress(progress)


func reset_progress() -> void:
	progress = _saves.reset()
	_saved_depth = 0
	inventory = Inventory.new()


func _on_reset_confirmed() -> void:
	reset_progress()
	get_tree().paused = false
	get_tree().reload_current_scene()


func use_crystal() -> void:
	if inventory.held == &"":
		return
	_activate(ConsumableCatalog.find(inventory.held))
	inventory.held = &""


func _activate(crystal: ConsumableDefinition) -> void:
	_buffs.activate(crystal)
	_hud.notify(crystal.display_name + " ativado!")


func _on_crystal_collected(crystal: ConsumableDefinition) -> void:
	if progress.level(&"gloves") > 0 and inventory.hold(crystal):
		_hud.notify(crystal.display_name + " guardado. F: usar")
	else:
		_activate(crystal)


func _take_crystal(id: StringName) -> void:
	if progress.level(&"gloves") > 0 and progress.stored(id) > 0 and inventory.hold(ConsumableCatalog.find(id)):
		progress.storage[id] = progress.stored(id) - 1
		_saves.save_progress(progress)
	_shop.held = inventory.held
	_shop.refresh()


func _store_crystal() -> void:
	if inventory.held != &"":
		progress.storage[inventory.held] = progress.stored(inventory.held) + 1
		inventory.held = &""


func return_to_base() -> void:
	_store_crystal()
	progress.deposit(inventory)
	health = MAX_HEALTH
	_hud.notify("Minérios protegidos na base.")
	_saves.save_progress(progress)


func defeat(reason: String) -> void:
	var lost: Dictionary[StringName, int] = progress.apply_defeat(inventory)
	inventory.held = &""
	_buffs.clear()
	health = MAX_HEALTH
	_player.position = SPAWN
	_player.velocity = Vector2.ZERO
	_inside_base = true
	_hud.show_death(reason, lost)
	_saves.save_progress(progress)


func _at_base() -> bool:
	return absf(_player.position.x - SPAWN.x) <= 2.0 * TILE and _player.position.y <= SPAWN.y + 4.0


func _on_landed(speed: float) -> void:
	var damage: int = progress.fall_damage(speed)
	if damage <= 0:
		return
	health -= damage
	_hud.notify("Queda: -%d de vida" % damage)
	if health <= 0:
		defeat("Queda fatal")


# Fundo de caverna: separa os túneis do céu e recebe a luz do lampião.
func _add_cave_wall() -> void:
	var wall: ColorRect = ColorRect.new()
	wall.position = Vector2(0, WorldGenerator.SURFACE * TILE)
	wall.size = Vector2(WorldGenerator.WIDTH, WorldGenerator.HEIGHT - WorldGenerator.SURFACE) * TILE
	wall.color = Color("2e2019")
	wall.z_index = -10
	var crystal: Rect2i = WorldGenerator.crystal_area(seed_value)
	var tint: ColorRect = ColorRect.new()  # ambiente das Cavernas Cristalinas
	tint.position = Vector2(crystal.position * TILE)
	tint.size = Vector2(crystal.size * TILE)
	tint.color = Color("2a2450")
	tint.z_index = -9
	tint.light_mask = 3
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)
	wall.light_mask = 3  # recebe luz e sombra
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wall)


func _add_marker() -> void:
	var marker: ColorRect = ColorRect.new()
	marker.position = Vector2(SPAWN.x - 2 * TILE, (WorldGenerator.SURFACE - 3) * TILE)
	marker.size = Vector2(4 * TILE, 3 * TILE)
	marker.color = Color(0.3, 0.55, 0.6, 0.45)
	add_child(marker)


# Fora da grade: não pode ser minerada. S + pulo atravessa para baixo.
func _add_base_platform() -> void:
	var size: Vector2 = Vector2(12 * TILE, 4)
	var body: StaticBody2D = StaticBody2D.new()
	body.name = "BasePlatform"
	body.position = Vector2(SPAWN.x, WorldGenerator.SURFACE * TILE + size.y / 2.0)
	body.collision_layer = 2
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.one_way_collision = true
	body.add_child(collision)
	var visual: ColorRect = ColorRect.new()
	visual.position = -size / 2.0
	visual.size = size
	visual.color = Color("b9925a")
	body.add_child(visual)
	add_child(body)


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
