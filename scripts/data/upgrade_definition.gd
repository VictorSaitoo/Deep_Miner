class_name UpgradeDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var description: String
## Custo de cada nível: id do item -> quantidade.
@export var costs: Array[Dictionary] = []
## Valor do atributo no nível 0, 1, 2... (um a mais que os custos).
@export var values: Array[float] = []

@export var category: String = "Outros"  # agrupa na loja
@export var icons: Array[Texture2D] = []  # um por nível, ou um só para todos
@export var level_names: Array[String] = []  # nome próprio de cada nível, se houver
@export var effect_label: String
@export var value_names: Array[String] = []  # palavras no lugar dos números, se houver
@export var display_factor: float = 1.0  # só apresentação: valor mostrado = valor x fator
@export var display_suffix: String = ""


func icon_at(level: int) -> Texture2D:
	return null if icons.is_empty() else icons[clampi(level, 0, icons.size() - 1)]


func name_at(level: int) -> String:
	return display_name if level_names.is_empty() else level_names[clampi(level, 0, level_names.size() - 1)]


## Valor do atributo no nível, pronto para exibir.
func value_text(level: int) -> String:
	if not value_names.is_empty():
		return value_names[level]
	return "%d%s" % [roundi(values[level] * display_factor), display_suffix]


func max_level() -> int:
	return costs.size()


func is_valid() -> bool:
	return id != &"" and not costs.is_empty() and values.size() == costs.size() + 1 \
		and costs.all(func(cost: Dictionary) -> bool: return not cost.is_empty() \
			and cost.values().all(func(amount: int) -> bool: return amount > 0))
