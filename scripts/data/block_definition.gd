class_name BlockDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var max_health: float = 1.0
@export var required_tool_id: StringName = &""
@export var minimum_tool_level: int = 0
@export var drops: Array[DropEntry] = []
@export var collision_enabled: bool = true
@export var color: Color = Color.WHITE  # visual provisório
