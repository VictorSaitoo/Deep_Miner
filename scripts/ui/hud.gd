class_name Hud
extends CanvasLayer
## Painel fixo, avisos e telas de ajuda, morte e confirmação. Só exibe; as regras ficam fora daqui.

signal reset_confirmed
signal export_requested
signal paths_requested

const KEYS: Array[Array] = [
	["A / D", "andar"], ["Espaço", "pular"], ["S + Espaço", "descer da plataforma"],
	["Mouse", "mirar; segure para minerar"], ["E", "inventário (e loja, na base)"], ["F", "usar o cristal guardado"],
	["N", "nova mina (na base)"], ["R", "resgate: conta como morte"], ["L", "clarear o escuro"],
	["F3", "desempenho"], ["F11", "tela cheia"], ["Esc", "continuar / pausar"],
]
const TIPS: String = "Desça, colete e volte à base: entrar nela guarda a carga e cura.\n\nQuedas altas machucam. Morrer custa o que você carrega.\n\nDinamite: bata para acender e corra!"
const BAR: float = 78.0

var _inventory: Inventory
var _settings: GameSettings
var _root: Control = Control.new()
var _health: ColorRect
var _health_text: Label
var _load: ColorRect
var _load_text: Label
var _tool_icon: TextureRect
var _tool_text: Label
var _status: VBoxContainer = VBoxContainer.new()
var _status_key: String = ""
var _hint: Label
var _hint_box: PanelContainer
var _notice: Label
var _notice_box: PanelContainer
var _debug: Label
var _overlay: ColorRect = ColorRect.new()
var _screen: PanelContainer = PanelContainer.new()
var _notice_time: float = 0.0


func setup(inventory: Inventory, settings: GameSettings = null) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_inventory = inventory
	_settings = settings if settings != null else GameSettings.new()
	_root.theme = UiStyle.theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build_panel()
	_hint_box = _floating(-6.0)
	_hint = UiStyle.label("", UiStyle.MUTED)
	_hint_box.add_child(_hint)
	_notice_box = _floating(-32.0)
	_notice = UiStyle.label("", UiStyle.ACCENT)
	_notice_box.add_child(_notice)
	_debug = UiStyle.label("", UiStyle.MUTED)
	_debug.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
	_debug.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_debug.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_debug.visible = false
	_root.add_child(_debug)
	_overlay.color = Color(0.04, 0.03, 0.07, 0.8)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	_root.add_child(_overlay)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	center.add_child(_screen)
	get_viewport().size_changed.connect(_fit)
	_fit()


func refresh(health: int, progress: Progress, hint: String, effects: Dictionary[StringName, float], debug: String = "") -> void:
	_health.size.x = roundf(BAR * clampf(health / 100.0, 0.0, 1.0))
	_health_text.text = str(maxi(health, 0))
	var weight: int = _inventory.current_weight()
	var fill: float = float(weight) / progress.capacity()
	_load.size.x = roundf(BAR * clampf(fill, 0.0, 1.0))
	_load.color = Color("e8743b") if fill >= 0.9 else Color("d9a441")
	_load_text.text = "%d/%d" % [weight, progress.capacity()]
	var pickaxe: UpgradeDefinition = UpgradeCatalog.find(&"copper_pickaxe")
	_tool_icon.texture = pickaxe.icon_at(progress.pickaxe_level)
	_tool_text.text = pickaxe.name_at(progress.pickaxe_level)
	_refresh_status(effects)
	_hint.text = hint
	_hint_box.visible = hint != ""
	_debug.text = debug


func toggle_debug() -> void:
	_debug.visible = not _debug.visible


func notify(message: String) -> void:
	_notice.text = message
	_notice_time = 3.0


func toggle_help() -> void:
	if _overlay.visible:
		_overlay.visible = false
		get_tree().paused = false
	else:
		_show_help()


func show_death(reason: String, lost: Dictionary[StringName, int]) -> void:
	var body: VBoxContainer = _open_screen("VOCÊ MORREU", UiStyle.BAD)
	body.add_child(_paragraph(reason, 260))
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for item: ItemDefinition in ItemCatalog.ALL:
		if lost.get(item.id, 0) > 0:
			row.add_child(UiStyle.icon(item.icon))
			row.add_child(UiStyle.label("-%d " % lost[item.id], UiStyle.BAD))
	if row.get_child_count() == 0:
		row.add_child(UiStyle.label("Você não perdeu nada."))
	body.add_child(row)
	body.add_child(_buttons([["Voltar à base (Esc)", toggle_help]]))


func show_exported(path: String) -> void:
	var body: VBoxContainer = _open_screen("ESTATÍSTICAS", UiStyle.ACCENT)
	body.add_child(_paragraph("Copiadas! Cole onde quiser com Ctrl+V.\n\nTambém salvas em:", 320))
	var file: Label = _paragraph(path, 320)
	file.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	body.add_child(file)
	body.add_child(_buttons([["Continuar (Esc)", toggle_help]]))


func show_paths(path: String, trips: int) -> void:
	var body: VBoxContainer = _open_screen("CAMINHOS", UiStyle.ACCENT)
	body.add_child(_paragraph("O mapa de %d expedições foi aberto no navegador.\n\nTambém salvo em:" % trips if trips > 0
		else "Nenhuma expedição registrada ainda. Saia da base, explore e volte!", 320))
	if trips > 0:
		var file: Label = _paragraph(path, 320)
		file.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		body.add_child(file)
	body.add_child(_buttons([["Continuar (Esc)", toggle_help]]))


func _show_help() -> void:
	var body: VBoxContainer = _open_screen("DEEP MINER", UiStyle.ACCENT)
	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	body.add_child(columns)
	var keys: GridContainer = GridContainer.new()
	keys.columns = 2
	keys.add_theme_constant_override("h_separation", 8)
	keys.add_theme_constant_override("v_separation", 0)
	for entry: Array in KEYS:
		keys.add_child(UiStyle.label(entry[0], UiStyle.ACCENT))
		keys.add_child(UiStyle.label(entry[1]))
	columns.add_child(keys)
	var side: VBoxContainer = VBoxContainer.new()
	var tips: Label = UiStyle.label(TIPS, UiStyle.MUTED)
	tips.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tips.custom_minimum_size.x = 190
	tips.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(tips)
	side.add_child(_slider("Efeitos", _settings.effects_volume, _settings.set_effects_volume))
	side.add_child(_slider("Ambiente", _settings.ambient_volume, _settings.set_ambient_volume))
	columns.add_child(side)
	body.add_child(_buttons([["Continuar", toggle_help], ["Copiar estatísticas", export_requested.emit], ["Ver caminhos", paths_requested.emit], ["Apagar progresso", _ask_reset]]))


# Apagar exige um segundo clique.
func _ask_reset() -> void:
	var body: VBoxContainer = _open_screen("APAGAR TUDO?", UiStyle.BAD)
	body.add_child(_paragraph("Itens da base, melhorias, estatísticas, caminhos e recorde serão zerados.", 280))
	body.add_child(_buttons([["Cancelar", _show_help], ["Sim, apagar tudo", reset_confirmed.emit]]))


func _open_screen(title: String, color: Color) -> VBoxContainer:
	for child: Node in _screen.get_children():
		_screen.remove_child(child)
		child.queue_free()
	var body: VBoxContainer = VBoxContainer.new()
	body.add_theme_constant_override("separation", 5)
	var heading: Label = UiStyle.label(title, color, UiStyle.TITLE_SIZE)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(heading)
	_screen.add_child(body)
	_screen.reset_size()
	_overlay.visible = true
	get_tree().paused = true
	return body


func _paragraph(text: String, width: float) -> Label:
	var node: Label = UiStyle.label(text)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.custom_minimum_size.x = width
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return node


func _buttons(entries: Array) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	for entry: Array in entries:
		row.add_child(UiStyle.button(entry[0], entry[1]))
	return row


func _slider(text: String, value: float, apply: Callable) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	var title: Label = UiStyle.label(text)
	title.custom_minimum_size.x = 56
	row.add_child(title)
	var slider: HSlider = HSlider.new()
	slider.max_value = 100
	slider.step = 5
	slider.value = roundf(value * 100.0)
	slider.focus_mode = Control.FOCUS_NONE
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	var number: Label = UiStyle.label("%d%%" % slider.value)
	number.custom_minimum_size.x = 30
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(number)
	slider.value_changed.connect(func(percent: float) -> void:
		number.text = "%d%%" % percent
		apply.call(percent / 100.0))
	return row


func _build_panel() -> void:
	var column: VBoxContainer = VBoxContainer.new()
	column.position = Vector2(6, 6)
	column.add_theme_constant_override("separation", 3)
	_root.add_child(column)
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(panel)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 1)
	panel.add_child(rows)
	var health_row: Array = _bar_row(load("res://assets/sprites/icons/heart.png"), Color("e8434f"))
	_health = health_row[1]
	_health_text = health_row[2]
	rows.add_child(health_row[0])
	var load_row: Array = _bar_row(load("res://assets/sprites/icons/backpack.png"), Color("d9a441"))
	_load = load_row[1]
	_load_text = load_row[2]
	rows.add_child(load_row[0])
	var tool_row: HBoxContainer = HBoxContainer.new()
	_tool_icon = UiStyle.icon(null)
	_tool_text = UiStyle.label("")
	tool_row.add_child(_tool_icon)
	tool_row.add_child(_tool_text)
	rows.add_child(tool_row)
	_status.add_theme_constant_override("separation", 2)
	column.add_child(_status)


## Devolve [linha, barra, texto].
func _bar_row(texture: Texture2D, color: Color) -> Array:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_child(UiStyle.icon(texture))
	var frame: ColorRect = ColorRect.new()
	frame.color = Color("0e0a15")
	frame.custom_minimum_size = Vector2(BAR + 2.0, 8)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(frame)
	var bar: ColorRect = ColorRect.new()
	bar.color = color
	bar.position = Vector2(1, 1)
	bar.size = Vector2(BAR, 6)
	frame.add_child(bar)
	var text: Label = UiStyle.label("")
	text.custom_minimum_size.x = 46
	row.add_child(text)
	return [row, bar, text]


# Cristal guardado e efeitos: só aparecem quando existem.
func _refresh_status(effects: Dictionary[StringName, float]) -> void:
	var lines: Array[Array] = []
	if _inventory.held != &"":
		lines.append([_inventory.held, "F: usar", UiStyle.TEXT])
	for id: StringName in effects:
		lines.append([id, "ativo %ds" % ceili(effects[id]), UiStyle.ACCENT])
	var key: String = str(lines)
	if key == _status_key:
		return
	_status_key = key
	for child: Node in _status.get_children():
		_status.remove_child(child)
		child.queue_free()
	for line: Array in lines:
		var panel: PanelContainer = PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var row: HBoxContainer = HBoxContainer.new()
		row.add_child(UiStyle.icon(ConsumableCatalog.find(line[0]).icon))
		row.add_child(UiStyle.label(line[1], line[2]))
		panel.add_child(row)
		_status.add_child(panel)


func _floating(bottom: float) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_top = bottom
	panel.offset_bottom = bottom
	panel.visible = false
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(panel)
	return panel


func _fit() -> void:
	UiStyle.fit(self, _root)


func _process(delta: float) -> void:
	_notice_time -= delta
	if _notice_box != null:
		_notice_box.visible = _notice_time > 0.0


func _unhandled_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_ESCAPE:
		toggle_help()
	elif key.physical_keycode == KEY_F11:
		var full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
