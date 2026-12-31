class_name ItemDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var base_value: int = 0
@export var weight_per_unit: int = 0  # unidades de peso; deve ser positivo
@export var icon: Texture2D
@export var category: String = "Outros"  # agrupa na tela de inventário
