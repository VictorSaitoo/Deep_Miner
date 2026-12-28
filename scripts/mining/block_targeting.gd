class_name BlockTargeting
extends RefCounted
## Regras puras de mira: qual bloco está sob o cursor e se está ao alcance.

enum Result { NO_BLOCK, IN_RANGE, OUT_OF_RANGE }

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
	return Result.IN_RANGE if origin.distance_to(nearest) <= REACH else Result.OUT_OF_RANGE
