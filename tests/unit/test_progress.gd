extends SceneTree
## godot --headless --script res://tests/unit/test_progress.gd


func _init() -> void:
	var failures: int = 0
	var inventory: Inventory = Inventory.new()
	var progress: Progress = Progress.new()
	inventory.add(&"copper", 31)
	if progress.apply_defeat(inventory) != 16 or inventory.count(&"copper") != 15:
		failures += 1
	progress.deposit(inventory)
	if not progress.buy_upgrade() or progress.bank != 0 or progress.damage_per_second() != 7.0:
		failures += 1
	progress.max_depth = 12
	progress.save("user://test_save.json")
	var loaded: Progress = Progress.load_from("user://test_save.json")
	if loaded.pickaxe_level != 1 or loaded.max_depth != 12:
		failures += 1
	DirAccess.remove_absolute("user://test_save.json")
	if FallDamage.for_speed(306.0) != 0 or FallDamage.for_speed(500.0) != 120:
		failures += 1
	print("progress: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
