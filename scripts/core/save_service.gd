class_name SaveService
extends RefCounted
## Lê e grava o progresso permanente. Nunca descarta um save inválido sem guardar cópia.

const SCHEMA_VERSION: int = 4
const MAX_VALUE: int = 1_000_000_000

var path: String
var read_only: bool = false  # ligado quando gravar poderia destruir dados
var message: String = ""


func _init(save_path: String = "user://save.json") -> void:
	path = save_path


func load_progress() -> Progress:
	read_only = false
	message = ""
	var has_main: bool = FileAccess.file_exists(path)
	if not has_main and not FileAccess.file_exists(path + ".bak"):
		return Progress.new()
	var raw: Variant = _read(path)
	if raw is Dictionary and _is_future(raw):
		read_only = true
		message = "Save de versão mais nova: nada será gravado."
		return Progress.new()
	var progress: Progress = _decode(raw)
	if progress != null:
		# Formato antigo: guarda o original antes de qualquer gravação.
		var old: int = 1 if raw.has("version") else int(raw["schema_version"])
		if old < SCHEMA_VERSION and not _keep_copy("%s.v%d" % [path, old]):
			read_only = true
		return progress
	if has_main and not _keep_copy("%s.corrupt-%d" % [path, Time.get_ticks_usec()]):
		read_only = true
	progress = _decode(_read(path + ".bak"))
	if progress != null:
		message = "Save com problema: backup recuperado."
		return progress
	message = "Save ilegível: cópia preservada, começando do zero."
	return Progress.new()


func save_progress(progress: Progress) -> bool:
	if read_only:
		return false
	var envelope: Dictionary = {
		"schema_version": SCHEMA_VERSION,
		"game_version": ProjectSettings.get_setting("application/config/version", ""),
		"generator_version": WorldGenerator.VERSION,
		"created_at": Time.get_datetime_string_from_system(true),
		"data": {"storage": progress.storage, "upgrades": progress.upgrades, "max_depth": progress.max_depth},
	}
	var temp: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(envelope))
	file.close()
	if _decode(_read(temp)) == null:
		return false
	# Só um save válido vira backup.
	if _decode(_read(path)) != null:
		DirAccess.copy_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(temp, path) == OK


## Zera a pedido do jogador, guardando uma cópia do save anterior.
func reset() -> Progress:
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + ".before-reset")
	for suffix: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(path + suffix)
	read_only = false
	var fresh: Progress = Progress.new()
	save_progress(fresh)
	return fresh


func _keep_copy(to: String) -> bool:
	return FileAccess.file_exists(to) or DirAccess.copy_absolute(path, to) == OK


static func _read(file_path: String) -> Variant:
	if not FileAccess.file_exists(file_path):
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(file_path)) != OK:
		return null
	return json.data


static func _is_future(raw: Dictionary) -> bool:
	var version: Variant = raw.get("schema_version")
	return version is float and version > SCHEMA_VERSION


## Devolve null se qualquer campo estiver ausente, com tipo errado ou fora da faixa.
## Cada formato antigo é lido pelos campos que ele tinha, qualquer que seja o schema atual.
static func _decode(raw: Variant) -> Progress:
	if not raw is Dictionary:
		return null
	var schema: int = 0
	var data: Variant = null
	if _is_int(raw.get("version"), 1, 1):
		schema = 1
		data = raw
	elif _is_int(raw.get("schema_version"), 2, SCHEMA_VERSION):
		schema = int(raw["schema_version"])
		data = raw.get("data")
	if not data is Dictionary or not _is_int(data.get("max_depth"), 0, MAX_VALUE):
		return null
	var progress: Progress = Progress.new()
	progress.max_depth = int(data["max_depth"])
	if schema >= 4:
		if not (_read_counts(data.get("storage"), progress.storage)
				and _read_counts(data.get("upgrades"), progress.upgrades)):
			return null
	else:
		if not (_is_int(data.get("bank"), 0, MAX_VALUE) and _is_int(data.get("pickaxe_level"), 0, 1)):
			return null
		progress.bank = int(data["bank"])
		progress.pickaxe_level = int(data["pickaxe_level"])
		if schema == 3:
			if not (_is_int(data.get("bank_iron"), 0, MAX_VALUE) and data.get("has_boots") is bool):
				return null
			progress.bank_iron = int(data["bank_iron"])
			progress.has_boots = data["has_boots"]
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		if progress.level(upgrade.id) > upgrade.max_level():
			return null
	return progress


## Copia um mapa id -> quantidade. Ids desconhecidos são mantidos, para nada se perder.
static func _read_counts(source: Variant, into: Dictionary[StringName, int]) -> bool:
	if not source is Dictionary:
		return false
	for key: Variant in source:
		if not (key is String and key != "" and _is_int(source[key], 0, MAX_VALUE)):
			return false
		into[StringName(key)] = int(source[key])
	return true


static func _is_int(value: Variant, low: int, high: int) -> bool:
	if not (value is float or value is int):
		return false
	return value >= low and value <= high and value == floorf(value)
