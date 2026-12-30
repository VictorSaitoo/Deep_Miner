extends SceneTree
## godot --headless --script res://tests/unit/test_chunks.gd

var _failures: int = 0


func _init() -> void:
	_run()


func _run() -> void:
	var definitions: Dictionary[StringName, BlockDefinition] = {}
	for id: String in ["dirt", "stone", "copper_ore", "iron_ore", "coal_ore", "quartz_ore", "impulse_crystal", "mining_crystal", "metal_wall", "scrap_pile", "dynamite"]:
		definitions[StringName(id)] = load("res://resources/blocks/%s.tres" % id)
	var started: int = Time.get_ticks_usec()
	var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(7)
	var world: WorldView = WorldView.new()
	world.chunked = true
	root.add_child(world)
	for cell: Vector2i in cells:
		world.add_block(definitions[cells[cell]], cell)
	var generation: float = (Time.get_ticks_usec() - started) / 1000.0
	_check(world.loaded_blocks() == 0, "nada instanciado antes do foco")
	var near: Vector2 = Vector2(240, 200)
	var far: Vector2 = Vector2(1680, 900)
	world.focus(near)
	var target: Vector2i = Vector2i(5, 9)
	var gone: Vector2i = Vector2i(6, 9)
	var block: BlockState = world.grid.get_block(target)
	block.current_health = 1.0
	block.drops_rolled = true
	world.refresh_block(target)
	world.remove_block(gone)
	var total: int = world.grid.cells().size()
	var worst: float = 0.0
	# Atravessa o mapa aos poucos, como o jogador, medindo cada atualização.
	for i: int in 201:
		var before: int = Time.get_ticks_usec()
		world.focus(near.lerp(far, i / 200.0))
		worst = maxf(worst, (Time.get_ticks_usec() - before) / 1000.0)
	_check(not world.is_loaded(target), "descarrega o distante")
	_check(world.loaded_blocks() < total, "instancia só uma parte")
	await process_frame
	world.focus(near)
	_check(world.is_loaded(target) and not world.is_loaded(gone), "recarrega sem recriar o removido")
	_check(world.grid.get_block(target) == block and block.current_health == 1.0 and block.drops_rolled, "estado preservado")
	_check(world.grid.cells().size() == total, "nada gerado de novo")
	print("chunks: %d falha(s) | geração %.0f ms | pior carregamento %.1f ms | %d de %d blocos" % [
		_failures, generation, worst, world.loaded_blocks(), total])
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
