class_name GameSettings
extends RefCounted
## Preferências, num arquivo próprio: nunca tocam o save de progresso.

signal changed

var path: String  # vazio: não grava
var effects_volume: float = 0.8
var ambient_volume: float = 0.6
var reduced_darkness: bool = false


func _init(file_path: String = "") -> void:
	path = file_path
	var file: ConfigFile = ConfigFile.new()
	if path == "" or file.load(path) != OK:
		return
	effects_volume = _volume(file.get_value("som", "efeitos", effects_volume), effects_volume)
	ambient_volume = _volume(file.get_value("som", "ambiente", ambient_volume), ambient_volume)
	var reduced: Variant = file.get_value("video", "escuro_reduzido", false)
	reduced_darkness = reduced is bool and reduced


func set_effects_volume(value: float) -> void:
	effects_volume = clampf(value, 0.0, 1.0)
	_store()


func set_ambient_volume(value: float) -> void:
	ambient_volume = clampf(value, 0.0, 1.0)
	_store()


func set_reduced_darkness(value: bool) -> void:
	reduced_darkness = value
	_store()


func _store() -> void:
	changed.emit()
	if path == "":
		return
	var file: ConfigFile = ConfigFile.new()
	file.set_value("som", "efeitos", effects_volume)
	file.set_value("som", "ambiente", ambient_volume)
	file.set_value("video", "escuro_reduzido", reduced_darkness)
	file.save(path)


static func _volume(value: Variant, fallback: float) -> float:
	return clampf(value, 0.0, 1.0) if (value is float or value is int) and is_finite(value) else fallback
