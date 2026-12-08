extends Node

var _player: AudioStreamPlayer

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "SFXPlayer"
	add_child(_player)

func play_correct() -> void:
	_play_tone(880.0, 0.12)

func play_wrong() -> void:
	_play_tone(220.0, 0.18)

func play_click() -> void:
	_play_tone(660.0, 0.04)

func _play_tone(freq: float, duration: float) -> void:
	if not GameManager.sound_enabled:
		return
	var sample_rate := 22050
	var frames := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / float(sample_rate)
		var env := 1.0
		var fade := int(sample_rate * 0.01)
		if i < fade:
			env = float(i) / float(fade)
		elif i > frames - fade:
			env = float(frames - i) / float(fade)
		var sample := sin(TAU * freq * t) * 0.25 * env
		var v := int(clamp(sample, -1.0, 1.0) * 32767.0)
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	_player.stream = stream
	_player.play()
