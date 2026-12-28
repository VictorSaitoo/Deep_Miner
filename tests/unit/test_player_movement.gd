extends SceneTree
## godot --headless --script res://tests/unit/test_player_movement.gd

const Movement = preload("res://scripts/player/player_movement.gd")
var _failures: int = 0


func _init() -> void:
	_check(Movement.horizontal(0.0, 1.0, 1.0) == Movement.MAX_SPEED, "limita a velocidade")
	_check(Movement.horizontal(50.0, 0.0, 1.0) == 0.0, "atrito para o personagem")
	_check(Movement.fall(0.0, 10.0) == Movement.MAX_FALL_SPEED, "limita a queda")
	_check(Movement.jump_velocity() < 0.0, "pulo vai para cima")
	print("unit: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
