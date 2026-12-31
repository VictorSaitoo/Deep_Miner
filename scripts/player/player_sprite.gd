class_name PlayerSprite
extends Sprite2D
## Anima o minerador a partir do estado do corpo. Não altera movimento nem mineração.

signal stepped

const WALK_FRAMES: int = 4
const STEP_PIXELS: float = 7.0  # distância andada por quadro
const SWING_TIME: float = 0.09
const PICKAXES: Texture2D = preload("res://assets/sprites/player/pickaxe.png")

var tool_level: int = 0
var _walked: float = 0.0
var _clock: float = 0.0
var _pickaxe: Sprite2D = Sprite2D.new()


func _ready() -> void:
	_pickaxe.texture = PICKAXES
	_pickaxe.hframes = 3
	_pickaxe.vframes = 3
	_pickaxe.offset = offset
	add_child(_pickaxe)


func _process(delta: float) -> void:
	var body: CharacterBody2D = get_parent()
	_clock += delta
	var mining: bool = Input.is_action_pressed("mine")
	if mining:
		flip_h = get_global_mouse_position().x < body.global_position.x
	elif absf(body.velocity.x) > 5.0:
		flip_h = body.velocity.x < 0.0
	_pickaxe.visible = mining
	_pickaxe.flip_h = flip_h
	if mining:
		var swing: int = [0, 1, 2][int(_clock / SWING_TIME) % 3]
		frame = 8 + swing
		_pickaxe.frame_coords = Vector2i(swing, clampi(tool_level, 0, 2))
	elif not body.is_on_floor():
		frame = 6 if body.velocity.y < 0.0 else 7
	elif absf(body.velocity.x) <= 5.0:
		frame = int(_clock * 1.6) % 2
	if not body.is_on_floor() or absf(body.velocity.x) <= 5.0:
		_walked = 0.0
		return
	var before: int = int(_walked / STEP_PIXELS)
	_walked += absf(body.velocity.x) * delta
	var now: int = int(_walked / STEP_PIXELS)
	if not mining:
		frame = 2 + now % WALK_FRAMES
	if now != before and now % 2 == 0:
		stepped.emit()
