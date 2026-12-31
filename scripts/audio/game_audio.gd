class_name GameAudio
extends Node
## Toca efeitos e ambiente. Só observa o jogo: nenhuma regra depende daqui.

const VARIANTS: Dictionary[StringName, int] = {&"pick": 3, &"step_dirt": 4, &"step_grass": 4, &"step_stone": 4, &"step_ore": 4,
	&"step_coal": 4, &"step_wood": 4, &"step_metal": 4, &"step_crystal": 4}
const AMBIENTS: Array[StringName] = [&"ambient_surface", &"ambient_mine", &"ambient_crystal", &"ambient_complex", &"ambient_golden"]
const VOICES: int = 10
const FADE: float = 1.5  # segundos para trocar de ambiente
const EFFECTS_BUS: StringName = &"Efeitos"
const AMBIENT_BUS: StringName = &"Ambiente"

var _settings: GameSettings
var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0
var _last: Dictionary[StringName, int] = {}  # som -> instante em ms
var _ambients: Dictionary[StringName, AudioStreamPlayer] = {}
var _region: StringName = &""
var _fuse: AudioStreamPlayer


func setup(settings: GameSettings) -> void:
	_settings = settings
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: StringName in [EFFECTS_BUS, AMBIENT_BUS]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i: int in VOICES:
		_voices.append(_player(EFFECTS_BUS))
	_fuse = _looped(&"fuse", EFFECTS_BUS)
	for id: StringName in AMBIENTS:
		_ambients[id] = _looped(id, AMBIENT_BUS)
		_ambients[id].volume_linear = 0.0
	settings.changed.connect(_apply_volume)
	_apply_volume()


## gap: intervalo mínimo, em segundos, entre repetições do mesmo som.
func play(id: StringName, gap: float = 0.0) -> void:
	var now: int = Time.get_ticks_msec()
	if _voices.is_empty() or now - _last.get(id, -100000) < gap * 1000.0:
		return
	_last[id] = now
	var voice: AudioStreamPlayer = _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = _stream("%s_%d" % [id, randi() % VARIANTS[id]] if VARIANTS.has(id) else String(id))
	voice.pitch_scale = randf_range(0.94, 1.06) if VARIANTS.has(id) else 1.0
	voice.play()


## surface: `footstep` do bloco pisado.
func step(surface: StringName) -> void:
	play(StringName("step_" + surface))


func set_ambient(id: StringName) -> void:
	_region = id


func set_fuse(on: bool) -> void:
	if on != _fuse.playing:
		_fuse.playing = on


func _exit_tree() -> void:
	for player: Node in get_children():
		(player as AudioStreamPlayer).stop()


func _process(delta: float) -> void:
	for id: StringName in _ambients:
		var ambient: AudioStreamPlayer = _ambients[id]
		ambient.volume_linear = move_toward(ambient.volume_linear, 1.0 if id == _region else 0.0, delta / FADE)
		if ambient.playing != (ambient.volume_linear > 0.0):
			ambient.playing = not ambient.playing


func _apply_volume() -> void:
	for entry: Array in [[EFFECTS_BUS, _settings.effects_volume], [AMBIENT_BUS, _settings.ambient_volume]]:
		var bus: int = AudioServer.get_bus_index(entry[0])
		AudioServer.set_bus_mute(bus, entry[1] <= 0.0)
		AudioServer.set_bus_volume_linear(bus, entry[1])


func _player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _looped(id: StringName, bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = _player(bus)
	var stream: AudioStreamWAV = _stream(id)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	player.stream = stream
	return player


static func _stream(file_name: String) -> AudioStreamWAV:
	return load("res://assets/audio/%s.wav" % file_name)
