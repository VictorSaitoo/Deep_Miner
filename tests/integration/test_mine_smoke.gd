extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_mine_smoke.gd


func _init() -> void:
	_run()


func _run() -> void:
	var mine: Node = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	mine.set("save_path", "user://smoke_save.json")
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
	DirAccess.remove_absolute("user://smoke_save.json")
	print("mina: %s" % ("ok" if ok else "FALHOU"))
	quit(0 if ok else 1)
