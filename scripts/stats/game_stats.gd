class_name GameStats
extends RefCounted
## Estatísticas de jogo, salvas à parte do progresso. Não afetam regras.

const VERSION: int = 1
const MAX_TRIPS: int = 200

var play_time: float = 0.0  # segundos jogando (pausas não contam)
var partial: bool = false  # começou com progresso que já existia
var counters: Dictionary = {}  # ex.: "blocos.dirt" -> 12
var upgrades: Array = []  # {id, nivel, tempo, mortes, expedicoes}
var trips: Array = []  # expedições: da saída ao retorno ou derrota
var _trip: Dictionary = {}


func add(key: String, amount: float = 1.0) -> void:
	counters[key] = float(counters.get(key, 0.0)) + amount


func count(key: String) -> int:
	return int(counters.get(key, 0))


func total(prefix: String) -> int:
	var sum: int = 0
	for key: String in counters:
		if key.begins_with(prefix):
			sum += count(key)
	return sum


func tick(delta: float, depth: int, region: String, at_base: bool) -> void:
	play_time += delta
	add("tempo_em." + region, delta)
	if not at_base and _trip.is_empty():
		_trip = {"inicio": play_time, "prof": 0, "no_fundo": play_time}
	if not _trip.is_empty() and depth > int(_trip["prof"]):
		_trip["prof"] = depth
		_trip["no_fundo"] = play_time


func end_trip(outcome: String, weight: int, capacity: int) -> void:
	if _trip.is_empty():
		return
	if outcome == "retorno" and int(_trip["prof"]) == 0 and weight == 0:
		_trip = {}  # só saiu da base e voltou: não é uma expedição
		return
	trips.append({"fim": outcome, "duracao": roundi(play_time - float(_trip["inicio"])), "prof": _trip["prof"],
		"volta": roundi(play_time - float(_trip["no_fundo"])), "carga": weight, "capacidade": capacity})
	if trips.size() > MAX_TRIPS:
		trips.pop_front()
	add("expedicoes." + outcome)
	_trip = {}


func bought(id: StringName, new_level: int) -> void:
	upgrades.append({"id": String(id), "nivel": new_level, "tempo": roundi(play_time),
		"mortes": total("mortes."), "expedicoes": total("expedicoes.")})


func report(game_version: String) -> String:
	var lines: PackedStringArray = ["DEEP MINER %s | estatísticas v%d" % [game_version, VERSION],
		"Tempo jogado: %s%s" % [_clock(play_time), " (registro parcial: já havia progresso)" if partial else ""]]
	var frames: int = count("fps.amostras")
	if frames > 0:
		lines.append("FPS médio %d, mínimo %d" % [count("fps.soma") / frames, count("fps.minimo")])
	lines.append("\nMELHORIAS (tempo de jogo, mortes e expedições até a compra)")
	for entry: Dictionary in upgrades:
		lines.append("%s nv%d: %s, %d mortes, %d expedições" % [entry["id"], entry["nivel"], _clock(entry["tempo"]), entry["mortes"], entry["expedicoes"]])
	lines.append("\nCONTADORES")
	var keys: Array = counters.keys()
	keys.sort()
	for key: String in keys:
		if not key.begins_with("fps."):
			lines.append("%s = %d" % [key, count(key)])
	lines.append("\nÚLTIMAS EXPEDIÇÕES (fim; duração; prof.; tempo de volta; carga)")
	for trip: Dictionary in trips.slice(maxi(trips.size() - 30, 0)):
		lines.append("%s; %ds; %d; %ds; %d/%d" % [trip["fim"], trip["duracao"], trip["prof"], trip["volta"], trip["carga"], trip["capacidade"]])
	return "\n".join(lines)


func save(path: String) -> void:
	var file: FileAccess = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({"version": VERSION, "play_time": play_time, "partial": partial,
		"counters": counters, "upgrades": upgrades, "trips": trips}))
	file.close()
	DirAccess.rename_absolute(path + ".tmp", path)


## Arquivo ilegível é guardado à parte e o registro recomeça.
static func load_from(path: String) -> GameStats:
	var stats: GameStats = GameStats.new()
	if not FileAccess.file_exists(path):
		return stats
	var json: JSON = JSON.new()
	var data: Variant = json.data if json.parse(FileAccess.get_file_as_string(path)) == OK else null
	if not (data is Dictionary and data.get("counters") is Dictionary and data.get("upgrades") is Array
			and data.get("trips") is Array):
		DirAccess.copy_absolute(path, path + ".corrompido")
		return stats
	stats.play_time = float(data.get("play_time", 0.0))
	stats.partial = bool(data.get("partial", false))
	stats.counters = data["counters"]
	stats.upgrades = data["upgrades"]
	stats.trips = data["trips"]
	return stats


static func _clock(seconds: float) -> String:
	var s: int = int(seconds)
	return "%d:%02d:%02d" % [s / 3600, s / 60 % 60, s % 60]
