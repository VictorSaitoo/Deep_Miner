class_name CompassArrow
extends Node2D
## Seta em volta do jogador enquanto a bússola funciona.

const DISTANCE: float = 26.0

var target: Vector2
var active: bool = false


func _ready() -> void:
	z_index = 11


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	var way: Vector2 = global_position.direction_to(target)
	var side: Vector2 = way.orthogonal()
	var tip: Vector2 = way * (DISTANCE + 8.0)
	var back: Vector2 = way * DISTANCE
	draw_colored_polygon([tip + way * 2.0, back + side * 6.5 - way, back - side * 6.5 - way] as PackedVector2Array, Color("17121f"))
	draw_colored_polygon([tip, back + side * 4.5, back - side * 4.5] as PackedVector2Array, Color("ffd75e"))
