class_name WorldGenerator
extends RefCounted
## Gera o mapa como dados (célula -> id do bloco). Mesma seed e versão = mesmo mapa.

const VERSION: int = 6
const WIDTH: int = 120
const HEIGHT: int = 68
const SURFACE: int = 8       # primeira linha de terreno
const STONE_START: int = 30
const CAVES: int = 32
const VEINS: int = 110
const IRON_START: int = 35
const IRON_VEINS: int = 60
const COAL_VEINS: int = 130
const CRYSTAL_SIZE: Vector2i = Vector2i(40, 34)
const CRYSTAL_TOP: int = 24
const CRYSTALS_EACH: int = 10
const COMPLEX_TOP: int = 30
const ROOMS: int = 6
const DYNAMITES: int = 12
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


static func generate(seed_value: int) -> Dictionary[Vector2i, StringName]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var cells: Dictionary[Vector2i, StringName] = {}
	for x: int in WIDTH:
		var stone_line: int = STONE_START + rng.randi_range(-2, 2)
		for y: int in range(SURFACE, HEIGHT):
			cells[Vector2i(x, y)] = &"stone" if y >= stone_line else &"dirt"
	# Cavernas: passeios aleatórios abrindo áreas 2x2, longe da superfície.
	for i: int in CAVES:
		var at: Vector2i = Vector2i(rng.randi_range(2, WIDTH - 4), rng.randi_range(SURFACE + 8, HEIGHT - 5))
		for j: int in 22:
			for offset: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				cells.erase(at + offset)
			at = (at + STEPS[rng.randi_range(0, 3)]).clamp(Vector2i(0, SURFACE + 5), Vector2i(WIDTH - 2, HEIGHT - 2))
	# Veios de cobre, só em blocos existentes.
	for i: int in VEINS:
		var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(SURFACE + 2, HEIGHT - 1))
		for j: int in rng.randi_range(3, 6):
			if cells.has(at):
				cells[at] = &"copper_ore"
			at += STEPS[rng.randi_range(0, 3)]
	# Ferro por último: seeds antigas mantêm terreno e cobre.
	for i: int in IRON_VEINS:
		var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(IRON_START, HEIGHT - 1))
		for j: int in rng.randi_range(2, 4):
			if at.y >= IRON_START and cells.get(at) == &"stone":
				cells[at] = &"iron_ore"
			at += STEPS[rng.randi_range(0, 3)]
	for i: int in COAL_VEINS:
		var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(SURFACE + 2, HEIGHT - 1))
		for j: int in rng.randi_range(3, 5):
			if cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = &"coal_ore"
			at += STEPS[rng.randi_range(0, 3)]
	var area: Rect2i = crystal_area(seed_value)
	_add_crystal_cavern(cells, rng, area)
	for id: StringName in [&"impulse_crystal", &"mining_crystal"]:
		var placed: int = 0
		while placed < CRYSTALS_EACH:
			var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - 1), rng.randi_range(0, area.size.y - 1))
			if cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = id
				placed += 1
	_add_complex(cells, rng, complex_area(seed_value))
	return cells


## Complexo Abandonado: sempre do lado oposto às cavernas.
static func complex_area(seed_value: int) -> Rect2i:
	var crystal: Rect2i = crystal_area(seed_value)
	var x: int = WIDTH - CRYSTAL_SIZE.x - 2 if crystal.position.x == 2 else 2
	return Rect2i(x, COMPLEX_TOP, CRYSTAL_SIZE.x, 32)


static func _add_complex(cells: Dictionary[Vector2i, StringName], rng: RandomNumberGenerator, area: Rect2i) -> void:
	# Salas retangulares com piso e teto de parede antiga.
	for i: int in ROOMS:
		var size: Vector2i = Vector2i(rng.randi_range(8, 14), rng.randi_range(3, 4))
		var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - size.x), 1 + (i * 5) % (area.size.y - 6))
		for x: int in size.x:
			cells[at + Vector2i(x, -1)] = &"metal_wall"
			cells[at + Vector2i(x, size.y)] = &"metal_wall"
			for y: int in size.y:
				cells.erase(at + Vector2i(x, y))
	for i: int in 50:
		var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - 1), rng.randi_range(0, area.size.y - 1))
		for j: int in rng.randi_range(2, 4):
			if area.has_point(at) and cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = &"scrap_pile"
			at += STEPS[rng.randi_range(0, 3)]
	# Dinamites apoiadas em algum piso.
	var floors: Array[Vector2i] = []
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			if not cells.has(Vector2i(x, y)) and cells.has(Vector2i(x, y + 1)):
				floors.append(Vector2i(x, y))
	for i: int in mini(DYNAMITES, floors.size()):
		cells[floors.pop_at(rng.randi_range(0, floors.size() - 1))] = &"dynamite"


## Cavernas Cristalinas: à esquerda ou à direita, conforme a seed.
static func crystal_area(seed_value: int) -> Rect2i:
	var left: bool = posmod(hash(seed_value), 2) == 0
	return Rect2i(Vector2i(2 if left else WIDTH - CRYSTAL_SIZE.x - 2, CRYSTAL_TOP), CRYSTAL_SIZE)


static func _add_crystal_cavern(cells: Dictionary[Vector2i, StringName], rng: RandomNumberGenerator, area: Rect2i) -> void:
	# Salões amplos, abertos por passeios 3x3.
	for i: int in 6:
		var at: Vector2i = area.position + Vector2i(rng.randi_range(4, area.size.x - 5), rng.randi_range(4, area.size.y - 5))
		for j: int in 26:
			for y: int in 3:
				for x: int in 3:
					cells.erase(at + Vector2i(x, y))
			at = (at + STEPS[rng.randi_range(0, 3)]).clamp(area.position, area.end - Vector2i(3, 3))
	for i: int in 60:
		var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - 1), rng.randi_range(0, area.size.y - 1))
		for j: int in rng.randi_range(3, 5):
			if area.has_point(at) and cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = &"quartz_ore"
			at += STEPS[rng.randi_range(0, 3)]
