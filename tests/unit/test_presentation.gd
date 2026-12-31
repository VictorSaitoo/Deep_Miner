extends SceneTree
## godot --headless --script res://tests/unit/test_presentation.gd

var _failures: int = 0


func _init() -> void:
	# Tabela aprovada na decisão 015, mais 21:9 e o visor.
	var expected: Dictionary[Vector2, Vector2i] = {
		Vector2(1280, 720): Vector2i(4, 3), Vector2(1366, 768): Vector2i(4, 3), Vector2(1440, 810): Vector2i(4, 3),
		Vector2(1920, 1080): Vector2i(6, 4), Vector2(2560, 1440): Vector2i(8, 6), Vector2(2560, 1080): Vector2i(6, 4),
	}
	var visor: UpgradeDefinition = UpgradeCatalog.find(&"visor")
	# Ponto mais alto: topo da montanha, pulando com o cristal de impulso.
	var jump: float = PlayerMovement.JUMP_HEIGHT * ConsumableCatalog.find(&"crystal_impulse").jump_factor
	var highest: float = (WorldGenerator.SURFACE - WorldGenerator.MOUNTAIN_HEIGHT) * 16.0 - 11.0 - jump
	var sky_top: float = (WorldGenerator.SURFACE - WorldGenerator.SKY_ROWS) * 16.0
	for window: Vector2 in expected:
		var scales: Vector2i = Vector2i(ViewScale.camera(window, visor.values[0]), ViewScale.camera(window, visor.values[1]))
		_check(scales == expected[window], "escala em %s" % window)
		var area: Vector2 = window / ViewScale.hud(window)
		_check(area.x >= 480.0 and area.y >= 270.0, "interface cabe em %s" % window)
	for height: int in range(360, 2200):
		var half: float = height / float(ViewScale.camera(Vector2(height * 2, height), visor.values[1])) / 2.0
		_check(highest - half > sky_top, "limite do céu aparece com altura %d" % height)
	for item: ItemDefinition in ItemCatalog.ALL:
		_check(item.icon != null, "ícone de %s" % item.id)
	for crystal: ConsumableDefinition in ConsumableCatalog.ALL:
		_check(crystal.icon != null, "ícone de %s" % crystal.id)
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		_check(upgrade.icon_at(0) != null and upgrade.effect_label != "", "apresentação de %s" % upgrade.id)
	for file: String in DirAccess.get_files_at("res://resources/blocks"):
		var block: BlockDefinition = load("res://resources/blocks/" + file)
		_check(block.texture != null and block.texture.get_height() == 16 and block.texture.get_width() % 16 == 0, "textura de %s" % block.id)
	# Interior da montanha oculto; contorno e céu claros.
	var rows: PackedInt32Array = WorldGenerator.surface_rows(7)
	var fog: FogOfWar = FogOfWar.new()
	fog.setup(Vector2i(WorldGenerator.WIDTH, WorldGenerator.HEIGHT), rows)
	var inside: int = 0
	for x: int in rows.size():
		_check(fog.is_explored(Vector2i(x, rows[x])) and fog.is_explored(Vector2i(x, rows[x] - 1)), "contorno na coluna %d" % x)
		for y: int in range(rows[x], WorldGenerator.SURFACE):
			if not WorldGenerator.is_exposed(rows, Vector2i(x, y)):
				inside += 1
				_check(not fog.is_explored(Vector2i(x, y)), "interior revelado")
	_check(inside > 0, "montanha tem interior")
	fog.free()
	_test_settings()
	print("presentation: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _test_settings() -> void:
	var path: String = "user://test_settings.cfg"
	DirAccess.remove_absolute(path)
	var settings: GameSettings = GameSettings.new(path)
	settings.set_effects_volume(0.0)
	settings.set_ambient_volume(5.0)
	settings.set_reduced_darkness(true)
	var again: GameSettings = GameSettings.new(path)
	_check(again.effects_volume == 0.0 and again.ambient_volume == 1.0 and again.reduced_darkness, "preferências lembradas")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("[som]\nefeitos=\"alto\"\n")
	file.close()
	_check(GameSettings.new(path).effects_volume == 0.8, "valor inválido é ignorado")
	DirAccess.remove_absolute(path)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
