class_name UpgradeDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var description: String
## Custo de cada nível: id do item -> quantidade.
@export var costs: Array[Dictionary] = []
## Valor do atributo no nível 0, 1, 2... (um a mais que os custos).
@export var values: Array[float] = []


func max_level() -> int:
	return costs.size()


func is_valid() -> bool:
	return id != &"" and not costs.is_empty() and values.size() == costs.size() + 1 \
		and costs.all(func(cost: Dictionary) -> bool: return not cost.is_empty() \
			and cost.values().all(func(amount: int) -> bool: return amount > 0))
