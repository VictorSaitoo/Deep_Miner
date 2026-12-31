extends SceneTree
## godot --headless --script res://tests/unit/test_forge.gd

var _failures: int = 0


func _init() -> void:
	var copper: RecipeDefinition = RecipeCatalog.find(&"copper_ingot")
	var steel: RecipeDefinition = RecipeCatalog.find(&"steel")
	for case: Array in [[&"copper_ingot", 5.0], [&"iron_ingot", 8.0], [&"gold_ingot", 12.0], [&"steel", 15.0]]:
		var recipe: RecipeDefinition = RecipeCatalog.find(case[0])
		_check(recipe.is_valid() and recipe.seconds == case[1] and recipe.inputs.values() == [2], "receita " + String(case[0]))
		_check(absf(Forge.seconds(recipe, true) - case[1] * 2.0 / 3.0) < 0.001, "carvão deixa um terço mais rápida")
	var progress: Progress = Progress.new()
	progress.storage = {&"copper": 9, &"coal": 2, &"iron_ingot": 4}
	_check(Forge.affordable(progress, copper, false) == 4 and Forge.affordable(progress, copper, true) == 2, "quanto dá para fazer")
	_check(not Forge.start(progress, copper, 5, false) and not Forge.start(progress, copper, 0, false) and not Forge.start(progress, copper, -3, false), "recusa quantidade inválida")
	_check(not Forge.start(progress, RecipeCatalog.COMPASS, 1, false) and progress.stored(&"copper") == 9, "recusa não gasta nada")
	_check(Forge.start(progress, copper, 3, false) and progress.stored(&"copper") == 3 and progress.stored(&"coal") == 2, "debita ao começar")
	_check(not Forge.start(progress, steel, 1, false) and progress.stored(&"iron_ingot") == 4, "uma receita por vez")
	_check(Forge.tick(progress, 4.9).is_empty() and progress.stored(&"copper_ingot") == 0, "ainda não")
	_check(Forge.tick(progress, 0.2) == {&"copper_ingot": 1} and progress.stored(&"copper_ingot") == 1, "um por vez")
	_check(Forge.tick(progress, 1000.0) == {&"copper_ingot": 2} and Forge.tick(progress, 1000.0).is_empty(), "entrega o resto uma única vez")
	_check(progress.stored(&"copper_ingot") == 3 and Forge.free_slot(progress) == 0, "forja livre no fim")
	progress.upgrades[&"forge"] = 2
	_check(Forge.start(progress, copper, 1, true) and Forge.start(progress, steel, 2, false) and progress.stored(&"coal") == 1, "forjas ao mesmo tempo")
	Forge.tick(progress, 3.4)
	_check(progress.stored(&"copper_ingot") == 4 and progress.stored(&"steel") == 0, "carvão acelera só a dele")
	# Passos pequenos ou um só passo: mesmo resultado.
	for i: int in 3000:
		Forge.tick(progress, 1.0 / 60.0)
	_check(progress.stored(&"steel") == 2 and progress.stored(&"iron_ingot") == 0, "nada se perde em passos pequenos")
	for bad: Variant in [null, 3, {"recipe": "x"}, {"recipe": "steel", "left": 0, "elapsed": 0.0, "coal": false},
			{"recipe": "steel", "left": 1, "elapsed": -1.0, "coal": false}, {"recipe": "steel", "left": 1, "elapsed": 0.0, "coal": 1}]:
		_check(Forge.parse(bad) == null, "recusa trabalho inválido %s" % [bad])
	print("forge: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
