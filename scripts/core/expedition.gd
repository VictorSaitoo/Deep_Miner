extends Node2D
## Cena principal: monta a mina gerada, a mineração e o HUD.

const TILE: int = 16
const SPAWN: Vector2 = Vector2(WorldGenerator.WIDTH * TILE / 2.0, WorldGenerator.SURFACE * TILE - 11)

@export var seed_value: int = 0  # 0 = sorteia uma seed
@export var save_path: String = "user://save.json"

@export var show_help: bool = true

const MAX_HEALTH: int = 100
const EXPLOSION: Texture2D = preload("res://assets/sprites/effects/explosion.png")
const PLATFORM: Texture2D = preload("res://assets/sprites/world/platform.png")
const PLATFORM_TILES: int = 12
const SKY_TOP: int = WorldGenerator.SURFACE - WorldGenerator.SKY_ROWS  # linha do limite de cima
const MIN_WINDOW: Vector2i = Vector2i(640, 360)
const HARD_LANDING: float = 180.0  # abaixo disso o pouso é silencioso
static var _help_shown: bool = false
static var _carry_over: StringName = &""  # cristal escolhido que segue para a mina nova

var health: int = MAX_HEALTH
var progress: Progress
var inventory: Inventory = Inventory.new()
var _mining: MiningController = MiningController.new()
var _hud: Hud = Hud.new()
var _saves: SaveService
var _world: WorldView = WorldView.new()
var _fog: FogOfWar = FogOfWar.new()
var _buffs: CrystalBuffs = CrystalBuffs.new()
var _explosives: Explosives = Explosives.new()
var stats: GameStats
var paths: PathLog
var _stats_timer: float = 0.0
var _fps_timer: float = -3.0  # ignora o carregamento
var _refused_at: int = -10000
var _panel: InventoryPanel = InventoryPanel.new()
var _audio: GameAudio = GameAudio.new()
var _settings: GameSettings
var _saved_depth: int = 0
var _inside_base: bool = true  # começo, mina nova e renascimento já são dentro

@onready var _player: CharacterBody2D = $Player
@onready var _sprite: PlayerSprite = $Player/Body


func _ready() -> void:
	if seed_value == 0:
		seed_value = randi_range(1, 999999)
	print("seed=%d gerador=v%d" % [seed_value, WorldGenerator.VERSION])
	var rows: PackedInt32Array = WorldGenerator.surface_rows(seed_value)
	var backdrop: Backdrop = Backdrop.new()
	add_child(backdrop)
	backdrop.setup(rows, WorldGenerator.crystal_area(seed_value), WorldGenerator.complex_area(seed_value), SPAWN.x)
	var world: WorldView = _world
	world.name = "World"
	world.chunked = true
	world.loot_seed = seed_value
	add_child(world)
	var definitions: Dictionary[StringName, BlockDefinition] = {}
	for id: String in ["dirt", "stone", "copper_ore", "iron_ore", "coal_ore", "quartz_ore", "impulse_crystal", "mining_crystal", "metal_wall", "scrap_pile", "dynamite"]:
		definitions[StringName(id)] = load("res://resources/blocks/%s.tres" % id)
	var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value)
	for cell: Vector2i in cells:
		world.add_block(definitions[cells[cell]], cell)
	for x: int in rows.size():
		if absi(x * TILE + TILE / 2 - int(SPAWN.x)) > PLATFORM_TILES * TILE / 2:
			world.grass[Vector2i(x, rows[x])] = true
	_add_bounds()
	_add_base_platform()

	_saves = SaveService.new(save_path)
	progress = _saves.load_progress()
	_settings = GameSettings.new(save_path.get_basename() + "_settings.cfg")
	add_child(_audio)
	_audio.setup(_settings)
	get_window().min_size = MIN_WINDOW
	get_viewport().size_changed.connect(_apply_view)
	_apply_view()
	stats = GameStats.load_from(_stats_path())
	paths = PathLog.new(_paths_path())
	if stats.play_time == 0.0 and not progress.upgrades.is_empty():
		stats.partial = true
	stats.add("minas_geradas")
	_player.position = SPAWN
	_world.focus(_view_center())
	var camera: Camera2D = _player.get_node("Camera")
	_player.z_index = 6
	camera.limit_top = SKY_TOP * TILE
	camera.limit_right = WorldGenerator.WIDTH * TILE
	camera.limit_bottom = WorldGenerator.HEIGHT * TILE

	_saved_depth = progress.max_depth
	_mining.tool_level = progress.pickaxe_level
	_sprite.tool_level = progress.pickaxe_level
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
	_mining.block_mined.connect(func(id: StringName, cell: Vector2i) -> void:
		stats.add("blocos." + id)
		paths.dig(cell, id))
	_mining.item_collected.connect(func(id: StringName, amount: int) -> void: stats.add("coletado." + id, amount))
	_mining.cargo_refused.connect(_count_refusal)
	add_child(_mining)
	_connect_sounds()
	_player.landed.connect(_on_landed)
	var highlight: TargetHighlight = TargetHighlight.new()
	highlight.world = world
	highlight.player = _player
	highlight.mining = _mining
	highlight.fog = _fog
	highlight.z_index = 10
	add_child(highlight)
	add_child(_fog)
	_fog.setup(Vector2i(WorldGenerator.WIDTH, WorldGenerator.HEIGHT), rows)
	_fog.reduced = _settings.reduced_darkness
	_fog.radius = progress.stat(&"lantern")
	_fog.depth = mini(progress.level(&"lantern"), 1)
	_mining.block_destroyed.connect(_fog.invalidate)
	_fog.follow(world.grid, _player.position)
	add_child(_hud)
	_hud.setup(inventory, _settings)
	_hud.reset_confirmed.connect(_on_reset_confirmed)
	add_child(_panel)
	_panel.setup(progress, inventory)
	_panel.purchased.connect(_on_purchased)
	_panel.crystal_requested.connect(_take_crystal)
	_hud.export_requested.connect(_export_stats)
	_hud.paths_requested.connect(_open_paths)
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
	if not paths.active() and not _at_base():
		paths.start(_path_context())
	paths.tick(delta, _player_cell(), _player.velocity.length_squared() < 1.0 and not Input.is_action_pressed("mine"))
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
	var depth: int = _depth()
	progress.max_depth = maxi(progress.max_depth, depth)
	# Grava o recorde em terra firme, para não perdê-lo num fechamento abrupto.
	if progress.max_depth > _saved_depth and _player.is_on_floor():
		_saved_depth = progress.max_depth
		_saves.save_progress(progress)
	_audio.set_ambient(_ambient())
	var debug: String = "FPS %d\nchunks %d\nprof. %d\nseed %d" % [Engine.get_frames_per_second(), _world.loaded_chunks(), depth, seed_value]
	_hud.refresh(health, progress, "E: inventário e loja    N: nova mina" if _at_base() else "", _buffs.active(), debug)


# Centro da câmera, que para nas bordas do mapa.
func _view_center() -> Vector2:
	var half: Vector2 = _world.view / 2.0
	var size: Vector2 = Vector2(WorldGenerator.WIDTH, WorldGenerator.HEIGHT) * TILE
	return _player.position.clamp(half + Vector2(0, SKY_TOP * TILE), size - half)


# Sair ou trocar de mina salva o recorde.
func _exit_tree() -> void:
	paths.finish("interrompida", "Jogo fechado", inventory.current_weight(), inventory.capacity)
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
		_settings.set_reduced_darkness(not _settings.reduced_darkness)
		_fog.reduced = _settings.reduced_darkness
		_hud.notify("Escurecimento reduzido" if _fog.reduced else "Escurecimento normal")
	elif key.physical_keycode == KEY_F3:
		_hud.toggle_debug()
	elif key.physical_keycode == KEY_R and not _at_base():
		defeat("Resgate")
	elif key.physical_keycode == KEY_E:
		_audio.play(&"menu")
		_panel.open(_at_base(), "Profundidade %d (recorde %d)   Seed %d" % [_depth(), progress.max_depth, seed_value])
	elif not _at_base():
		return
	elif key.physical_keycode == KEY_N:
		_carry_over = inventory.held
		inventory.held = &""
		return_to_base()
		get_tree().reload_current_scene()


func _on_purchased(upgrade: UpgradeDefinition) -> void:
	_audio.play(&"buy")
	stats.bought(upgrade.id, progress.level(upgrade.id))
	stats.save(_stats_path())
	_mining.damage_per_second = progress.damage_per_second()
	_mining.tool_level = progress.pickaxe_level
	_sprite.tool_level = progress.pickaxe_level
	inventory.capacity = progress.capacity()
	_fog.radius = progress.stat(&"lantern")
	_fog.depth = mini(progress.level(&"lantern"), 1)
	_fog.invalidate()
	_apply_view()
	_hud.notify("%s: comprado!" % upgrade.display_name)
	_saves.save_progress(progress)


func reset_progress() -> void:
	progress = _saves.reset()
	if FileAccess.file_exists(_stats_path()):
		DirAccess.copy_absolute(_stats_path(), _stats_path() + ".before-reset")
	stats = GameStats.new()
	paths.reset()
	stats.save(_stats_path())
	_saved_depth = 0
	inventory = Inventory.new()


func _on_reset_confirmed() -> void:
	reset_progress()
	get_tree().paused = false
	get_tree().reload_current_scene()


func _stats_path() -> String:
	return save_path.get_basename() + "_stats.json"


func _paths_path() -> String:
	return save_path.get_basename() + "_caminhos.jsonl"


func _player_cell() -> Vector2i:
	return Vector2i((_player.position / TILE).floor())


# Retrato da mina na saída: o terreno (1 bit por célula) já inclui os túneis das saídas anteriores.
func _path_context() -> Dictionary:
	var solid: PackedByteArray = PackedByteArray()
	solid.resize(WorldGenerator.WIDTH * WorldGenerator.HEIGHT / 8)
	for y: int in WorldGenerator.HEIGHT:
		for x: int in WorldGenerator.WIDTH:
			if _world.grid.get_block(Vector2i(x, y)) != null:
				var bit: int = y * WorldGenerator.WIDTH + x
				solid[bit / 8] |= 1 << (bit % 8)
	var levels: Dictionary = {}
	for id: StringName in progress.upgrades:
		levels[String(id)] = progress.upgrades[id]
	var areas: Dictionary = {}
	for entry: Array in [["cavernas", WorldGenerator.crystal_area(seed_value)], ["complexo", WorldGenerator.complex_area(seed_value)]]:
		var area: Rect2i = entry[1]
		areas[entry[0]] = [area.position.x, area.position.y, area.size.x, area.size.y]
	return {"versao": str(ProjectSettings.get_setting("application/config/version")), "gerador": WorldGenerator.VERSION,
		"seed": seed_value, "largura": WorldGenerator.WIDTH, "altura": WorldGenerator.HEIGHT, "superficie": WorldGenerator.SURFACE,
		"base": int(SPAWN.x) / TILE, "terreno": Marshalls.raw_to_base64(solid), "areas": areas, "melhorias": levels}


func _open_paths() -> void:
	var path: String = "user://caminhos.html"
	var count: int = paths.trips.size() if paths.write_page(path) else 0
	_hud.show_paths(ProjectSettings.globalize_path(path), count)
	if count > 0 and DisplayServer.get_name() != "headless":
		OS.shell_open(ProjectSettings.globalize_path(path))


# Pela célula do corpo: os pés ficam uma fração acima do chão e contariam um bloco a menos.
func _depth() -> int:
	return maxi(_player_cell().y - WorldGenerator.SURFACE + 1, 0)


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
		paths.event("cheia")
	_refused_at = now


func _export_stats() -> void:
	var text: String = stats.report(str(ProjectSettings.get_setting("application/config/version"))) + "\n" + paths.report()
	DisplayServer.clipboard_set(text)
	var path: String = "user://estatisticas.txt"
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)
	_hud.show_exported(ProjectSettings.globalize_path(path))


# Cada pixel de arte ocupa um número inteiro de pixels da tela (decisão 015).
func _apply_view() -> void:
	var window: Vector2 = get_viewport().get_visible_rect().size
	var factor: int = ViewScale.camera(window, progress.stat(&"visor"))
	(_player.get_node("Camera") as Camera2D).zoom = Vector2.ONE * factor
	_world.view = window / factor


func _connect_sounds() -> void:
	_sprite.stepped.connect(func() -> void: _audio.step(_ground()))
	_player.connect("jumped", func() -> void: _audio.play(&"jump"))
	_mining.block_struck.connect(func() -> void: _audio.play(&"pick", 0.27))
	_mining.block_destroyed.connect(func() -> void: _audio.play(&"break"))
	_mining.item_collected.connect(func(_id: StringName, _amount: int) -> void: _audio.play(&"collect"))
	_mining.cargo_refused.connect(func() -> void: _audio.play(&"deny", 0.8))
	_mining.tool_rejected.connect(func() -> void: _audio.play(&"deny", 0.8))


# Material sob os pés: tábuas da base, grama ou o bloco pisado (também na beirada).
func _ground() -> StringName:
	var feet: Vector2 = _player.position + Vector2(0, 12)
	if floori(feet.y / TILE) == WorldGenerator.SURFACE and absf(feet.x - SPAWN.x) <= PLATFORM_TILES * TILE / 2.0:
		return &"wood"
	for side: int in [0, -5, 5]:
		var cell: Vector2i = Vector2i(((feet + Vector2(side, 0)) / TILE).floor())
		var block: BlockState = _world.grid.get_block(cell)
		if block != null:
			return &"grass" if _world.grass.has(cell) else _world.definition_of(block).footstep
	return &"dirt"


func _ambient() -> StringName:
	if _player.position.y < WorldGenerator.SURFACE * TILE:
		return &"ambient_surface"
	match _region():
		"cavernas":
			return &"ambient_crystal"
		"complexo":
			return &"ambient_complex"
	return &"ambient_mine"


func _light_fuse(cell: Vector2i, fuse: float) -> void:
	if _explosives.ignite(cell, fuse):
		stats.add("dinamites_acesas")
		_hud.notify("Pavio aceso! Afaste-se!")


func _tick_explosives(delta: float) -> void:
	_audio.set_fuse(not _explosives.lit_cells().is_empty())
	for cell: Vector2i in _explosives.lit_cells():
		_world.flash_block(cell, Time.get_ticks_msec() % 300 < 150)
	for cell: Vector2i in _explosives.tick(delta):
		_explode(cell)


# Quebra terreno e paredes; minérios ficam expostos; outra dinamite acende em cadeia.
func _explode(center: Vector2i) -> void:
	_audio.play(&"explosion")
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
			paths.dig(cell, &"explosao")
			_world.remove_block(cell)
	_fog.invalidate()
	var middle: Vector2 = Vector2(center * TILE) + Vector2.ONE * TILE / 2.0
	_flash(middle)
	var damage: int = roundi(Explosives.damage_at(_player.position.distance_to(middle) / TILE) * progress.stat(&"helmet"))
	if damage > 0:
		stats.add("dano.explosao", damage)
		paths.event("explosao", damage)
		health -= damage
		_hud.notify("Explosão: -%d de vida" % damage)
		if health <= 0:
			defeat("Explosão")


func _flash(at: Vector2) -> void:
	var flash: Sprite2D = Sprite2D.new()
	flash.texture = EXPLOSION
	flash.hframes = EXPLOSION.get_width() / EXPLOSION.get_height()
	flash.position = at
	flash.z_index = 8
	add_child(flash)
	flash.create_tween().tween_property(flash, "frame", flash.hframes - 1, 0.45).finished.connect(flash.queue_free)


func use_crystal() -> void:
	if inventory.held == &"":
		return
	_activate(ConsumableCatalog.find(inventory.held))
	inventory.held = &""


func _activate(crystal: ConsumableDefinition) -> void:
	_audio.play(&"crystal")
	stats.add("cristais_usados." + crystal.id)
	_buffs.activate(crystal)
	_hud.notify(crystal.display_name + " ativado!")


func _on_crystal_collected(crystal: ConsumableDefinition) -> void:
	if progress.level(&"gloves") > 0 and inventory.hold(crystal):
		_audio.play(&"collect")
		_hud.notify(crystal.display_name + " guardado. F: usar")
	else:
		_activate(crystal)


func _take_crystal(id: StringName) -> void:
	if progress.level(&"gloves") > 0 and progress.stored(id) > 0 and inventory.hold(ConsumableCatalog.find(id)):
		progress.storage[id] = progress.stored(id) - 1
		_saves.save_progress(progress)
	_panel.refresh()


func _store_crystal() -> void:
	if inventory.held != &"":
		progress.storage[inventory.held] = progress.stored(inventory.held) + 1
		inventory.held = &""


func return_to_base() -> void:
	if inventory.current_weight() > 0:
		_audio.play(&"deposit")
	stats.end_trip("retorno", inventory.current_weight(), inventory.capacity)
	paths.finish("retorno", "", inventory.current_weight(), inventory.capacity)
	for item_id: StringName in ItemCatalog.ids():
		if inventory.count(item_id) > 0:
			stats.add("depositado." + item_id, inventory.count(item_id))
	_store_crystal()
	progress.deposit(inventory)
	health = MAX_HEALTH
	_hud.notify("Minérios protegidos na base.")
	_saves.save_progress(progress)


func defeat(reason: String) -> void:
	_audio.play(&"death")
	stats.add("mortes." + reason)
	stats.end_trip("derrota", inventory.current_weight(), inventory.capacity)
	paths.finish("derrota", reason, inventory.current_weight(), inventory.capacity)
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
	if speed > HARD_LANDING:
		_audio.play(&"land")
	var damage: int = roundi(progress.fall_damage(speed) * _buffs.fall())
	if damage <= 0:
		return
	_audio.play(&"hurt")
	stats.add("dano.queda", damage)
	paths.event("queda", damage)
	health -= damage
	_hud.notify("Queda: -%d de vida" % damage)
	if health <= 0:
		defeat("Queda fatal")


# Fora da grade: não pode ser minerada. S + pulo atravessa para baixo.
func _add_base_platform() -> void:
	var size: Vector2 = Vector2(PLATFORM_TILES * TILE, 4)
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
	var visual: TextureRect = TextureRect.new()
	visual.texture = PLATFORM
	visual.stretch_mode = TextureRect.STRETCH_TILE
	visual.position = -size / 2.0
	visual.size = Vector2(size.x, PLATFORM.get_height())
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(visual)
	add_child(body)


func _add_bounds() -> void:
	var w: float = WorldGenerator.WIDTH * TILE
	var h: float = WorldGenerator.HEIGHT * TILE
	var top: float = SKY_TOP * TILE - 64.0
	for rect: Rect2 in [Rect2(-16, top, 16, h - top + 16), Rect2(w, top, 16, h - top + 16), Rect2(0, h, w, 16)]:
		var body: StaticBody2D = StaticBody2D.new()
		body.position = rect.get_center()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = rect.size
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
