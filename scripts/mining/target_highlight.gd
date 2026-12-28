class_name TargetHighlight
extends Node2D
## Contorno no bloco apontado: amarelo ao alcance, vermelho fora dele.

var world: WorldView
var player: Node2D
var _result: BlockTargeting.Result = BlockTargeting.Result.NO_BLOCK


func _process(_delta: float) -> void:
	var aim: Vector2 = get_global_mouse_position()
	_result = BlockTargeting.evaluate(world.grid, player.global_position, aim)
	global_position = Vector2(BlockTargeting.cell_at(aim) * BlockTargeting.TILE)
	queue_redraw()


func _draw() -> void:
	if _result == BlockTargeting.Result.NO_BLOCK:
		return
	var color: Color = Color.YELLOW if _result == BlockTargeting.Result.IN_RANGE else Color(1, 0.3, 0.3, 0.6)
	draw_rect(Rect2(0.5, 0.5, 14.0, 14.0), color, false, 1.0)
