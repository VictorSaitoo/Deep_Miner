extends SceneTree
## godot --headless --script res://tests/unit/test_progress.gd


func _init() -> void:
	var failures: int = 0
	var inventory: Inventory = Inventory.new()
	var progress: Progress = Progress.new()
	inventory.add(&"copper", 31)
	if progress.apply_defeat(inventory)[&"copper"] != 16 or inventory.count(&"copper") != 15:
		failures += 1
	progress.deposit(inventory)
	if not progress.buy_upgrade() or progress.bank != 0 or progress.damage_per_second() != 7.0:
		failures += 1
	# Bordas: compra repetida ou sem saldo, depósito repetido, quantidades inválidas.
	progress.bank = 100
	if progress.buy_upgrade() or progress.bank != 100 or Progress.new().buy_upgrade():
		failures += 1
	inventory.add(&"copper", -5)
	inventory.add(&"", 5)
	progress.deposit(inventory)
	progress.deposit(inventory)
	if progress.bank != 100 or inventory.remove(&"copper", 3) != 0 or inventory.count(&"") != 0:
		failures += 1
	inventory.add(&"iron", 13)
	progress.deposit(inventory)
	if not progress.buy_boots() or progress.bank_iron != 1 or progress.buy_boots() or progress.fall_damage(500.0) != 72:
		failures += 1
	if FallDamage.for_speed(306.0) != 0 or FallDamage.for_speed(500.0) != 120:
		failures += 1
	print("progress: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
