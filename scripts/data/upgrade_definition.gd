class_name UpgradeDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var description: String
@export var cost_item: StringName
## Um custo por nível comprável.
@export var costs: Array[int] = []
## Valor do atributo no nível 0, 1, 2... (um a mais que os custos).
@export var values: Array[float] = []


func max_level() -> int:
	return costs.size()


func is_valid() -> bool:
	return id != &"" and cost_item != &"" and not costs.is_empty() and values.size() == costs.size() + 1 \
		and costs.all(func(cost: int) -> bool: return cost > 0)
