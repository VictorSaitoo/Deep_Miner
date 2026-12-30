class_name FogOfWar
extends Node2D
## Esconde o nunca visto, escurece o explorado e carrega a luz do lampião.
## A memória vale só para a mina atual e não é salva.

const TILE: int = 16

var radius: float = 5.0  # percepção, em tiles
var depth: int = 0  # blocos enxergados para dentro das paredes
var reduced: bool = false  # acessibilidade: escurece menos
var _size: Vector2i
var _surface: int
var _image: Image
var _texture: ImageTexture
var _visible: Dictionary[Vector2i, bool] = {}
var _explored: Dictionary[Vector2i, bool] = {}
var _ambient: CanvasModulate = CanvasModulate.new()
var _light: PointLight2D = PointLight2D.new()
var _last_cell: Vector2i = Vector2i(-999, -999)
var _dirty: bool = true


func setup(map_size: Vector2i, surface: int) -> void:
	_size = map_size
	_surface = surface
	z_index = 5
	_image = Image.create_empty(map_size.x, map_size.y, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)
	var sprite: Sprite2D = Sprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2.ONE * TILE
	sprite.texture = _texture
	add_child(sprite)
	add_child(_ambient)
	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
	var glow: GradientTexture2D = GradientTexture2D.new()
	glow.gradient = gradient
	glow.width = 256
	glow.height = 256
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	_light.texture = glow
	_light.color = Color(1.0, 0.85, 0.6)
	_light.energy = 0.55
	_light.shadow_enabled = true
	_light.shadow_item_cull_mask = 2  # sombras só no fundo; os blocos ficam sempre claros
	_light.shadow_color = Color(0, 0, 0, 0.6)
	add_child(_light)


## Chamado a cada quadro; só recalcula quando muda de tile ou o mapa muda.
func follow(grid: WorldGrid, eye: Vector2) -> void:
	_light.position = eye
	_light.texture_scale = (radius + 1.0) * TILE * 2.0 / 256.0
	_ambient.color = Color(0.95, 0.95, 0.95) if reduced else Color(0.82, 0.82, 0.86)
	var cell: Vector2i = Vector2i((eye / TILE).floor())
	if cell == _last_cell and not _dirty:
		return
	_last_cell = cell
	_dirty = false
	_visible = Visibility.compute(grid, eye, radius, depth)
	_explored.merge(_visible)
	_repaint()


func invalidate() -> void:
	_dirty = true


func is_visible_cell(cell: Vector2i) -> bool:
	return cell.y < _surface or _visible.has(cell)


func is_explored(cell: Vector2i) -> bool:
	return cell.y < _surface or _explored.has(cell)


func _repaint() -> void:
	var dim: float = 0.3 if reduced else 0.55
	_image.fill(Color(0.02, 0.01, 0.03, 1.0))
	_image.fill_rect(Rect2i(0, 0, _size.x, _surface), Color.TRANSPARENT)  # céu
	for cell: Vector2i in _explored:
		# O céu nunca escurece.
		if cell.y >= _surface and Rect2i(Vector2i.ZERO, _size).has_point(cell):
			_image.set_pixelv(cell, Color(0.02, 0.01, 0.03, 0.0 if _visible.has(cell) else dim))
	_texture.update(_image)
