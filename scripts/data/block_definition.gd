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
@export var speck_color: Color = Color(0, 0, 0, 0)  # pintas do minério
@export var fuse_time: float = 0.0  # > 0: ao ser golpeado acende e explode
@export var blast_proof: bool = false  # minérios sobrevivem a explosões


## Lista de problemas; vazia quando a definição é válida.
func validate(known_items: Array[StringName]) -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id vazio")
	if not is_finite(max_health) or max_health <= 0.0:
		errors.append("max_health deve ser positivo")
	if fuse_time < 0.0:
		errors.append("fuse_time negativo")
	if minimum_tool_level < 0:
		errors.append("minimum_tool_level negativo")
	for entry: DropEntry in drops:
		if entry == null or not entry.is_valid():
			errors.append("drop inválido")
		elif not known_items.has(entry.item_id):
			errors.append("item desconhecido: %s" % entry.item_id)
	return errors
