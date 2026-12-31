class_name InventoryPanel
extends CanvasLayer
## Tela do E: carga e saldo da base em qualquer lugar; na base, também a loja.
## Um item ou melhoria nova entra sozinho, pelos catálogos.

signal purchased(upgrade: UpgradeDefinition)
signal crystal_requested(id: StringName)

const ROW: Vector2 = Vector2(410, 18)
const HINT_WIDTH: float = 230.0

var _progress: Progress
var _inventory: Inventory
var _at_base: bool = false
var _shop_open: bool = false
var _root: Control = Control.new()
var _scroll: ScrollContainer = ScrollContainer.new()
var _rows: VBoxContainer = VBoxContainer.new()
var _bag_tab: Button
var _shop_tab: Button
var _weight: Label
var _footer: Label
var _hint: PanelContainer = PanelContainer.new()
var _hint_title: Label = UiStyle.label("", UiStyle.ACCENT)
var _hint_text: Label = UiStyle.label("")


func setup(progress: Progress, inventory: Inventory) -> void:
	_progress = progress
	_inventory = inventory
	layer = 2
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_root.theme = UiStyle.theme()
	add_child(_root)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.04, 0.03, 0.07, 0.8)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	var body: VBoxContainer = VBoxContainer.new()
	panel.add_child(body)
	var header: HBoxContainer = HBoxContainer.new()
	body.add_child(header)
	_bag_tab = UiStyle.button("Inventário", _show_tab.bind(false))
	_shop_tab = UiStyle.button("Loja", _show_tab.bind(true))
	for tab: Button in [_bag_tab, _shop_tab]:
		tab.toggle_mode = true
		header.add_child(tab)
	_weight = UiStyle.label("")
	_weight.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weight.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_weight)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	_rows.custom_minimum_size.x = ROW.x
	_rows.add_theme_constant_override("separation", 2)
	_scroll.add_child(_rows)
	var bottom: HBoxContainer = HBoxContainer.new()
	body.add_child(bottom)
	_footer = UiStyle.label("", UiStyle.MUTED)
	_footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_footer)
	bottom.add_child(UiStyle.button("Fechar (E)", close))
	_build_hint()
	get_viewport().size_changed.connect(_fit)
	_fit()


func open(at_base: bool, info: String = "") -> void:
	_at_base = at_base
	_shop_open = false
	_footer.text = info
	visible = true
	get_tree().paused = true
	_scroll.scroll_vertical = 0
	refresh()


func close() -> void:
	visible = false
	get_tree().paused = false


## Só vende dentro da base.
func buy(upgrade: UpgradeDefinition) -> void:
	if _at_base and _progress.buy(upgrade):
		purchased.emit(upgrade)
		refresh()


func refresh() -> void:
	for child: Node in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_shop_tab.visible = _at_base
	_bag_tab.set_pressed_no_signal(not _shop_open)
	_shop_tab.set_pressed_no_signal(_shop_open)
	_weight.text = "Peso %d/%d" % [_inventory.current_weight(), _progress.capacity()]
	if _shop_open:
		_fill_shop()
	else:
		_fill_bag()


func _show_tab(shop: bool) -> void:
	_shop_open = shop and _at_base
	_scroll.scroll_vertical = 0
	refresh()


func _fill_bag() -> void:
	var titles: HBoxContainer = _row()
	titles.add_child(_cell("", 150, false))
	for title: String in ["Mochila", "Peso", "Na base"]:
		titles.add_child(_cell(title, 56, true, UiStyle.MUTED))
	for category: String in _categories(ItemCatalog.ALL):
		_heading(category)
		for item: ItemDefinition in ItemCatalog.ALL:
			if item.category == category:
				var carried: int = _inventory.count(item.id)
				_item_row(item.icon, item.display_name, carried, carried * item.weight_per_unit, _progress.stored(item.id))
	_heading("Cristais")
	for crystal: ConsumableDefinition in ConsumableCatalog.ALL:
		var held: bool = _inventory.held == crystal.id
		var stock: int = _progress.stored(crystal.id)
		var row: HBoxContainer = _item_row(crystal.icon, crystal.display_name, 1 if held else 0, crystal.weight if held else 0, stock)
		if _at_base and _progress.level(&"gloves") > 0:
			var take: Button = UiStyle.button("Levando" if held else "Levar", crystal_requested.emit.bind(crystal.id))
			take.disabled = _inventory.held != &"" or stock <= 0
			row.add_child(take)


func _item_row(icon: Texture2D, title: String, carried: int, weight: int, stored: int) -> HBoxContainer:
	var row: HBoxContainer = _row()
	var color: Color = UiStyle.TEXT if carried > 0 or stored > 0 else UiStyle.MUTED
	row.add_child(UiStyle.icon(icon))
	row.add_child(_cell(title, 130, false, color))
	for value: int in [carried, weight, stored]:
		row.add_child(_cell(str(value) if value > 0 else "-", 56, true, color if value > 0 else UiStyle.MUTED))
	return row


func _fill_shop() -> void:
	var balance: HBoxContainer = _row()
	balance.add_child(UiStyle.label("Na base:", UiStyle.MUTED))
	for item: ItemDefinition in ItemCatalog.ALL:
		balance.add_child(UiStyle.icon(item.icon))
		balance.add_child(UiStyle.label(str(_progress.stored(item.id))))
	for category: String in _categories(UpgradeCatalog.ALL):
		_heading(category)
		for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
			if upgrade.category == category:
				_upgrade_row(upgrade)


func _upgrade_row(upgrade: UpgradeDefinition) -> void:
	var level: int = _progress.level(upgrade.id)
	var maxed: bool = level >= upgrade.max_level()
	var row: HBoxContainer = _row()
	row.add_child(UiStyle.icon(upgrade.icon_at(level + 1)))
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	text.add_child(UiStyle.label("%s  (nível %d/%d)" % [upgrade.name_at(mini(level + 1, upgrade.max_level())), level, upgrade.max_level()]))
	var effect: String = "%s: %s" % [upgrade.effect_label, upgrade.value_text(level)]
	if not maxed:
		effect += " → " + upgrade.value_text(level + 1)
	text.add_child(UiStyle.label(effect, UiStyle.MUTED))
	row.add_child(text)
	row.set_meta(&"upgrade", upgrade)
	if maxed:
		row.add_child(UiStyle.label("Máximo", UiStyle.ACCENT))
		return
	var cost: Dictionary = upgrade.costs[level]
	for item: ItemDefinition in ItemCatalog.ALL:
		if cost.has(item.id):
			row.add_child(UiStyle.icon(item.icon))
			row.add_child(UiStyle.label(str(cost[item.id]), UiStyle.TEXT if _progress.stored(item.id) >= cost[item.id] else UiStyle.BAD))
	var button: Button = UiStyle.button("Comprar", buy.bind(upgrade))
	button.disabled = not _progress.can_buy(upgrade)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(button)


# Descrição ao passar o mouse, com a fonte e a escala do jogo (a dica padrão do Godot não segue nenhuma das duas).
func _build_hint() -> void:
	var opaque: StyleBoxFlat = UiStyle.box(Color("1d1728"), UiStyle.ACCENT, 6)
	_hint.add_theme_stylebox_override("panel", opaque)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.visible = false
	var body: VBoxContainer = VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_child(body)
	body.add_child(_hint_title)
	_hint_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_text.custom_minimum_size.x = HINT_WIDTH
	body.add_child(_hint_text)
	_root.add_child(_hint)


func _process(_delta: float) -> void:
	if visible:
		point_at(_root.get_local_mouse_position())


## Mostra a descrição da melhoria sob o ponto, sem sair da tela.
func point_at(mouse: Vector2) -> void:
	var target: UpgradeDefinition = null
	if _shop_open and _area(_scroll).has_point(mouse):
		for row: Control in _rows.get_children():
			if row.has_meta(&"upgrade") and _area(row).has_point(mouse):
				target = row.get_meta(&"upgrade")
	_hint.visible = target != null
	if target == null:
		return
	_hint_title.text = target.display_name
	_hint_text.text = target.description
	_hint.size = Vector2.ZERO  # encolhe até o texto
	var spot: Vector2 = mouse + Vector2(10, 12)
	if spot.y + _hint.size.y > _root.size.y:
		spot.y = mouse.y - _hint.size.y - 6.0
	_hint.position = spot.clamp(Vector2.ZERO, (_root.size - _hint.size).max(Vector2.ZERO)).round()


# Retângulo do controle nas coordenadas da raiz.
func _area(control: Control) -> Rect2:
	return Rect2(control.global_position - _root.global_position, control.size)


# Categorias na ordem em que aparecem no catálogo.
static func _categories(definitions: Array) -> Array[String]:
	var result: Array[String] = []
	for definition: Resource in definitions:
		if not result.has(definition.get("category")):
			result.append(definition.get("category"))
	return result


func _heading(text: String) -> void:
	_rows.add_child(UiStyle.label(text.to_upper(), UiStyle.ACCENT))


func _row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.custom_minimum_size.y = ROW.y
	_rows.add_child(row)
	return row


func _cell(text: String, width: float, right: bool, color: Color = UiStyle.TEXT) -> Label:
	var cell: Label = UiStyle.label(text, color)
	cell.custom_minimum_size.x = width
	cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	return cell


func _fit() -> void:
	var area: Vector2 = UiStyle.fit(self, _root)
	_scroll.custom_minimum_size = Vector2(ROW.x + 12.0, minf(area.y - 76.0, 270.0))


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if visible and key != null and key.pressed and not key.echo and key.physical_keycode in [KEY_ESCAPE, KEY_E]:
		close()
		get_viewport().set_input_as_handled()
