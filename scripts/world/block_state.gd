class_name BlockState
extends RefCounted

var definition_id: StringName
var grid_position: Vector2i
var current_health: float
var is_destroyed: bool = false
var drops: Dictionary[StringName, int] = {}  # sorteados uma única vez
var drops_rolled: bool = false
