class_name BlockTargeting
extends RefCounted
## Regras puras de mira: qual bloco está sob o cursor e se está ao alcance.

enum Result { NO_BLOCK, IN_RANGE, OUT_OF_RANGE, BLOCKED }

const TILE: int = 16
const REACH: float = 32.0  # 2 tiles, do centro do jogador até a borda do bloco


static func cell_at(point: Vector2) -> Vector2i:
	return Vector2i((point / TILE).floor())


static func evaluate(grid: WorldGrid, origin: Vector2, aim: Vector2) -> Result:
	var cell: Vector2i = cell_at(aim)
	if grid.get_block(cell) == null:
		return Result.NO_BLOCK
	var corner: Vector2 = Vector2(cell * TILE)
	var nearest: Vector2 = origin.clamp(corner, corner + Vector2.ONE * TILE)
	if origin.distance_to(nearest) > REACH:
		return Result.OUT_OF_RANGE
	return Result.BLOCKED if _is_hidden(grid, origin, nearest, cell) else Result.IN_RANGE


## Há outro bloco entre o jogador e a face do alvo?
static func _is_hidden(grid: WorldGrid, from: Vector2, to: Vector2, target: Vector2i) -> bool:
	var steps: int = ceili(from.distance_to(to) / 2.0)
	for i: int in range(1, steps):
		var cell: Vector2i = cell_at(from.lerp(to, float(i) / steps))
		if cell != target and grid.get_block(cell) != null:
			return true
	return false
