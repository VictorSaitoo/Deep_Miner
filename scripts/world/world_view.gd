class_name WorldView
extends Node2D
## Instancia o visual e a colisão dos blocos do WorldGrid, que guarda o estado.
## Com chunked ligado, só existem nós perto da câmera (decisão 011).

const TILE: int = 16
const CHUNK: int = 16
const LOAD_MARGIN: int = 1  # chunks além da área visível
const KEEP_MARGIN: int = 2  # folga antes de descarregar, para não oscilar
const CRACKS: Texture2D = preload("res://assets/sprites/blocks/cracks.png")
const GRASS: Texture2D = preload("res://assets/sprites/blocks/grass.png")
const GRASS_ABOVE: int = 4  # pixels de folhas acima do bloco

var chunked: bool = false
var view: Vector2 = Vector2(480, 270)  # área visível, em pixels de arte
var grass: Dictionary[Vector2i, bool] = {}  # só visual; some com o bloco
var grid: WorldGrid = WorldGrid.new()
var loot_seed: int = 0  # mesma seed e célula = mesma quantidade no bloco
var _loot: RandomNumberGenerator = RandomNumberGenerator.new()
var _definitions: Dictionary[StringName, BlockDefinition] = {}
var _bodies: Dictionary[Vector2i, StaticBody2D] = {}
var _chunks: Dictionary[Vector2i, Node2D] = {}


func add_block(definition: BlockDefinition, cell: Vector2i) -> void:
	remove_block(cell)
	_definitions[definition.id] = definition
	grid.place(definition, cell)
	if not definition.drops.is_empty():
		_roll_drops(definition, cell)
	var chunk: Vector2i = chunk_of(cell)
	if not chunked:
		_spawn(cell, _chunk_node(chunk))
	elif _chunks.has(chunk):
		_spawn(cell, _chunks[chunk])


# O sorteio vem antes de desenhar: o bloco mostra exatamente o que vai soltar.
func _roll_drops(definition: BlockDefinition, cell: Vector2i) -> void:
	var state: BlockState = grid.get_block(cell)
	if state.drops_rolled:
		return
	_loot.seed = hash([loot_seed, cell])
	state.drops = MiningRules.roll_drops(definition, _loot)
	state.drops_rolled = true


## Carrega os chunks ao redor do centro da tela e descarrega os distantes.
func focus(center: Vector2) -> void:
	var wanted: Rect2i = chunks_around(center, view, LOAD_MARGIN)
	var kept: Rect2i = chunks_around(center, view, KEEP_MARGIN)
	for chunk: Vector2i in _chunks.keys():
		if not kept.has_point(chunk):
			_unload(chunk)
	for y: int in range(wanted.position.y, wanted.end.y):
		for x: int in range(wanted.position.x, wanted.end.x):
			if not _chunks.has(Vector2i(x, y)):
				_load(Vector2i(x, y))


static func chunk_of(cell: Vector2i) -> Vector2i:
	return Vector2i((Vector2(cell) / CHUNK).floor())


static func chunks_around(center: Vector2, area: Vector2, margin: int) -> Rect2i:
	var first: Vector2i = chunk_of(Vector2i(((center - area / 2.0) / TILE).floor())) - Vector2i.ONE * margin
	var last: Vector2i = chunk_of(Vector2i(((center + area / 2.0) / TILE).floor())) + Vector2i.ONE * margin
	return Rect2i(first, last - first + Vector2i.ONE)


func loaded_blocks() -> int:
	return _bodies.size()


func loaded_chunks() -> int:
	return _chunks.size()


func is_loaded(cell: Vector2i) -> bool:
	return _bodies.has(cell)


func remove_block(cell: Vector2i) -> void:
	grass.erase(cell)
	if grid.remove(cell) and _bodies.has(cell):
		_bodies[cell].queue_free()
		_bodies.erase(cell)


func refresh_block(cell: Vector2i) -> void:
	if not _bodies.has(cell):
		return
	var state: BlockState = grid.get_block(cell)
	var definition: BlockDefinition = definition_of(state)
	var lost: float = 1.0 - state.current_health / definition.max_health
	if lost <= 0.0:
		return
	var body: StaticBody2D = _bodies[cell]
	var cracks: Sprite2D = body.get_node_or_null("Cracks")
	if cracks == null:
		cracks = _sprite(CRACKS, body)
		cracks.name = "Cracks"
	cracks.frame = clampi(int(lost * cracks.hframes), 0, cracks.hframes - 1)


## Pisca a dinamite acesa.
func flash_block(cell: Vector2i, on: bool) -> void:
	if _bodies.has(cell):
		var definition: BlockDefinition = definition_of(grid.get_block(cell))
		(_bodies[cell].get_node("Visual") as Sprite2D).texture = definition.lit_texture if on else definition.texture


func definition_of(state: BlockState) -> BlockDefinition:
	return _definitions[state.definition_id]


func _chunk_node(chunk: Vector2i) -> Node2D:
	if not _chunks.has(chunk):
		var node: Node2D = Node2D.new()
		add_child(node)
		_chunks[chunk] = node
	return _chunks[chunk]


func _load(chunk: Vector2i) -> void:
	var node: Node2D = _chunk_node(chunk)
	for y: int in CHUNK:
		for x: int in CHUNK:
			var cell: Vector2i = chunk * CHUNK + Vector2i(x, y)
			if grid.get_block(cell) != null:
				_spawn(cell, node)


## Redesenha a parte da célula no próximo quadro (a grama saiu, por exemplo).
func redraw(cell: Vector2i) -> void:
	if chunked and _chunks.has(chunk_of(cell)):
		_unload(chunk_of(cell))


func _unload(chunk: Vector2i) -> void:
	for y: int in CHUNK:
		for x: int in CHUNK:
			_bodies.erase(chunk * CHUNK + Vector2i(x, y))
	_chunks[chunk].queue_free()
	_chunks.erase(chunk)


func _spawn(cell: Vector2i, parent: Node2D) -> void:
	var definition: BlockDefinition = definition_of(grid.get_block(cell))
	var body: StaticBody2D = StaticBody2D.new()
	body.position = Vector2(cell * TILE) + Vector2.ONE * TILE / 2.0
	if definition.collision_enabled:
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2.ONE * TILE
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = shape
		body.add_child(collision)
	var visual: Sprite2D = _sprite(definition.texture, body)
	visual.name = "Visual"
	visual.frame = _variant(cell, visual.hframes)
	if visual.vframes > 1:
		var drop: DropEntry = definition.drops[0]
		visual.frame_coords.y = drop.row(grid.get_block(cell).drops.get(drop.item_id, 0), visual.vframes)
	if grass.has(cell):
		var tuft: Sprite2D = _sprite(GRASS, body)
		tuft.position.y -= GRASS_ABOVE
		tuft.frame = _variant(cell, tuft.hframes)
	parent.add_child(body)
	_bodies[cell] = body
	refresh_block(cell)  # reaplica o dano já sofrido


# Variantes lado a lado; nos minérios, uma linha por quantidade.
static func _sprite(texture: Texture2D, body: Node2D) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = texture.get_width() / TILE
	sprite.vframes = texture.get_height() / TILE  # a grama tem 20 de altura: uma linha
	sprite.centered = false
	sprite.position = -Vector2.ONE * TILE / 2.0
	body.add_child(sprite)
	return sprite


# Sempre a mesma variante na mesma célula, para não mudar ao recarregar.
static func _variant(cell: Vector2i, count: int) -> int:
	return posmod(hash(cell), count)
