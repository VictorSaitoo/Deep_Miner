extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_mine_smoke.gd


func _init() -> void:
	_run()


func _run() -> void:
	var mine: Node = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	# O teste sempre começa sem save anterior.
	for suffix: String in ["", ".bak"]:
		DirAccess.remove_absolute("user://smoke_save.json" + suffix)
	mine.set("save_path", "user://smoke_save.json")
	mine.set("show_help", false)
	root.add_child(mine)
	for i: int in 60:
		await physics_frame
	var ok: bool = (mine.get_node("Player") as CharacterBody2D).is_on_floor()
	# Queda alta tira vida.
	var player: CharacterBody2D = mine.get_node("Player")
	player.position.y -= 7 * 16
	for i: int in 60:
		await physics_frame
	ok = ok and int(mine.get("health")) < 100
	print("vida apos queda: %d" % mine.get("health"))
	# Ciclo: coletar, depositar, melhorar e perder na derrota.
	var inventory: Inventory = mine.get("inventory")
	var progress: Progress = mine.get("progress")
	inventory.add(&"copper", 20)
	mine.call("return_to_base")
	ok = ok and progress.bank == 20
	var shop: ShopPanel = mine.get("_shop")
	shop.open()
	shop.buy(UpgradeCatalog.ALL[0])
	shop.close()
	ok = ok and progress.bank == 5 and progress.pickaxe_level == 1 and not paused
	inventory.add(&"copper", 4)
	mine.call("defeat", "Teste")
	ok = ok and inventory.count(&"copper") == 2 and progress.bank == 5
	# Sem blocos sob a base, a plataforma segura o jogador.
	var world: WorldView = mine.get_node("World")
	for x: int in range(24, 36):
		for y: int in range(8, 20):
			world.remove_block(Vector2i(x, y))
	paused = false
	mine.call("return_to_base")
	player.position = Vector2(480, 117)
	player.velocity = Vector2.ZERO
	for i: int in 30:
		await physics_frame
	ok = ok and player.is_on_floor() and player.position.y < 120.0
	# Queda de 10 tiles mata com vida cheia.
	inventory.add(&"copper", 6)
	player.position = Vector2(480, -43)
	for i: int in 90:
		await physics_frame
	ok = ok and paused and int(mine.get("health")) == 100 and inventory.count(&"copper") < 8
	print("morte: %s" % ("ok" if paused else "FALHOU"))
	paused = false
	# Sair e voltar à base deposita e cura uma única vez.
	paused = false
	var bag: Inventory = mine.get("inventory")
	bag.remove(&"copper", 999)
	var before: int = (mine.get("progress") as Progress).bank
	player.position = Vector2(700, 117)
	for i: int in 10:
		await physics_frame
	bag.add(&"copper", 3)
	mine.set("health", 50)
	player.position = Vector2(480, 117)
	player.velocity = Vector2.ZERO
	for i: int in 20:
		await physics_frame
	var entered: bool = bag.count(&"copper") == 0 and (mine.get("progress") as Progress).bank == before + 3 and int(mine.get("health")) == 100
	bag.add(&"copper", 1)
	for i: int in 20:
		await physics_frame
	entered = entered and bag.count(&"copper") == 1
	print("entrada na base: %s" % ("ok" if entered else "FALHOU"))
	ok = ok and entered
	mine.call("reset_progress")
	var saved: Progress = SaveService.new("user://smoke_save.json").load_progress()
	ok = ok and saved.bank == 0 and saved.pickaxe_level == 0 and saved.max_depth == 0
	for suffix: String in ["", ".bak", ".before-reset"]:
		DirAccess.remove_absolute("user://smoke_save.json" + suffix)
	print("mina: %s" % ("ok" if ok else "FALHOU"))
	quit(0 if ok else 1)
