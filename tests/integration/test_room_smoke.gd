extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_room_smoke.gd


func _init() -> void:
	_run()


func _run() -> void:
	var room: Node = (load("res://scenes/main/test_room.tscn") as PackedScene).instantiate()
	root.add_child(room)
	var player: CharacterBody2D = room.get_node("Player")
	await _frames(60)
	var start: Vector2 = player.position
	var ok: bool = player.is_on_floor()
	Input.action_press("jump")
	var top: float = start.y
	for i: int in 40:
		await physics_frame
		top = minf(top, player.position.y)
	Input.action_release("jump")
	ok = ok and start.y - top > 48.0
	await _frames(30)
	Input.action_press("move_right")
	await _frames(30)
	ok = ok and player.position.x > start.x + 20.0
	# Percurso: bloco, bloco alto, plataforma 1 e plataforma 2.
	player.position = Vector2(64, 501)
	player.velocity = Vector2.ZERO
	await _frames(10)
	for step: Vector2 in [Vector2(136, 480), Vector2(216, 448), Vector2(312, 416), Vector2(456, 384)]:
		while player.position.x < step.x:
			await physics_frame
		Input.action_press("jump")
		await _frames(2)
		while not player.is_on_floor():
			await physics_frame
		Input.action_release("jump")
		var landed: bool = absf(player.position.y + 11.0 - step.y) < 1.0
		print("degrau y=%d: %s" % [step.y, "ok" if landed else "FALHOU"])
		ok = ok and landed
	# Mineração: em cima do bloco de cobre, minera para baixo.
	player.position = Vector2(808, 469)
	player.velocity = Vector2.ZERO
	await _frames(5)
	var mining: MiningController = room.get_node("Mining")
	for i: int in 90:
		mining.mine_step(Vector2(808, 488), 1.0 / 60.0)
	var mined: int = mining.inventory.count(&"copper")
	print("mineracao: %d cobre" % mined)
	ok = ok and mined >= 1
	print("integracao: %s (pulo %.1f px)" % ["ok" if ok else "FALHOU", start.y - top])
	quit(0 if ok else 1)


func _frames(count: int) -> void:
	for i: int in count:
		await physics_frame
