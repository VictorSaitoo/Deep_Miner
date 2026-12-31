class_name TargetHighlight
extends Node2D
## Contorno no bloco apontado: amarelo ao alcance, vermelho fora dele.

var world: WorldView
var player: Node2D
var mining: MiningController
var fog: FogOfWar
var _locked: bool = false
var _result: BlockTargeting.Result = BlockTargeting.Result.NO_BLOCK


func _process(_delta: float) -> void:
	var aim: Vector2 = get_global_mouse_position()
	_result = BlockTargeting.evaluate(world.grid, player.global_position, aim)
	var block: BlockState = world.grid.get_block(BlockTargeting.cell_at(aim))
	_locked = mining != null and block != null and (world.definition_of(block).unbreakable or not MiningRules.tool_can_mine(
		world.definition_of(block), MiningRules.TOOL_ID, mining.tool_level))
	if fog != null and not fog.is_visible_cell(BlockTargeting.cell_at(aim)):
		_result = BlockTargeting.Result.NO_BLOCK  # no escuro a mira não revela nada
	global_position = Vector2(BlockTargeting.cell_at(aim) * BlockTargeting.TILE)
	queue_redraw()


func _draw() -> void:
	if _result == BlockTargeting.Result.NO_BLOCK:
		return
	var color: Color = Color.YELLOW if _result == BlockTargeting.Result.IN_RANGE else Color(1, 0.3, 0.3, 0.6)
	if _locked and _result == BlockTargeting.Result.IN_RANGE:
		color = Color(0.75, 0.3, 1.0)
	draw_rect(Rect2(0.5, 0.5, 15.0, 15.0), color, false, 1.0)
