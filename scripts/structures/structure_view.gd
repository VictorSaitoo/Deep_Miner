class_name StructureView
extends Node2D
## Desenha o acampamento e o cofre e responde o que há perto do jogador. As regras do saque ficam na expedição.

const TILE: int = 16
const CAMP: Texture2D = preload("res://assets/sprites/structures/camp.png")
const FIRE: Texture2D = preload("res://assets/sprites/structures/fire.png")
const CHEST: Texture2D = preload("res://assets/sprites/structures/chest.png")
const VAULT: Texture2D = preload("res://assets/sprites/structures/vault.png")
const VAULT_DOOR: Texture2D = preload("res://assets/sprites/structures/vault_door.png")
const VAULT_OPEN: Texture2D = preload("res://assets/sprites/structures/vault_open.png")
const FIRE_X: float = 54.0  # posições dentro do desenho, sem espelhar
const CAMP_CHEST_X: float = 90.0
const VAULT_CHEST_X: float = 62.0
const REACH: float = 22.0
const FIRE_REACH: float = 40.0
const GLINT_REACH: float = 96.0  # 6 blocos

var list: Array[Dictionary] = []
var _fires: Array[Sprite2D] = []
var _parts: Array[Dictionary] = []  # nós de cada estrutura, na mesma ordem
var _glint: Node2D = Node2D.new()
var _clock: float = 0.0
var _eye: Vector2


func setup(structures: Array[Dictionary]) -> void:
	list = structures
	for structure: Dictionary in list:
		var parts: Dictionary = {}
		var room: Rect2 = _room(structure)
		if structure["kind"] == "camp":
			_sprite(CAMP, room.position, 1, structure["flip"])
			var fire: Sprite2D = _sprite(FIRE, Vector2(fire_of(structure).x - 16.0, room.end.y - 40.0), 4, false)
			_fires.append(fire)
			parts["chest"] = _sprite(CHEST, Vector2(_chest_x(structure) - 12.0, room.end.y - 16.0), 2, false)
		else:
			parts["inside"] = _sprite(VAULT, room.position, 2, structure["flip"])
			var door: Vector2 = Vector2(StructurePlanner.door_cells(structure)[0] * TILE)
			parts["door"] = _sprite(VAULT_DOOR, door, 1, structure["flip"])
			(parts["door"] as Sprite2D).z_index = 1
			parts["open"] = _sprite(VAULT_OPEN, Vector2(room.end.x - 32.0 if structure["flip"] else room.position.x, room.end.y - 32.0), 1, structure["flip"])
		_parts.append(parts)
	_glint.z_index = 7  # por cima do escuro
	_glint.draw.connect(_draw_glint)
	add_child(_glint)
	refresh()


## Chamado depois de cada saque ou porta aberta.
func refresh() -> void:
	for i: int in list.size():
		var parts: Dictionary = _parts[i]
		if parts.has("chest"):
			(parts["chest"] as Sprite2D).frame = int(is_empty(list[i]))
		else:
			(parts["inside"] as Sprite2D).frame = int(is_empty(list[i]))
			(parts["door"] as Sprite2D).visible = not list[i]["open"]
			(parts["open"] as Sprite2D).visible = list[i]["open"]


func follow(eye: Vector2) -> void:
	_eye = eye


func _process(delta: float) -> void:
	_clock += delta
	for fire: Sprite2D in _fires:
		fire.frame = int(_clock * 9.0) % 4
	_glint.queue_redraw()


static func is_empty(structure: Dictionary) -> bool:
	return structure["loot"].values().all(func(amount: Variant) -> bool: return int(amount) <= 0)


## Baú com algo dentro ao alcance; vazio se não houver. O do cofre só com a porta aberta.
func chest_near(at: Vector2) -> Dictionary:
	for structure: Dictionary in list:
		if not is_empty(structure) and structure.get("open", true) and _close(at, Vector2(_chest_x(structure), _room(structure).end.y - 11.0), REACH):
			return structure
	return {}


## Cofre trancado cuja porta está ao alcance.
func door_near(at: Vector2) -> Dictionary:
	for structure: Dictionary in list:
		if structure["kind"] == "vault" and not structure["open"] and _close(at, door_of(structure), REACH + 4.0):
			return structure
	return {}


func vault() -> Dictionary:
	for structure: Dictionary in list:
		if structure["kind"] == "vault":
			return structure
	return {}


func at_fire(at: Vector2) -> bool:
	return list.any(func(structure: Dictionary) -> bool: return structure["kind"] == "camp" and _close(at, fire_of(structure), FIRE_REACH))


## Luzes próprias, para a névoa: x e y em pixels e alcance em blocos.
func lamps() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for structure: Dictionary in list:
		if structure["kind"] == "camp":
			result.append(Vector3(fire_of(structure).x, fire_of(structure).y - 6.0, 6.5))
	return result


## Para a bússola: a estrutura com saque mais próxima, ou null.
func nearest_loot(from: Vector2) -> Variant:
	var best: Variant = null
	for structure: Dictionary in list:
		var at: Vector2 = _room(structure).get_center()
		if not is_empty(structure) and (best == null or from.distance_to(at) < from.distance_to(best)):
			best = at
	return best


static func fire_of(structure: Dictionary) -> Vector2:
	return Vector2(_mirrored(structure, FIRE_X), _room(structure).end.y - 11.0)


static func door_of(structure: Dictionary) -> Vector2:
	return Vector2(StructurePlanner.door_cells(structure)[1] * TILE) + Vector2(8, 5)


static func _chest_x(structure: Dictionary) -> float:
	return _mirrored(structure, CAMP_CHEST_X if structure["kind"] == "camp" else VAULT_CHEST_X)


static func _mirrored(structure: Dictionary, x: float) -> float:
	var room: Rect2 = _room(structure)
	return room.end.x - x if structure["flip"] else room.position.x + x


static func _room(structure: Dictionary) -> Rect2:
	var room: Rect2i = StructurePlanner.inner(structure)
	return Rect2(room.position * TILE, room.size * TILE)


static func _close(at: Vector2, target: Vector2, reach: float) -> bool:
	return absf(at.x - target.x) <= reach and absf(at.y - target.y) <= 18.0


func _sprite(texture: Texture2D, at: Vector2, frames: int, flip: bool) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = frames
	sprite.centered = false
	sprite.position = at
	sprite.flip_h = flip
	sprite.z_index = -5
	add_child(sprite)
	return sprite


# A pedra da chave brilha de perto, mesmo escondida.
func _draw_glint() -> void:
	var target: Dictionary = vault()
	if target.is_empty() or target["key_taken"] or target["open"]:
		return
	var at: Vector2 = Vector2(StructurePlanner.key_cell(target) * TILE) + Vector2(8, 8)
	var pulse: float = sin(_clock * 3.0)
	if at.distance_to(_eye) > GLINT_REACH or pulse < 0.0:
		return
	var arm: float = 1.0 + roundf(pulse * 2.0)
	_glint.draw_rect(Rect2(at - Vector2(arm, 0), Vector2(arm * 2.0 + 1.0, 1)), Color("fff3a0"))
	_glint.draw_rect(Rect2(at - Vector2(0, arm), Vector2(1, arm * 2.0 + 1.0)), Color("fff3a0"))
