class_name ShopPanel
extends CanvasLayer
## Loja da base. Um item novo é um UpgradeDefinition a mais na lista.

signal purchased(upgrade: UpgradeDefinition)

const CATALOG: Array[UpgradeDefinition] = [
	preload("res://resources/upgrades/copper_pickaxe.tres"),
	preload("res://resources/upgrades/boots.tres"),
]
const ITEM_NAMES: Dictionary[StringName, String] = {&"copper": "cobre", &"iron": "ferro"}

var _progress: Progress
var _balance: Label
var _rows: VBoxContainer = VBoxContainer.new()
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
	_rows.position = Vector2(60, 30)
	_rows.size = Vector2(360, 210)
	_rows.add_theme_constant_override("separation", 8)
	add_child(_rows)
	_balance = _text("")
	for upgrade: UpgradeDefinition in CATALOG:
		_text("%s: %s" % [upgrade.display_name, upgrade.description])
		var button: Button = _button()
		button.pressed.connect(buy.bind(upgrade))
		_buttons.append(button)
	var close_button: Button = _button()
	close_button.text = "Fechar (Esc)"
	close_button.pressed.connect(close)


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
	_balance.text = "LOJA DA BASE\nVocê tem %d de cobre e %d de ferro" % [_progress.bank, _progress.bank_iron]
	for i: int in CATALOG.size():
		var upgrade: UpgradeDefinition = CATALOG[i]
		var owned: bool = _progress.owns(upgrade.id)
		_buttons[i].text = "Já comprado" if owned else "Comprar: %d de %s" % [upgrade.cost, ITEM_NAMES[upgrade.cost_item]]
		_buttons[i].disabled = owned or not _progress.can_buy(upgrade)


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
