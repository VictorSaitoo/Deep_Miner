class_name RecipeDefinition
extends Resource
## Transforma itens da base em um item. Com `seconds` = 0, é feito na hora, na loja.

@export var id: StringName
@export var display_name: String
@export var description: String
@export var inputs: Dictionary = {}  # id do item -> quantidade por unidade
@export var output: StringName
@export var seconds: float = 0.0  # por unidade, sem carvão
@export var icon: Texture2D


func is_valid() -> bool:
	return id != &"" and output != &"" and seconds >= 0.0 and is_finite(seconds) and not inputs.is_empty() \
		and inputs.values().all(func(amount: int) -> bool: return amount > 0)
