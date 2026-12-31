extends SceneTree
## godot --headless --script res://tests/unit/test_path_log.gd

const PATH: String = "user://test_caminhos.jsonl"
var _failures: int = 0


func _init() -> void:
	DirAccess.remove_absolute(PATH)
	var context: Dictionary = {"seed": 7, "versao": "x", "base": 10, "superficie": 8}
	var paths: PathLog = PathLog.new(PATH)
	paths.tick(1.0, Vector2i(10, 7), true)
	_check(not paths.active(), "sem expedição não registra")
	# Só saiu e voltou: descartada.
	paths.start(context)
	paths.tick(1.0, Vector2i(13, 7), false)
	paths.finish("retorno", "", 0, 100)
	_check(paths.trips.is_empty(), "passeio descartado")
	# Desce 2, anda 1 para o lado e volta pelo mesmo caminho.
	paths.start(context)
	for cell: Vector2i in [Vector2i(13, 7), Vector2i(13, 8), Vector2i(13, 8), Vector2i(13, 9), Vector2i(14, 9), Vector2i(13, 9), Vector2i(13, 8), Vector2i(13, 7)]:
		paths.tick(0.5, cell, cell.y == 8)
	paths.dig(Vector2i(13, 9), &"dirt")
	paths.event("queda", 5)
	paths.finish("retorno", "", 40, 100)
	var trip: Dictionary = paths.trips[0]
	var r: Dictionary = trip["resumo"]
	_check(trip["passos"].size() == 7 * 3 and trip["passos"][8] == 15, "uma entrada por célula, com o instante")
	_check(r["distancia"] == 6 and r["celulas"] == 4 and r["repetido"] == 43, "distância e repetição")
	_check(r["prof"] == 2 and r["lateral"] == 4 and r["mesma_volta"] == 100, "profundidade, lateral e volta")
	_check(r["duracao"] == 4 and r["parado"] == 2 and r["cavados"] == 1, "tempos e cavados")
	# Montanha: profundidade 0, mas cavou.
	paths.start(context)
	paths.tick(1.0, Vector2i(4, 5), false)
	paths.dig(Vector2i(4, 6), &"coal_ore")
	paths.finish("interrompida", "Jogo fechado", 3, 100)
	_check(paths.trips.size() == 2, "montanha conta")
	# Uma linha estragada não perde as demais.
	var file: FileAccess = FileAccess.open(PATH, FileAccess.READ_WRITE)
	file.seek_end()
	file.store_line("{ruim")
	file.close()
	var loaded: PathLog = PathLog.new(PATH)
	_check(loaded.trips.size() == 2 and loaded.report().contains("retorno; 6; 2; +4; 43%; 100%; 2s; 1; 7"), "relê e resume")
	_check(loaded.write_page("user://test_caminhos.html"), "gera a página")
	var page: String = FileAccess.get_file_as_string("user://test_caminhos.html")
	_check(page.contains("\"passos\":[") and not page.contains("/*DADOS*/"), "página com os dados")
	# O arquivo fica limitado às últimas expedições.
	var line: String = FileAccess.get_file_as_string(PATH).split("\n")[0]
	file = FileAccess.open(PATH, FileAccess.WRITE)
	for i: int in PathLog.MAX_TRIPS + 5:
		file.store_line(line)
	file.close()
	PathLog.new(PATH)
	_check(FileAccess.get_file_as_string(PATH).split("\n", false).size() == PathLog.MAX_TRIPS, "limite")
	loaded.reset()
	_check(PathLog.new(PATH).trips.is_empty() and FileAccess.file_exists(PATH + ".before-reset"), "apagar guarda cópia")
	for path: String in [PATH + ".before-reset", "user://test_caminhos.html"]:
		DirAccess.remove_absolute(path)
	print("caminhos: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
