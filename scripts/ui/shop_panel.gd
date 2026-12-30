class_name ShopPanel
extends CanvasLayer
## Loja da base. Um item novo é um UpgradeDefinition a mais na lista.

signal purchased(upgrade: UpgradeDefinition)
signal crystal_requested(id: StringName)

var held: StringName = &""
var _crystals: Array[Button] = []

var _progress: Progress
var _balance: Label
var _rows: VBoxContainer = VBoxContainer.new()
var _scroll: ScrollContainer = ScrollContainer.new()
var _buttons: Array[Button] = []


func setup(progress: Progress) -> void:
	_progress = progress
	layer = 2
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var background: ColorRect = ColorRect.new()
	background.size = Vector2(480, 270)
	background.color = Color(0.05, 0.04, 0.06, 0.94)
	add_child(background)
	_scroll.position = Vector2(60, 10)
	_scroll.size = Vector2(360, 250)
	add_child(_scroll)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 4)
	_scroll.add_child(_rows)
	_balance = _text("")
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		_text("%s: %s" % [upgrade.display_name, upgrade.description])
		var button: Button = _button()
		button.pressed.connect(buy.bind(upgrade))
		_buttons.append(button)
	for crystal: ConsumableDefinition in ConsumableCatalog.ALL:
		var take: Button = _button()
		take.pressed.connect(func() -> void: crystal_requested.emit(crystal.id))
		_crystals.append(take)
	var close_button: Button = _button()
	close_button.text = "Fechar (Esc)"
	close_button.pressed.connect(close)


func refresh() -> void:
	_refresh()


func open() -> void:
	visible = true
	get_tree().paused = true
	_refresh()


func close() -> void:
	visible = false
	get_tree().paused = false


func buy(upgrade: UpgradeDefinition) -> void:
	if _progress.buy(upgrade):
		purchased.emit(upgrade)
		_refresh()


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if visible and key != null and key.pressed and not key.echo and key.physical_keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


func _refresh() -> void:
	_balance.text = "LOJA DA BASE\nVocê tem %s" % ItemCatalog.describe(_progress.storage)
	for i: int in UpgradeCatalog.ALL.size():
		var upgrade: UpgradeDefinition = UpgradeCatalog.ALL[i]
		var current: int = _progress.level(upgrade.id)
		var maxed: bool = current >= upgrade.max_level()
		_buttons[i].text = "Já comprado" if maxed else "Comprar: " + ItemCatalog.describe(upgrade.costs[current])
		_buttons[i].disabled = not _progress.can_buy(upgrade)


	for i: int in ConsumableCatalog.ALL.size():
		var crystal: ConsumableDefinition = ConsumableCatalog.ALL[i]
		var stock: int = _progress.stored(crystal.id)
		_crystals[i].visible = _progress.level(&"gloves") > 0
		_crystals[i].text = "Levar %s (%d na base)" % [crystal.display_name, stock]
		if held == crystal.id:
			_crystals[i].text = "Levando %s" % crystal.display_name
		_crystals[i].disabled = held != &"" or stock <= 0


func _text(content: String) -> Label:
	var label: Label = Label.new()
	label.text = content
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 10)
	_rows.add_child(label)
	return label


func _button() -> Button:
	var button: Button = Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 10)
	_rows.add_child(button)
	return button
