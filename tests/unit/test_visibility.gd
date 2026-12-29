extends SceneTree
## godot --headless --script res://tests/unit/test_visibility.gd

var _failures: int = 0


func _init() -> void:
	var stone: BlockDefinition = load("res://resources/blocks/stone.tres")
	var grid: WorldGrid = WorldGrid.new()
	for x: int in range(-10, 11):
		grid.place(stone, Vector2i(x, 1))  # chão
	for y: int in range(-4, 1):
		grid.place(stone, Vector2i(3, y))  # parede
	grid.place(stone, Vector2i(5, 0))  # atrás da parede
	var eye: Vector2 = Vector2(8, 5)
	var seen: Dictionary[Vector2i, bool] = Visibility.compute(grid, eye, 6.0)
	_check(seen.has(Vector2i(3, 0)), "vê a parede")
	_check(not seen.has(Vector2i(5, 0)) and not seen.has(Vector2i(4, 0)), "não vê através dela")
	_check(seen.has(Vector2i(-5, 1)), "vê o chão rasante")
	_check(not seen.has(Vector2i(-8, 0)), "respeita o raio")
	_check(Visibility.compute(grid, eye, 9.0).has(Vector2i(-8, 0)), "lampião melhor enxerga mais")
	_check(not seen.has(Vector2i(0, 2)), "não vê sob o chão")
	print("visibility: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
