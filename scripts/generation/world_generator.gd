class_name WorldGenerator
extends RefCounted
## Gera o mapa como dados (célula -> id do bloco). Mesma seed e versão = mesmo mapa.

const VERSION: int = 3
const WIDTH: int = 120
const HEIGHT: int = 68
const SURFACE: int = 8       # primeira linha de terreno
const STONE_START: int = 30
const CAVES: int = 32
const VEINS: int = 110
const IRON_START: int = 35
const IRON_VEINS: int = 60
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
	return cells
