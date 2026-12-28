extends SceneTree
## godot --headless --script res://tests/unit/test_world_generator.gd


func _init() -> void:
	var failures: int = 0
	if WorldGenerator.generate(7) != WorldGenerator.generate(7):
		failures += 1
	if WorldGenerator.generate(7) == WorldGenerator.generate(8):
		failures += 1
	for seed_value: int in range(1, 51):
		var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value)
		if cells.values().count(&"copper_ore") < 60:
			failures += 1
		for x: int in WorldGenerator.WIDTH:
			for y: int in range(WorldGenerator.SURFACE, WorldGenerator.SURFACE + 5):
				if not cells.has(Vector2i(x, y)):
					failures += 1
	print("world_generator: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
