extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_mine_smoke.gd


func _init() -> void:
	_run()


func _run() -> void:
	var mine: Node = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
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
	ok = ok and progress.bank == 20 and progress.buy_upgrade() and progress.bank == 5
	inventory.add(&"copper", 4)
	mine.call("defeat", "Teste")
	ok = ok and inventory.count(&"copper") == 2 and progress.bank == 5
	DirAccess.remove_absolute("user://smoke_save.json")
	print("mina: %s" % ("ok" if ok else "FALHOU"))
	quit(0 if ok else 1)
