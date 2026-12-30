extends SceneTree
## godot --headless --script res://tests/unit/test_progress.gd


func _init() -> void:
	var pickaxe: UpgradeDefinition = load("res://resources/upgrades/copper_pickaxe.tres")
	var boots: UpgradeDefinition = load("res://resources/upgrades/boots.tres")
	var failures: int = 0
	var inventory: Inventory = Inventory.new()
	inventory.capacity = 1000
	var progress: Progress = Progress.new()
	inventory.add(&"copper", 31)
	if progress.apply_defeat(inventory)[&"copper"] != 31 or inventory.count(&"copper") != 0:
		failures += 1
	for case: Array in [[1, 24], [2, 16]]:
		var warded: Progress = Progress.new()
		warded.upgrades[&"amulet"] = case[0]
		inventory.add(&"copper", 31)
		if warded.apply_defeat(inventory)[&"copper"] != case[1]:
			failures += 1
		inventory.remove(&"copper", 999)
	inventory.add(&"copper", 15)
	progress.deposit(inventory)
	if not progress.buy(pickaxe) or progress.bank != 0 or progress.damage_per_second() != 7.0:
		failures += 1
	# Bordas: compra repetida ou sem saldo, depósito repetido, quantidades inválidas.
	progress.bank = 100
	if progress.buy(pickaxe) or progress.bank != 100 or Progress.new().buy(pickaxe):
		failures += 1
	inventory.add(&"copper", -5)
	inventory.add(&"", 5)
	progress.deposit(inventory)
	progress.deposit(inventory)
	if progress.bank != 100 or inventory.remove(&"copper", 3) != 0 or inventory.count(&"") != 0:
		failures += 1
	inventory.add(&"iron", 13)
	progress.deposit(inventory)
	if not progress.buy(boots) or progress.bank_iron != 1 or progress.buy(boots) or progress.fall_damage(500.0) != 90:
		failures += 1
	var lantern: UpgradeDefinition = load("res://resources/upgrades/lantern.tres")
	var miner: Progress = Progress.new()
	miner.storage[&"copper"] = 20
	if miner.can_buy(lantern):
		failures += 1
	miner.storage[&"coal"] = 10
	if not miner.buy(lantern) or miner.stored(&"copper") != 0 or miner.stored(&"coal") != 0 or miner.stat(&"lantern") != 7.0:
		failures += 1
	var miner2: Progress = Progress.new()
	miner2.storage = {&"copper": 15, &"iron": 18}
	if not miner2.buy(pickaxe) or not miner2.buy(pickaxe) or miner2.damage_per_second() != 11.0 or miner2.bank_iron != 0 or miner2.buy(pickaxe):
		failures += 1
	if FallDamage.for_speed(306.0) != 0 or FallDamage.for_speed(500.0) != 120:
		failures += 1
	print("progress: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
