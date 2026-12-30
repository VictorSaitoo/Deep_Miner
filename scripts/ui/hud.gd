class_name Hud
extends CanvasLayer
## Painel, avisos e tela de ajuda/pausa. Só exibe; as regras ficam fora daqui.

const HELP: String = """DEEP MINER

Desça, colete cobre e volte à base para protegê-lo.
Quedas altas machucam. Morrer custa metade do cobre carregado.

A/D: andar    Espaço: pular    S + Espaço: descer plataforma
Mouse: mirar    Botão esquerdo: minerar
Entrar na base deposita e cura. E: loja, N: nova mina
A mochila tem limite de peso. F: usar cristal (com luvas)\nDinamite: bata para acender e corra.
O ferro fica no fundo e exige a picareta de cobre.
R: resgate (perde metade dos minérios)    F3: desempenho    L: clarear

Esc: continuar / pausar"""

var _inventory: Inventory
var _panel: ColorRect
var _screen: Label
var _reset: Button = Button.new()
var _confirm: Button = Button.new()
var _cancel: Button = Button.new()

signal reset_confirmed
signal export_requested

var _export: Button = Button.new()
var _info: Label
var _hint: Label
var _notice: Label
var _health: ColorRect = ColorRect.new()
var _overlay: ColorRect = ColorRect.new()
var _notice_time: float = 0.0


func setup(inventory: Inventory) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_inventory = inventory
	var panel: ColorRect = ColorRect.new()
	panel.position = Vector2(20, 4)
	panel.size = Vector2(330, 66)
	panel.color = Color(0, 0, 0, 0.55)
	add_child(panel)
	_health.position = Vector2(24, 8)
	_health.size = Vector2(100, 5)
	_health.color = Color("d9534f")
	add_child(_health)
	_info = _label(Vector2(24, 15))
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.size.x = 322.0
	_panel = panel
	_hint = _label(Vector2(20, 252))
	_notice = _label(Vector2(20, 74))
	_overlay.size = Vector2(480, 270)
	_overlay.color = Color(0.05, 0.04, 0.06, 0.92)
	_overlay.visible = false
	add_child(_overlay)
	_screen = _label(Vector2.ZERO, _overlay)
	_screen.size = _overlay.size
	_screen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_screen.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_setup_buttons()


# Botões da tela de ajuda: apagar exige um segundo clique em "Sim".
func _setup_buttons() -> void:
	var buttons: Array[Button] = [_reset, _confirm, _cancel]
	var texts: Array[String] = ["Apagar progresso", "Sim, apagar tudo", "Cancelar"]
	var positions: Array[Vector2] = [Vector2(190, 238), Vector2(130, 238), Vector2(260, 238)]
	for i: int in buttons.size():
		buttons[i].text = texts[i]
		buttons[i].position = positions[i]
		buttons[i].size = Vector2(100 if i == 0 else 90, 18)
		buttons[i].focus_mode = Control.FOCUS_NONE
		buttons[i].add_theme_font_size_override("font_size", 9)
		_overlay.add_child(buttons[i])
	_reset.position.x = 130
	_export.text = "Copiar estatísticas"
	_export.position = Vector2(250, 238)
	_export.size = Vector2(120, 18)
	_export.focus_mode = Control.FOCUS_NONE
	_export.add_theme_font_size_override("font_size", 9)
	_export.pressed.connect(func() -> void: export_requested.emit())
	_overlay.add_child(_export)
	# Tamanho definido já com a fonte menor, para os botões não se sobreporem.
	_reset.position = Vector2(90, 245)
	_reset.size = Vector2(130, 18)
	_export.position = Vector2(260, 245)
	_export.size = Vector2(130, 18)
	_reset.pressed.connect(_ask_reset)
	_confirm.pressed.connect(func() -> void: reset_confirmed.emit())
	_cancel.pressed.connect(func() -> void: _show_screen(HELP))


func _ask_reset() -> void:
	_screen.text = "APAGAR TODO O PROGRESSO?\n\nCobre da base, picareta e recorde serão zerados."
	_set_buttons(false, true)


func _set_buttons(reset: bool, confirm: bool) -> void:
	_reset.visible = reset
	_export.visible = reset
	_confirm.visible = confirm
	_cancel.visible = confirm


func refresh(health: int, progress: Progress, depth: int, seed_value: int, hint: String, crystals: String = "") -> void:
	_health.size.x = health
	var carried: Dictionary[StringName, int] = {}
	for item_id: StringName in ItemCatalog.ids():
		carried[item_id] = _inventory.count(item_id)
	_info.text = "Mochila %d/%d: %s\nBase: %s\nPicareta %d  Botas %s  Lampião %d  Prof. %d/%d  Seed %d" % [
		_inventory.current_weight(), progress.capacity(), ItemCatalog.describe(carried),
		ItemCatalog.describe(progress.storage), progress.pickaxe_level + 1, "sim" if progress.has_boots else "não",
		progress.level(&"lantern") + 1, depth, progress.max_depth, seed_value]
	if crystals != "":
		_info.text += "\n" + crystals
	_panel.size.y = 16.0 + _info.get_line_count() * 13.0
	_notice.position.y = _panel.size.y + 8.0
	_hint.text = hint


func notify(message: String) -> void:
	_notice.text = message
	_notice_time = 3.0


func toggle_help() -> void:
	if _overlay.visible:
		_overlay.visible = false
		get_tree().paused = false
	else:
		_show_screen(HELP)


func show_death(reason: String, lost: Dictionary[StringName, int]) -> void:
	_show_screen("VOCÊ MORREU\n\n%s\nVocê perdeu %s.\n\nEsc: voltar à base" % [reason, ItemCatalog.describe(lost)])


func show_exported(path: String) -> void:
	_show_screen("Estatísticas copiadas!\nCole na conversa (Ctrl+V).\n\nTambém salvas em:\n%s\n\nEsc: continuar" % path)
	_screen.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY


func _show_screen(text: String) -> void:
	_screen.text = text
	_set_buttons(text == HELP, false)
	_overlay.visible = true
	get_tree().paused = true


func _process(delta: float) -> void:
	_notice_time -= delta
	_notice.visible = _notice_time > 0.0


func _unhandled_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if _overlay != null and key != null and key.pressed and not key.echo and key.physical_keycode == KEY_ESCAPE:
		toggle_help()


func _label(at: Vector2, parent: Node = self) -> Label:
	var label: Label = Label.new()
	label.position = at
	label.add_theme_font_size_override("font_size", 9)
	parent.add_child(label)
	return label
