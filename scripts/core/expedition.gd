extends Node2D
## Cena principal: monta a mina gerada, a mineração e o HUD.

const TILE: int = 16
const SPAWN: Vector2 = Vector2(WorldGenerator.WIDTH * TILE / 2.0, WorldGenerator.SURFACE * TILE - 11)

@export var seed_value: int = 0  # 0 = sorteia uma seed
@export var save_path: String = "user://save.json"

@export var show_help: bool = true

const MAX_HEALTH: int = 100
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
var _explosives: Explosives = Explosives.new()
var stats: GameStats
var _stats_timer: float = 0.0
var _fps_timer: float = -3.0  # ignora o carregamento
var _refused_at: int = -10000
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
	for id: String in ["dirt", "stone", "copper_ore", "iron_ore", "coal_ore", "quartz_ore", "impulse_crystal", "mining_crystal", "metal_wall", "scrap_pile", "dynamite"]:
		definitions[StringName(id)] = load("res://resources/blocks/%s.tres" % id)
	var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value)
	for cell: Vector2i in cells:
		world.add_block(definitions[cells[cell]], cell)
	_add_bounds()
	_add_base_platform()

	_saves = SaveService.new(save_path)
	progress = _saves.load_progress()
	_apply_zoom()
	stats = GameStats.load_from(_stats_path())
	if stats.play_time == 0.0 and not progress.upgrades.is_empty():
		stats.partial = true
	stats.add("minas_geradas")
	_player.position = SPAWN
	_world.focus(_view_center())
	var camera: Camera2D = _player.get_node("Camera")
	_player.z_index = 6
	camera.limit_right = WorldGenerator.WIDTH * TILE
	camera.limit_bottom = WorldGenerator.HEIGHT * TILE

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
	_mining.item_collected.connect(func(id: StringName, amount: int) -> void:
		_hud.notify("+%d de %s" % [amount, ItemCatalog.label(id)]))
	_mining.dynamite_struck.connect(_light_fuse)
	_mining.block_mined.connect(func(id: StringName) -> void: stats.add("blocos." + id))
	_mining.item_collected.connect(func(id: StringName, amount: int) -> void: stats.add("coletado." + id, amount))
	_mining.cargo_refused.connect(_count_refusal)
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
	_fog.depth = mini(progress.level(&"lantern"), 1)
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
	_hud.export_requested.connect(_export_stats)
	if _saves.message != "":
		_hud.notify(_saves.message)
	if show_help and not _help_shown:
		_help_shown = true
		_hud.toggle_help()


# Entrar é pisar na base vindo de fora. Roda depois do dano de queda do quadro anterior.
func _physics_process(delta: float) -> void:
	_buffs.tick(delta)  # pausa junto com o jogo
	_tick_explosives(delta)
	stats.tick(delta, _depth(), _region(), _at_base())
	_stats_timer += delta
	_fps_timer += delta
	if _fps_timer >= 1.0:
		_fps_timer = 0.0
		_sample_fps()
	if _stats_timer >= 15.0:
		_stats_timer = 0.0
		stats.save(_stats_path())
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
	var hint: String = "R: resgate (perde %d%% da carga)" % roundi(progress.stat(&"amulet") * 100.0)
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
	var half: Vector2 = WorldView.VIEW / progress.stat(&"visor") / 2.0
	var size: Vector2 = Vector2(WorldGenerator.WIDTH, WorldGenerator.HEIGHT) * TILE
	return _player.position.clamp(half, size - half)


# Sair ou trocar de mina salva o recorde.
func _exit_tree() -> void:
	stats.save(_stats_path())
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
	stats.bought(upgrade.id, progress.level(upgrade.id))
	stats.save(_stats_path())
	_mining.damage_per_second = progress.damage_per_second()
	_mining.tool_level = progress.pickaxe_level
	inventory.capacity = progress.capacity()
	_fog.radius = progress.stat(&"lantern")
	_fog.depth = mini(progress.level(&"lantern"), 1)
	_fog.invalidate()
	_apply_zoom()
	_hud.notify("%s: comprado!" % upgrade.display_name)
	_saves.save_progress(progress)


func reset_progress() -> void:
	progress = _saves.reset()
	if FileAccess.file_exists(_stats_path()):
		DirAccess.copy_absolute(_stats_path(), _stats_path() + ".before-reset")
	stats = GameStats.new()
	stats.save(_stats_path())
	_saved_depth = 0
	inventory = Inventory.new()


func _on_reset_confirmed() -> void:
	reset_progress()
	get_tree().paused = false
	get_tree().reload_current_scene()


func _stats_path() -> String:
	return save_path.get_basename() + "_stats.json"


func _depth() -> int:
	return maxi(floori((_player.position.y + 11.0) / TILE) - WorldGenerator.SURFACE, 0)


func _region() -> String:
	var cell: Vector2i = Vector2i((_player.position / TILE).floor())
	if _at_base():
		return "base"
	if WorldGenerator.crystal_area(seed_value).has_point(cell):
		return "cavernas"
	return "complexo" if WorldGenerator.complex_area(seed_value).has_point(cell) else "mina"


func _sample_fps() -> void:
	var fps: int = roundi(Engine.get_frames_per_second())
	if fps <= 0:
		return
	stats.add("fps.soma", fps)
	stats.add("fps.amostras")
	if stats.count("fps.minimo") == 0 or fps < stats.count("fps.minimo"):
		stats.counters["fps.minimo"] = fps


# O golpe recusado se repete a cada quadro: conta uma vez por tentativa.
func _count_refusal() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _refused_at > 1000:
		stats.add("mochila_cheia")
	_refused_at = now


func _export_stats() -> void:
	var text: String = stats.report(str(ProjectSettings.get_setting("application/config/version")))
	DisplayServer.clipboard_set(text)
	var path: String = "user://estatisticas.txt"
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)
	_hud.show_exported(ProjectSettings.globalize_path(path))


func _apply_zoom() -> void:
	(_player.get_node("Camera") as Camera2D).zoom = Vector2.ONE * progress.stat(&"visor")


func _light_fuse(cell: Vector2i, fuse: float) -> void:
	if _explosives.ignite(cell, fuse):
		stats.add("dinamites_acesas")
		_hud.notify("Pavio aceso! Afaste-se!")


func _tick_explosives(delta: float) -> void:
	for cell: Vector2i in _explosives.lit_cells():
		_world.flash_block(cell, Time.get_ticks_msec() % 300 < 150)
	for cell: Vector2i in _explosives.tick(delta):
		_explode(cell)


# Quebra terreno e paredes; minérios ficam expostos; outra dinamite acende em cadeia.
func _explode(center: Vector2i) -> void:
	_world.remove_block(center)
	for cell: Vector2i in Explosives.cells_in_blast(center):
		var block: BlockState = _world.grid.get_block(cell)
		if block == null:
			continue
		var definition: BlockDefinition = _world.definition_of(block)
		if definition.fuse_time > 0.0:
			_explosives.ignite(cell, Explosives.CHAIN_FUSE)
		elif not definition.blast_proof:
			stats.add("blocos_explodidos")
			_world.remove_block(cell)
	_fog.invalidate()
	var middle: Vector2 = Vector2(center * TILE) + Vector2.ONE * TILE / 2.0
	_flash(middle)
	var damage: int = roundi(Explosives.damage_at(_player.position.distance_to(middle) / TILE) * progress.stat(&"helmet"))
	if damage > 0:
		stats.add("dano.explosao", damage)
		health -= damage
		_hud.notify("Explosão: -%d de vida" % damage)
		if health <= 0:
			defeat("Explosão")


func _flash(at: Vector2) -> void:
	var flash: Polygon2D = Polygon2D.new()
	var points: PackedVector2Array = []
	for i: int in 20:
		points.append(Vector2.from_angle(TAU * i / 20.0) * Explosives.BLAST_RADIUS * TILE)
	flash.polygon = points
	flash.color = Color(1.0, 0.7, 0.2, 0.85)
	flash.position = at
	flash.z_index = 8
	add_child(flash)
	flash.create_tween().tween_property(flash, "modulate:a", 0.0, 0.35).finished.connect(flash.queue_free)


func use_crystal() -> void:
	if inventory.held == &"":
		return
	_activate(ConsumableCatalog.find(inventory.held))
	inventory.held = &""


func _activate(crystal: ConsumableDefinition) -> void:
	stats.add("cristais_usados." + crystal.id)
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
	stats.end_trip("retorno", inventory.current_weight(), inventory.capacity)
	for item_id: StringName in ItemCatalog.ids():
		if inventory.count(item_id) > 0:
			stats.add("depositado." + item_id, inventory.count(item_id))
	_store_crystal()
	progress.deposit(inventory)
	health = MAX_HEALTH
	_hud.notify("Minérios protegidos na base.")
	_saves.save_progress(progress)


func defeat(reason: String) -> void:
	stats.add("mortes." + reason)
	stats.end_trip("derrota", inventory.current_weight(), inventory.capacity)
	var lost: Dictionary[StringName, int] = progress.apply_defeat(inventory)
	for item_id: StringName in lost:
		if lost[item_id] > 0:
			stats.add("perdido." + item_id, lost[item_id])
	stats.save(_stats_path())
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
	var damage: int = roundi(progress.fall_damage(speed) * _buffs.fall())
	if damage <= 0:
		return
	stats.add("dano.queda", damage)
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
	var ruins: Rect2i = WorldGenerator.complex_area(seed_value)
	var metal: ColorRect = ColorRect.new()  # ambiente do Complexo Abandonado
	metal.position = Vector2(ruins.position * TILE)
	metal.size = Vector2(ruins.size * TILE)
	metal.color = Color("1f2b2a")
	metal.z_index = -9
	metal.light_mask = 3
	metal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(metal)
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
