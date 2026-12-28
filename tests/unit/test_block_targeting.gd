extends SceneTree
## godot --headless --script res://tests/unit/test_block_targeting.gd


func _init() -> void:
	var grid: WorldGrid = WorldGrid.new()
	grid.place(load("res://resources/blocks/dirt.tres"), Vector2i(2, 0))
	var aim: Vector2 = Vector2(40, 8)
	var failures: int = 0
	if BlockTargeting.evaluate(grid, Vector2(8, 8), aim) != BlockTargeting.Result.IN_RANGE:
		failures += 1
	if BlockTargeting.evaluate(grid, Vector2(-8, 8), aim) != BlockTargeting.Result.OUT_OF_RANGE:
		failures += 1
	if BlockTargeting.evaluate(grid, Vector2(8, 8), Vector2(8, 8)) != BlockTargeting.Result.NO_BLOCK:
		failures += 1
	grid.place(load("res://resources/blocks/dirt.tres"), Vector2i(1, 0))
	if BlockTargeting.evaluate(grid, Vector2(8, 8), aim) != BlockTargeting.Result.BLOCKED:
		failures += 1
	print("block_targeting: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
