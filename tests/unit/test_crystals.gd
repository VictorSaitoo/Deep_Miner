extends SceneTree
## godot --headless --script res://tests/unit/test_crystals.gd

var _failures: int = 0


func _init() -> void:
	var impulse: ConsumableDefinition = ConsumableCatalog.find(&"crystal_impulse")
	var buffs: CrystalBuffs = CrystalBuffs.new()
	buffs.activate(impulse)
	_check(buffs.fall() == 0.5, "amortece a queda sem zerar")
	buffs.tick(20.0)
	buffs.activate(impulse)
	_check(buffs.speed() == impulse.speed_factor and buffs.mining() == 1.0, "não acumula")
	buffs.tick(29.0)
	_check(buffs.speed() > 1.0, "renovar reinicia o tempo")
	buffs.tick(2.0)
	_check(buffs.speed() == 1.0 and buffs.jump() == 1.0, "expira")
	buffs.activate(ConsumableCatalog.find(&"crystal_mining"))
	_check(buffs.mining() > 1.0, "mineração")
	buffs.clear()
	_check(buffs.mining() == 1.0, "morte encerra")
	var boosted: float = -PlayerMovement.jump_velocity(impulse.jump_factor)
	_check(FallDamage.for_speed(boosted) == 0, "o próprio pulo não machuca")
	var bag: Inventory = Inventory.new()
	_check(bag.hold(impulse) and bag.current_weight() == impulse.weight, "pesa na mochila")
	_check(not bag.hold(impulse), "um só")
	bag.held = &""
	bag.capacity = 2
	_check(not bag.hold(impulse) and bag.can_accept({&"crystal_impulse": 1}), "sem peso: não guarda, mas coleta")
	print("crystals: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
