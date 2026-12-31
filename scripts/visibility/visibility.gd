class_name Visibility
extends RefCounted
## Regra pura de percepção: quais células o minerador enxerga (decisão 007).

const TILE: int = 16
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


static func compute(grid: WorldGrid, eye: Vector2, radius: float, depth: int = 0) -> Dictionary[Vector2i, bool]:
	var seen: Dictionary[Vector2i, bool] = {}
	var origin: Vector2i = Vector2i((eye / TILE).floor())
	var reach: int = ceili(radius)
	for y: int in range(-reach, reach + 1):
		for x: int in range(-reach, reach + 1):
			var cell: Vector2i = origin + Vector2i(x, y)
			if Vector2(x, y).length() <= radius and _can_see(grid, eye, cell):
				seen[cell] = true
	# Contorno: todo bloco encostado em ar visível, inclusive na diagonal.
	for cell: Vector2i in seen.keys():
		if grid.get_block(cell) != null:
			continue
		for y: int in range(-1, 2):
			for x: int in range(-1, 2):
				if grid.get_block(cell + Vector2i(x, y)) != null:
					seen[cell + Vector2i(x, y)] = true
	# Lampião melhorado: enxerga blocos atrás dos que aparecem (nunca o ar do outro lado).
	for layer: int in depth:
		for cell: Vector2i in seen.keys():
			if grid.get_block(cell) == null:
				continue
			for side: Vector2i in SIDES:
				if grid.get_block(cell + side) != null:
					seen[cell + side] = true
	# O que pode ser minerado nunca fica escondido.
	for y: int in range(-3, 4):
		for x: int in range(-3, 4):
			var near: Vector2i = origin + Vector2i(x, y)
			var aim: Vector2 = Vector2(near * TILE) + Vector2.ONE * TILE / 2.0
			if BlockTargeting.evaluate(grid, eye, aim) == BlockTargeting.Result.IN_RANGE:
				seen[near] = true
	return seen


## Ar: o centro precisa estar livre. Bloco: basta enxergar uma das faces expostas.
static func _can_see(grid: WorldGrid, eye: Vector2, cell: Vector2i) -> bool:
	var center: Vector2 = Vector2(cell * TILE) + Vector2.ONE * TILE / 2.0
	if grid.get_block(cell) == null:
		return clear_between(grid, eye, center)
	for side: Vector2i in SIDES:
		if grid.get_block(cell + side) == null and clear_between(grid, eye, center + Vector2(side) * (TILE / 2.0 + 0.5)):
			return true
	return false


static func clear_between(grid: WorldGrid, from: Vector2, to: Vector2) -> bool:
	var steps: int = ceili(from.distance_to(to) / 4.0)
	for i: int in range(1, steps + 1):
		if grid.get_block(Vector2i((from.lerp(to, float(i) / steps) / TILE).floor())) != null:
			return false
	return true
