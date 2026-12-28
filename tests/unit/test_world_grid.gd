extends SceneTree
## godot --headless --script res://tests/unit/test_world_grid.gd


func _init() -> void:
	var failures: int = 0
	var copper: BlockDefinition = load("res://resources/blocks/copper_ore.tres")
	var grid: WorldGrid = WorldGrid.new()
	var block: BlockState = grid.place(copper, Vector2i(1, 2))
	block.current_health -= 1.0
	if copper.max_health != 4.0 or block.current_health != 3.0:
		failures += 1
	if copper.drops.size() != 1 or copper.drops[0].item_id != &"copper":
		failures += 1
	if not grid.remove(Vector2i(1, 2)) or grid.get_block(Vector2i(1, 2)) != null:
		failures += 1
	print("world_grid: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
