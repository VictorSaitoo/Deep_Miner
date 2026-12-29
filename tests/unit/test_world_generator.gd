extends SceneTree
## godot --headless --script res://tests/unit/test_world_generator.gd


func _init() -> void:
	var failures: int = 0
	if WorldGenerator.generate(7) != WorldGenerator.generate(7):
		failures += 1
	if WorldGenerator.generate(7) == WorldGenerator.generate(8):
		failures += 1
	var low: int = 1 << 30
	var high: int = 0
	var bounds: Rect2i = Rect2i(0, WorldGenerator.SURFACE, WorldGenerator.WIDTH, WorldGenerator.HEIGHT - WorldGenerator.SURFACE)
	for seed_value: int in range(1, 1001):
		var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value)
		var copper: int = cells.values().count(&"copper_ore")
		low = mini(low, copper)
		high = maxi(high, copper)
		if copper < 60 or cells.size() >= bounds.get_area():
			failures += 1
		for cell: Vector2i in cells:
			if not bounds.has_point(cell):
				failures += 1
		for x: int in WorldGenerator.WIDTH:
			for y: int in range(WorldGenerator.SURFACE, WorldGenerator.SURFACE + 5):
				if not cells.has(Vector2i(x, y)):
					failures += 1
	print("cobre por mapa: %d a %d (1000 seeds)" % [low, high])
	print("world_generator: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
