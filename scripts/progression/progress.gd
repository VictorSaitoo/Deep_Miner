class_name Progress
extends RefCounted
## O que é permanente: cobre protegido, picareta e recorde. Salvo em JSON versionado.

const SAVE_VERSION: int = 1
const UPGRADE_COST: int = 15
const PICKAXE_DAMAGE: Array[float] = [4.0, 7.0]

var bank: int = 0
var pickaxe_level: int = 0
var max_depth: int = 0


func deposit(inventory: Inventory) -> void:
	var amount: int = inventory.count(&"copper")
	inventory.remove(&"copper", amount)
	bank += amount


## Derrota: perde metade do cobre carregado (arredonda contra o jogador).
func apply_defeat(inventory: Inventory) -> int:
	var lost: int = ceili(inventory.count(&"copper") / 2.0)
	inventory.remove(&"copper", lost)
	return lost


func buy_upgrade() -> bool:
	if pickaxe_level >= PICKAXE_DAMAGE.size() - 1 or bank < UPGRADE_COST:
		return false
	bank -= UPGRADE_COST
	pickaxe_level += 1
	return true


func damage_per_second() -> float:
	return PICKAXE_DAMAGE[pickaxe_level]


func save(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Não foi possível salvar em " + path)
		return
	file.store_string(JSON.stringify({"version": SAVE_VERSION, "bank": bank,
		"pickaxe_level": pickaxe_level, "max_depth": max_depth}))


static func load_from(path: String) -> Progress:
	var progress: Progress = Progress.new()
	if not FileAccess.file_exists(path):
		return progress
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and int(data.get("version", 0)) == SAVE_VERSION:
		progress.bank = int(data.get("bank", 0))
		progress.pickaxe_level = clampi(int(data.get("pickaxe_level", 0)), 0, PICKAXE_DAMAGE.size() - 1)
		progress.max_depth = int(data.get("max_depth", 0))
	return progress
