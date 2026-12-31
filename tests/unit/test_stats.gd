extends SceneTree
## godot --headless --script res://tests/unit/test_stats.gd

const PATH: String = "user://test_stats.json"
var _failures: int = 0


func _init() -> void:
	var stats: GameStats = GameStats.new()
	stats.tick(1.0, 0, "base", true)
	stats.tick(5.0, 10, "mina", false)
	stats.tick(3.0, 4, "mina", false)
	stats.end_trip("retorno", 40, 100)
	stats.end_trip("retorno", 40, 100)
	_check(stats.trips.size() == 1 and stats.trips[0]["prof"] == 10 and stats.trips[0]["volta"] == 3, "expedição")
	stats.tick(1.0, 0, "mina", false)
	stats.end_trip("retorno", 0, 100)
	_check(stats.trips.size() == 1, "passeio não conta")
	stats.tick(1.0, 0, "mina", false)
	stats.end_trip("retorno", 12, 100)
	_check(stats.trips.pop_back()["carga"] == 12, "montanha com carga conta")
	stats.play_time -= 2.0
	stats.add("mortes.Queda fatal")
	stats.bought(&"boots", 1)
	_check(stats.upgrades[0]["tempo"] == 9 and stats.upgrades[0]["mortes"] == 1, "melhoria")
	stats.save(PATH)
	var loaded: GameStats = GameStats.load_from(PATH)
	_check(loaded.play_time == 9.0 and loaded.total("mortes.") == 1 and loaded.trips.size() == 1, "relê")
	_check(loaded.report("x").contains("boots nv1: 0:00:09, 1 mortes"), "relatório")
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("{ruim")
	file.close()
	_check(GameStats.load_from(PATH).play_time == 0.0 and FileAccess.file_exists(PATH + ".corrompido"), "corrompido")
	DirAccess.remove_absolute(PATH)
	DirAccess.remove_absolute(PATH + ".corrompido")
	print("stats: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
