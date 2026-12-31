class_name ConsumableDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var duration: float = 30.0  # segundos
@export var weight: int = 3
@export var speed_factor: float = 1.0
@export var jump_factor: float = 1.0  # multiplica a altura do pulo
@export var mining_factor: float = 1.0
@export var fall_factor: float = 1.0  # multiplica o dano de queda
@export var icon: Texture2D
