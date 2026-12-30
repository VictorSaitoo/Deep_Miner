class_name WorldView
extends Node2D
## Instancia o visual e a colisão dos blocos do WorldGrid, que guarda o estado.
## Com chunked ligado, só existem nós perto da câmera (decisão 011).

const TILE: int = 16
const CHUNK: int = 16
const LOAD_MARGIN: int = 1  # chunks além da área visível
const KEEP_MARGIN: int = 2  # folga antes de descarregar, para não oscilar
const VIEW: Vector2 = Vector2(480, 270)

var chunked: bool = false
var occluders: bool = false  # sombras do lampião
var _occluder: OccluderPolygon2D
var grid: WorldGrid = WorldGrid.new()
var _definitions: Dictionary[StringName, BlockDefinition] = {}
var _bodies: Dictionary[Vector2i, StaticBody2D] = {}
var _chunks: Dictionary[Vector2i, Node2D] = {}


func add_block(definition: BlockDefinition, cell: Vector2i) -> void:
	remove_block(cell)
	_definitions[definition.id] = definition
	grid.place(definition, cell)
	var chunk: Vector2i = chunk_of(cell)
	if not chunked:
		_spawn(cell, _chunk_node(chunk))
	elif _chunks.has(chunk):
		_spawn(cell, _chunks[chunk])


## Carrega os chunks ao redor do centro da tela e descarrega os distantes.
func focus(center: Vector2) -> void:
	var wanted: Rect2i = chunks_around(center, LOAD_MARGIN)
	var kept: Rect2i = chunks_around(center, KEEP_MARGIN)
	for chunk: Vector2i in _chunks.keys():
		if not kept.has_point(chunk):
			_unload(chunk)
	for y: int in range(wanted.position.y, wanted.end.y):
		for x: int in range(wanted.position.x, wanted.end.x):
			if not _chunks.has(Vector2i(x, y)):
				_load(Vector2i(x, y))


static func chunk_of(cell: Vector2i) -> Vector2i:
	return Vector2i((Vector2(cell) / CHUNK).floor())


static func chunks_around(center: Vector2, margin: int) -> Rect2i:
	var first: Vector2i = chunk_of(Vector2i(((center - VIEW / 2.0) / TILE).floor())) - Vector2i.ONE * margin
	var last: Vector2i = chunk_of(Vector2i(((center + VIEW / 2.0) / TILE).floor())) + Vector2i.ONE * margin
	return Rect2i(first, last - first + Vector2i.ONE)


func loaded_blocks() -> int:
	return _bodies.size()


func loaded_chunks() -> int:
	return _chunks.size()


func is_loaded(cell: Vector2i) -> bool:
	return _bodies.has(cell)


func remove_block(cell: Vector2i) -> void:
	if grid.remove(cell) and _bodies.has(cell):
		_bodies[cell].queue_free()
		_bodies.erase(cell)


func refresh_block(cell: Vector2i) -> void:
	if not _bodies.has(cell):
		return
	var state: BlockState = grid.get_block(cell)
	var definition: BlockDefinition = definition_of(state)
	var lost: float = 1.0 - state.current_health / definition.max_health
	var visual: ColorRect = _bodies[cell].get_child(-1)
	visual.color = definition.color.darkened(lost * 0.7)


## Pisca a dinamite acesa.
func flash_block(cell: Vector2i, on: bool) -> void:
	if _bodies.has(cell):
		_bodies[cell].modulate = Color(3, 3, 3) if on else Color.WHITE


func definition_of(state: BlockState) -> BlockDefinition:
	return _definitions[state.definition_id]


# Só as faces de trás projetam sombra, para o próprio bloco continuar iluminado.
func _new_occluder() -> LightOccluder2D:
	if _occluder == null:
		var half: float = TILE / 2.0
		_occluder = OccluderPolygon2D.new()
		_occluder.polygon = PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
		_occluder.cull_mode = OccluderPolygon2D.CULL_CLOCKWISE
	var node: LightOccluder2D = LightOccluder2D.new()
	node.occluder = _occluder
	return node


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
	var visual: ColorRect = ColorRect.new()
	visual.position = -Vector2.ONE * TILE / 2.0
	visual.size = Vector2.ONE * (TILE - 1)  # 1 px de fresta separa os blocos
	visual.color = definition.color
	body.add_child(visual)
	if definition.speck_color.a > 0.0:
		for spot: Vector2 in [Vector2(2, 3), Vector2(8, 2), Vector2(5, 9), Vector2(10, 8)]:
			var speck: ColorRect = ColorRect.new()
			speck.position = spot
			speck.size = Vector2(3, 3)
			speck.color = definition.speck_color
			visual.add_child(speck)
	if occluders:
		body.add_child(_new_occluder())
		body.move_child(visual, -1)
	parent.add_child(body)
	_bodies[cell] = body
	refresh_block(cell)  # reaplica o dano já sofrido
