extends SceneTree
## godot --headless --script res://tests/unit/test_mining_rules.gd

var _failures: int = 0
var _definition: BlockDefinition
var _accept: bool = true


func _init() -> void:
	var known: Array[StringName] = ItemCatalog.ids()
	for crystal: ConsumableDefinition in ConsumableCatalog.ALL:
		known.append(crystal.id)
	for file: String in DirAccess.get_files_at("res://resources/blocks"):
		var block: BlockDefinition = load("res://resources/blocks/" + file.trim_suffix(".remap"))
		_check(block.validate(known).is_empty(), "definição " + file)
	_definition = (load("res://resources/blocks/dirt.tres") as BlockDefinition).duplicate()
	var grid: WorldGrid = WorldGrid.new()
	grid.place(_definition, Vector2i(2, 0))
	var here: Vector2 = Vector2(8, 8)
	var aim: Vector2 = Vector2(40, 8)
	_check(_strike(grid, here, here, 1.0) == MiningRules.Result.NO_TARGET, "sem alvo")
	_check(_strike(grid, Vector2(-40, 8), aim, 1.0) == MiningRules.Result.OUT_OF_RANGE, "alcance")
	for amount: float in [0.0, -1.0, INF, NAN]:
		_check(_strike(grid, here, aim, amount) == MiningRules.Result.INVALID_DAMAGE, "dano inválido")
	_definition.minimum_tool_level = 1
	_check(_strike(grid, here, aim, 9.0) == MiningRules.Result.INSUFFICIENT_TOOL, "ferramenta")
	_definition.minimum_tool_level = 0
	_check(_strike(grid, here, aim, 1.0) == MiningRules.Result.DAMAGED, "dano")
	_check(_strike(grid, here, aim, 9.0) == MiningRules.Result.DESTROYED, "destrói")
	_check(_strike(grid, here, aim, 9.0) == MiningRules.Result.NO_TARGET, "destrói uma vez só")
	# Carga recusada: o bloco fica intacto e o sorteio não se repete.
	_definition = load("res://resources/blocks/copper_ore.tres")
	var block: BlockState = grid.place(_definition, Vector2i(2, 0))
	_accept = false
	_check(_strike(grid, here, aim, 99.0) == MiningRules.Result.CARGO_REFUSED, "recusa")
	var rolled: Dictionary = block.drops.duplicate()
	for i: int in 20:
		_strike(grid, here, aim, 99.0)
	_check(block.current_health == _definition.max_health and block.drops == rolled, "intacto e sem rerrolar")
	_accept = true
	_check(_strike(grid, here, aim, 99.0) == MiningRules.Result.DESTROYED and block.drops == rolled, "aceita depois")
	var bad: DropEntry = DropEntry.new()
	_check(not bad.is_valid(), "drop sem id")
	print("mining_rules: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _strike(grid: WorldGrid, from: Vector2, aim: Vector2, amount: float) -> MiningRules.Result:
	return MiningRules.strike(grid, func(_b: BlockState) -> BlockDefinition: return _definition, from, aim, 0, amount,
		RandomNumberGenerator.new(), func(_d: Dictionary) -> bool: return _accept)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
