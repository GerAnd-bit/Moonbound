class_name AudioManager
extends Node

#=============================================================================
# Audio Architecture
# Centralized audio manager using an Autoload singleton.
# Four audio buses: Master, Music, SFX, Ambience.
#=============================================================================

const SAMPLE_RATE := 44100

const THEME_MOON_MEADOW := "moon_meadow"
const THEME_STARFALL_CAVE := "starfall_cave"
const THEME_WHISPERING_WOODS := "whispering_woods"
const THEME_GUARDIAN_ARENA := "guardian_arena"
const THEME_VICTORY := "victory"
const THEME_MOON_MEADOW_STREAM_PATH := "res://assets/audio/music/Meadow.ogg"
const THEME_WHISPERING_WOODS_STREAM_PATH := "res://assets/audio/music/Whispering_Woods.ogg"
const THEME_STARFALL_CAVE_STREAM_PATH := "res://assets/audio/music/Starfall_Cave.ogg"
const THEME_GUARDIAN_ARENA_STREAM_PATH := "res://assets/audio/music/Guardian_Arena.ogg"

#=============================================================================
# Note frequencies (Hz)
#=============================================================================
const NOTE_C1 := 32.70
const NOTE_CS1 := 34.65
const NOTE_D1 := 36.71
const NOTE_DS1 := 38.89
const NOTE_E1 := 41.20
const NOTE_F1 := 43.65
const NOTE_FS1 := 46.25
const NOTE_G1 := 49.00
const NOTE_GS1 := 51.91
const NOTE_A1 := 55.00
const NOTE_AS1 := 58.27
const NOTE_B1 := 61.74
const NOTE_C2 := 65.41
const NOTE_CS2 := 69.30
const NOTE_D2 := 73.42
const NOTE_DS2 := 77.78
const NOTE_E2 := 82.41
const NOTE_F2 := 87.31
const NOTE_FS2 := 92.50
const NOTE_G2 := 98.00
const NOTE_GS2 := 103.83
const NOTE_A2 := 110.00
const NOTE_AS2 := 116.54
const NOTE_B2 := 123.47
const NOTE_C3 := 130.81
const NOTE_CS3 := 138.59
const NOTE_D3 := 146.83
const NOTE_DS3 := 155.56
const NOTE_E3 := 164.81
const NOTE_F3 := 174.61
const NOTE_FS3 := 185.00
const NOTE_G3 := 196.00
const NOTE_GS3 := 207.65
const NOTE_A3 := 220.00
const NOTE_AS3 := 233.08
const NOTE_B3 := 246.94
const NOTE_C4 := 261.63
const NOTE_CS4 := 277.18
const NOTE_D4 := 293.66
const NOTE_DS4 := 311.13
const NOTE_E4 := 329.63
const NOTE_F4 := 349.23
const NOTE_FS4 := 369.99
const NOTE_G4 := 392.00
const NOTE_GS4 := 415.30
const NOTE_A4 := 440.00
const NOTE_AS4 := 466.16
const NOTE_B4 := 493.88
const NOTE_C5 := 523.25
const NOTE_CS5 := 554.37
const NOTE_D5 := 587.33
const NOTE_DS5 := 622.25
const NOTE_E5 := 659.25
const NOTE_F5 := 692.96
const NOTE_FS5 := 739.99
const NOTE_G5 := 783.99
const NOTE_GS5 := 830.61
const NOTE_A5 := 880.00
const NOTE_AS5 := 932.33
const NOTE_B5 := 987.77
const NOTE_C6 := 1046.50

#=============================================================================
# State variables
#=============================================================================
var music_volume: float = 0.7
var sfx_volume: float = 0.8
var ambience_volume: float = 0.4
var master_volume: float = 1.0

var music_player: AudioStreamPlayer
var music_generator: AudioStreamGenerator
var music_playback: AudioStreamGeneratorPlayback
var sfx_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer

var current_theme: String = ""
var next_theme: String = ""
var fade_timer: float = 0.0
var fade_duration: float = 1.5
var fade_active: bool = false
var fade_start_volume: float = 0.0
var fade_target_volume: float = 0.0

var sample_offset: float = 0.0
var prev_sample_offset: float = 0.0
var active_notes: Array = []
var _current_theme_data: Dictionary = {}
var _music_playing: bool = false
var music_stream: AudioStream = null
var whispering_woods_stream: AudioStream = null
var starfall_cave_stream: AudioStream = null
var guardian_arena_stream: AudioStream = null

# Victory fanfare playback state. The fanfare is generated procedurally and
# played through sfx_player, which lives on this autoload and therefore
# persists across scene transitions so the fanfare is not cut off.
var fanfare_playing := false
var fanfare_frames_remaining := 0

#=============================================================================
# Music Theme Data
# Event: [start_beat, duration_beats, pitch_hz, velocity, voice]
# Voice: 0=melody, 1=harmony, 2=bass, 3=arpeggio
#=============================================================================
var theme_moon_meadow := {
	"tempo": 1.167,
	"events": [
		[0.0, 4.0, NOTE_C4, 0.25, 1],
		[0.0, 4.0, NOTE_E4, 0.25, 1],
		[0.0, 4.0, NOTE_G4, 0.25, 1],
		[4.0, 4.0, NOTE_F4, 0.25, 1],
		[4.0, 4.0, NOTE_A4, 0.25, 1],
		[4.0, 4.0, NOTE_C5, 0.25, 1],
		[8.0, 4.0, NOTE_A3, 0.30, 1],
		[8.0, 4.0, NOTE_C4, 0.30, 1],
		[8.0, 4.0, NOTE_E4, 0.30, 1],
		[12.0, 4.0, NOTE_G3, 0.30, 1],
		[12.0, 4.0, NOTE_B3, 0.30, 1],
		[12.0, 4.0, NOTE_D4, 0.30, 1],
		[0.0, 2.0, NOTE_E4, 0.40, 0],
		[2.0, 2.0, NOTE_G4, 0.40, 0],
		[4.0, 2.0, NOTE_A4, 0.40, 0],
		[6.0, 2.0, NOTE_G4, 0.40, 0],
		[8.0, 2.0, NOTE_C5, 0.40, 0],
		[10.0, 2.0, NOTE_B4, 0.40, 0],
		[12.0, 2.0, NOTE_A4, 0.40, 0],
		[14.0, 2.0, NOTE_G4, 0.40, 0],
		[0.0, 4.0, NOTE_C3, 0.35, 2],
		[4.0, 4.0, NOTE_F3, 0.35, 2],
		[8.0, 4.0, NOTE_A2, 0.35, 2],
		[12.0, 4.0, NOTE_G3, 0.35, 2],
	],
	"length_beats": 16.0,
}

var theme_starfall_cave := {
	"tempo": 1.0,
	"events": [
		[0.0, 4.0, NOTE_A3, 0.20, 1],
		[0.0, 4.0, NOTE_C4, 0.20, 1],
		[0.0, 4.0, NOTE_E4, 0.20, 1],
		[4.0, 4.0, NOTE_F3, 0.20, 1],
		[4.0, 4.0, NOTE_A3, 0.20, 1],
		[4.0, 4.0, NOTE_C4, 0.20, 1],
		[8.0, 4.0, NOTE_C3, 0.20, 1],
		[8.0, 4.0, NOTE_E3, 0.20, 1],
		[8.0, 4.0, NOTE_G3, 0.20, 1],
		[12.0, 4.0, NOTE_G2, 0.20, 1],
		[12.0, 4.0, NOTE_B2, 0.20, 1],
		[12.0, 4.0, NOTE_D3, 0.20, 1],
		[0.0, 2.0, NOTE_E4, 0.30, 0],
		[4.0, 2.0, NOTE_C4, 0.30, 0],
		[8.0, 2.0, NOTE_G3, 0.30, 0],
		[12.0, 2.0, NOTE_E3, 0.30, 0],
		[0.0, 4.0, NOTE_A2, 0.30, 2],
		[4.0, 4.0, NOTE_F2, 0.30, 2],
		[8.0, 4.0, NOTE_C2, 0.30, 2],
		[12.0, 4.0, NOTE_G2, 0.30, 2],
	],
	"length_beats": 16.0,
}

var theme_whispering_woods := {
	"tempo": 1.5,
	"events": [
		[0.0, 4.0, NOTE_G3, 0.20, 1],
		[0.0, 4.0, NOTE_B3, 0.20, 1],
		[0.0, 4.0, NOTE_D4, 0.20, 1],
		[4.0, 4.0, NOTE_C3, 0.20, 1],
		[4.0, 4.0, NOTE_E3, 0.20, 1],
		[4.0, 4.0, NOTE_G3, 0.20, 1],
		[8.0, 4.0, NOTE_E3, 0.20, 1],
		[8.0, 4.0, NOTE_G3, 0.20, 1],
		[8.0, 4.0, NOTE_B3, 0.20, 1],
		[12.0, 4.0, NOTE_D3, 0.20, 1],
		[12.0, 4.0, NOTE_FS3, 0.20, 1],
		[12.0, 4.0, NOTE_A3, 0.20, 1],
		[0.0, 1.0, NOTE_G4, 0.35, 0],
		[1.0, 1.0, NOTE_A4, 0.35, 0],
		[2.0, 1.0, NOTE_B4, 0.35, 0],
		[3.0, 1.0, NOTE_C5, 0.35, 0],
		[4.0, 1.0, NOTE_B4, 0.35, 0],
		[5.0, 1.0, NOTE_A4, 0.35, 0],
		[6.0, 1.0, NOTE_G4, 0.35, 0],
		[7.0, 1.0, NOTE_FS4, 0.35, 0],
		[8.0, 1.0, NOTE_E4, 0.35, 0],
		[9.0, 1.0, NOTE_FS4, 0.35, 0],
		[10.0, 1.0, NOTE_G4, 0.35, 0],
		[11.0, 1.0, NOTE_A4, 0.35, 0],
		[12.0, 1.0, NOTE_D5, 0.35, 0],
		[13.0, 1.0, NOTE_C5, 0.35, 0],
		[14.0, 1.0, NOTE_B4, 0.35, 0],
		[15.0, 1.0, NOTE_A4, 0.35, 0],
		[0.0, 4.0, NOTE_G2, 0.30, 2],
		[4.0, 4.0, NOTE_C2, 0.30, 2],
		[8.0, 4.0, NOTE_E2, 0.30, 2],
		[12.0, 4.0, NOTE_D2, 0.30, 2],
	],
	"length_beats": 16.0,
}

var theme_guardian_arena := {
	"tempo": 2.0,
	"events": [
		[0.0, 2.0, NOTE_D3, 0.30, 1],
		[0.0, 2.0, NOTE_F3, 0.30, 1],
		[0.0, 2.0, NOTE_A3, 0.30, 1],
		[2.0, 2.0, NOTE_AS3, 0.30, 1],
		[2.0, 2.0, NOTE_D4, 0.30, 1],
		[2.0, 2.0, NOTE_F4, 0.30, 1],
		[4.0, 2.0, NOTE_C3, 0.30, 1],
		[4.0, 2.0, NOTE_E3, 0.30, 1],
		[4.0, 2.0, NOTE_G3, 0.30, 1],
		[6.0, 2.0, NOTE_A2, 0.30, 1],
		[6.0, 2.0, NOTE_CS3, 0.30, 1],
		[6.0, 2.0, NOTE_E3, 0.30, 1],
		[0.0, 0.5, NOTE_D4, 0.45, 0],
		[0.5, 0.5, NOTE_F4, 0.45, 0],
		[1.0, 0.5, NOTE_A4, 0.45, 0],
		[1.5, 0.5, NOTE_D5, 0.45, 0],
		[2.0, 0.5, NOTE_C5, 0.45, 0],
		[2.5, 0.5, NOTE_AS4, 0.45, 0],
		[3.0, 0.5, NOTE_A4, 0.45, 0],
		[3.5, 0.5, NOTE_F4, 0.45, 0],
		[4.0, 0.5, NOTE_D4, 0.45, 0],
		[4.5, 0.5, NOTE_F4, 0.45, 0],
		[5.0, 0.5, NOTE_G4, 0.45, 0],
		[5.5, 0.5, NOTE_B4, 0.45, 0],
		[6.0, 0.5, NOTE_C5, 0.45, 0],
		[6.5, 0.5, NOTE_D5, 0.45, 0],
		[7.0, 0.5, NOTE_C5, 0.45, 0],
		[7.5, 0.5, NOTE_AS4, 0.45, 0],
		[0.0, 0.5, NOTE_D2, 0.40, 2],
		[0.5, 0.5, NOTE_D2, 0.40, 2],
		[1.0, 0.5, NOTE_D2, 0.40, 2],
		[1.5, 0.5, NOTE_D2, 0.40, 2],
		[2.0, 0.5, NOTE_AS2, 0.40, 2],
		[2.5, 0.5, NOTE_AS2, 0.40, 2],
		[3.0, 0.5, NOTE_AS2, 0.40, 2],
		[3.5, 0.5, NOTE_AS2, 0.40, 2],
		[4.0, 0.5, NOTE_C2, 0.40, 2],
		[4.5, 0.5, NOTE_C2, 0.40, 2],
		[5.0, 0.5, NOTE_C2, 0.40, 2],
		[5.5, 0.5, NOTE_C2, 0.40, 2],
		[6.0, 0.5, NOTE_A1, 0.40, 2],
		[6.5, 0.5, NOTE_A1, 0.40, 2],
		[7.0, 0.5, NOTE_A1, 0.40, 2],
		[7.5, 0.5, NOTE_A1, 0.40, 2],
	],
	"length_beats": 8.0,
}

var theme_victory := {
	"tempo": 1.667,
	"events": [
		[0.0, 2.0, NOTE_C3, 0.30, 1],
		[0.0, 2.0, NOTE_E3, 0.30, 1],
		[0.0, 2.0, NOTE_G3, 0.30, 1],
		[2.0, 2.0, NOTE_F2, 0.30, 1],
		[2.0, 2.0, NOTE_A2, 0.30, 1],
		[2.0, 2.0, NOTE_C3, 0.30, 1],
		[4.0, 2.0, NOTE_G2, 0.30, 1],
		[4.0, 2.0, NOTE_B2, 0.30, 1],
		[4.0, 2.0, NOTE_D3, 0.30, 1],
		[6.0, 2.0, NOTE_C3, 0.30, 1],
		[6.0, 2.0, NOTE_E3, 0.30, 1],
		[6.0, 2.0, NOTE_G3, 0.30, 1],
		[0.0, 0.5, NOTE_C4, 0.50, 0],
		[0.5, 0.5, NOTE_E4, 0.50, 0],
		[1.0, 0.5, NOTE_G4, 0.50, 0],
		[1.5, 0.5, NOTE_C5, 0.50, 0],
		[2.0, 0.5, NOTE_G4, 0.50, 0],
		[2.5, 0.5, NOTE_E4, 0.50, 0],
		[3.0, 0.5, NOTE_C4, 0.50, 0],
		[3.5, 0.5, NOTE_G4, 0.50, 0],
		[4.0, 0.5, NOTE_A4, 0.50, 0],
		[4.5, 0.5, NOTE_C5, 0.50, 0],
		[5.0, 0.5, NOTE_E5, 0.50, 0],
		[5.5, 0.5, NOTE_G5, 0.50, 0],
		[6.0, 1.0, NOTE_C5, 0.60, 0],
		[7.0, 1.0, NOTE_E5, 0.60, 0],
		[8.0, 2.0, NOTE_C6, 0.70, 0],
		[0.0, 2.0, NOTE_C2, 0.35, 2],
		[2.0, 2.0, NOTE_F1, 0.35, 2],
		[4.0, 2.0, NOTE_G1, 0.35, 2],
		[6.0, 2.0, NOTE_C2, 0.35, 2],
	],
	"length_beats": 10.0,
}

#=============================================================================
# Initialization
#=============================================================================
func _enter_tree() -> void:
	_setup_audio_buses()
	_create_audio_players()
	music_player.play()
	play_music(THEME_MOON_MEADOW)

func _create_audio_players() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)

	music_generator = AudioStreamGenerator.new()
	music_generator.mix_rate = SAMPLE_RATE
	music_player.stream = music_generator
	music_player.play()
	music_playback = music_player.get_stream_playback() as AudioStreamGeneratorPlayback

	music_stream = load(THEME_MOON_MEADOW_STREAM_PATH)
	if music_stream == null:
		print("[AudioManager] Failed to load music stream: %s" % [THEME_MOON_MEADOW_STREAM_PATH])

	whispering_woods_stream = load(THEME_WHISPERING_WOODS_STREAM_PATH)
	if whispering_woods_stream == null:
		print("[AudioManager] Failed to load music stream: %s" % [THEME_WHISPERING_WOODS_STREAM_PATH])

	starfall_cave_stream = load(THEME_STARFALL_CAVE_STREAM_PATH)
	if starfall_cave_stream == null:
		print("[AudioManager] Failed to load music stream: %s" % [THEME_STARFALL_CAVE_STREAM_PATH])

	guardian_arena_stream = load(THEME_GUARDIAN_ARENA_STREAM_PATH)
	if guardian_arena_stream == null:
		print("[AudioManager] Failed to load music stream: %s" % [THEME_GUARDIAN_ARENA_STREAM_PATH])

	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "SFX"
	add_child(sfx_player)

	ambience_player = AudioStreamPlayer.new()
	ambience_player.bus = "Ambience"
	add_child(ambience_player)

	music_player.volume_db = linear_to_db(music_volume)
	sfx_player.volume_db = linear_to_db(sfx_volume)
	ambience_player.volume_db = linear_to_db(ambience_volume)

func _setup_audio_buses() -> void:
	var buses := ["Master", "Music", "SFX", "Ambience"]
	for bus_name in buses:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, bus_name)

	# Route all non-master buses to Master output so audio is audible
	var master_bus := "Master"
	for bus_name in buses:
		if bus_name != master_bus:
			var idx := AudioServer.get_bus_index(bus_name)
			if idx >= 0:
				AudioServer.set_bus_send(idx, master_bus)

#=============================================================================
# Volume Control (linear 0.0-1.0)
#=============================================================================
func set_master_volume(volume: float) -> void:
	master_volume = clamp(volume, 0.0, 1.0)

func set_music_volume(volume: float) -> void:
	music_volume = clamp(volume, 0.0, 1.0)
	music_player.volume_db = linear_to_db(music_volume)

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)
	sfx_player.volume_db = linear_to_db(sfx_volume)

func set_ambience_volume(volume: float) -> void:
	ambience_volume = clamp(volume, 0.0, 1.0)
	ambience_player.volume_db = linear_to_db(ambience_volume)

func linear_to_db(linear: float) -> float:
	if linear <= 0.0:
		return -80.0
	return 20.0 * log(linear) / log(10.0)

#=============================================================================
# Music Playback
#=============================================================================
func play_music(theme: String) -> void:
	if current_theme == theme:
		if not fade_active:
			return
		return

	next_theme = theme
	fade_duration = 1.5

	if current_theme == "":
		current_theme = theme
		_start_music_theme(theme)
		music_volume = 0.7
		music_player.volume_db = linear_to_db(music_volume)
		music_player.play()
		fade_active = false
		return
	else:
		fade_start_volume = music_volume
		fade_target_volume = 0.0

	fade_timer = 0.0
	fade_active = true

func stop_music() -> void:
	current_theme = ""
	fade_active = false


func play_victory_fanfare(freqs: PackedFloat32Array, durs: PackedFloat32Array) -> float:
	# Stop the arena music so it does not overlap or restart during victory.
	music_player.stop()
	_music_playing = false
	_current_theme_data = {}

	# Generate the full fanfare buffer up front and play it through sfx_player.
	# sfx_player belongs to this autoload, so playback survives scene changes.
	var total_duration := 0.0
	for d in durs:
		total_duration += d
	var total_frames := int(total_duration * SAMPLE_RATE)
	if total_frames <= 0 or freqs.size() == 0:
		fanfare_playing = false
		fanfare_frames_remaining = 0
		return 0.0

	var buffer := PackedVector2Array()
	buffer.resize(total_frames)
	var note_idx := 0
	var sample_in_note := 0
	var samples_in_note := int(durs[0] * SAMPLE_RATE)
	for i in range(total_frames):
		if note_idx >= freqs.size():
			break
		var freq := freqs[note_idx]
		var t := sample_in_note / SAMPLE_RATE
		var env: float = clamp(min(1.0, t * 3.0) * max(0.0, 1.0 - t * 1.5), 0.0, 1.0)
		var value := 0.0
		if sin(2.0 * PI * freq * t) > 0:
			value += 0.4
		else:
			value -= 0.4
		if sin(4.0 * PI * freq * t) > 0:
			value += 0.1
		else:
			value -= 0.1
		value = clamp(value * env, -1.0, 1.0)
		buffer[i] = Vector2(value, value)
		sample_in_note += 1
		if sample_in_note >= samples_in_note:
			sample_in_note = 0
			note_idx += 1
			if note_idx < freqs.size():
				samples_in_note = int(durs[note_idx] * SAMPLE_RATE)

	var gen = AudioStreamGenerator.new()
	gen.mix_rate = SAMPLE_RATE
	sfx_player.stream = gen
	sfx_player.play()
	var playback = sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback:
		playback.push_buffer(buffer)

	fanfare_playing = true
	fanfare_frames_remaining = total_frames
	return total_duration

func _update_music(delta: float) -> void:
	if fade_active:
		fade_timer += delta
		var t := fade_timer / fade_duration
		if t >= 1.0:
			music_volume = fade_target_volume
			music_player.volume_db = linear_to_db(music_volume)
			if fade_target_volume > 0.0:
				fade_active = false
			else:
				fade_active = false
				current_theme = next_theme
				_start_music_theme(next_theme)
				music_volume = 0.0
				music_player.volume_db = linear_to_db(music_volume)
				fade_start_volume = 0.0
				fade_target_volume = 0.7
				fade_timer = 0.0
				fade_active = true
			return

		var vol: float = lerp(fade_start_volume, fade_target_volume, t)
		music_volume = vol
		music_player.volume_db = linear_to_db(music_volume)

	if current_theme in [THEME_MOON_MEADOW, THEME_WHISPERING_WOODS, THEME_STARFALL_CAVE, THEME_GUARDIAN_ARENA]:
		return

	if not music_playback:
		return

	_generate_music_buffer(delta)

func _start_music_theme(theme: String) -> void:
	current_theme = theme
	sample_offset = 0.0
	prev_sample_offset = -1.0
	active_notes.clear()

	var theme_data := _get_theme_data(theme)
	if theme_data == null:
		return

	_current_theme_data = theme_data
	_music_playing = true

	if theme == THEME_WHISPERING_WOODS:
		if whispering_woods_stream != null:
			whispering_woods_stream.loop = true
			music_player.stream = whispering_woods_stream
			music_player.play()
		return

	if theme == THEME_STARFALL_CAVE:
		if starfall_cave_stream != null:
			starfall_cave_stream.loop = true
			music_player.stream = starfall_cave_stream
			music_player.play()
		return

	if theme == THEME_GUARDIAN_ARENA:
		if guardian_arena_stream != null:
			guardian_arena_stream.loop = true
			music_player.stream = guardian_arena_stream
			music_player.play()
		return

	if theme == THEME_MOON_MEADOW:
		if music_stream != null:
			music_stream.loop = true
			music_player.stream = music_stream
			music_player.play()
		return

	music_player.stream = music_generator
	music_player.play()
	music_playback = music_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _get_theme_data(theme: String) -> Dictionary:
	match theme:
		THEME_MOON_MEADOW: return theme_moon_meadow
		THEME_STARFALL_CAVE: return theme_starfall_cave
		THEME_WHISPERING_WOODS: return theme_whispering_woods
		THEME_GUARDIAN_ARENA: return theme_guardian_arena
		THEME_VICTORY: return theme_victory
		_: return {}

func _generate_music_buffer(delta: float) -> void:
	if not music_playback or not _music_playing:
		return

	var theme_data := _current_theme_data
	if theme_data.size() == 0:
		return

	var tempo: float = theme_data["tempo"]
	var events: Array = theme_data["events"]
	var length_beats: float = theme_data["length_beats"]
	var beat_duration: float = 1.0 / tempo

	var frames_to_generate: int = int(SAMPLE_RATE * delta)
	if frames_to_generate < 441:
		frames_to_generate = 441

	var start_sample_offset := sample_offset
	var prev_beat: float = (float(prev_sample_offset) / SAMPLE_RATE) * tempo
	var current_beat: float = (float(start_sample_offset + frames_to_generate) / SAMPLE_RATE) * tempo

	for event in events:
		var start_beat: float = event[0]
		var duration: float = event[1]
		var pitch: float = event[2]
		var velocity: float = event[3]
		var voice: int = event[4]

		if start_beat <= current_beat and start_beat > prev_beat:
			_start_note(pitch, duration, velocity, voice)

	var idx: int = 0
	while idx < active_notes.size():
		var note: Dictionary = active_notes[idx]
		var note_age: float = (float(sample_offset) / SAMPLE_RATE) - note["start_time"]
		if note_age >= note["duration"] + note["env_release"]:
			active_notes.remove_at(idx)
		else:
			idx += 1

	var buffer := PackedVector2Array()
	buffer.resize(frames_to_generate)

	for i in range(frames_to_generate):
		var sample: float = 0.0

		for note in active_notes:
			var note_age: float = (float(sample_offset) / SAMPLE_RATE) - note["start_time"]
			var env: float = _envelope(note_age, note)
			if env <= 0.0:
				continue

			var phase: float = note["phase"]
			sample += _oscillator(phase, note["voice"]) * note["velocity"] * env

			note["phase"] += note["pitch"] * 2.0 * PI / SAMPLE_RATE
			if note["phase"] > 2.0 * PI:
				note["phase"] -= 2.0 * PI

		sample *= music_volume
		sample = clamp(sample, -1.0, 1.0)
		buffer[i] = Vector2(sample, sample)

		sample_offset += 1.0

	prev_sample_offset = start_sample_offset

	var theme_duration_sec: float = length_beats * beat_duration
	if float(sample_offset) / SAMPLE_RATE >= theme_duration_sec:
		sample_offset = 0.0
		prev_sample_offset = -1.0
		active_notes.clear()

	music_playback.push_buffer(buffer)

func _start_note(pitch: float, duration: float, velocity: float, voice: int) -> void:
	var note: Dictionary = {
		"pitch": pitch,
		"phase": 0.0,
		"velocity": velocity,
		"start_time": sample_offset / SAMPLE_RATE,
		"duration": duration,
		"env_attack": 0.05,
		"env_decay": 0.1,
		"env_sustain": 0.6,
		"env_release": 0.2,
		"voice": voice,
	}
	active_notes.append(note)

func _envelope(t: float, note: Dictionary) -> float:
	var attack: float = note["env_attack"]
	var decay: float = note["env_decay"]
	var sustain: float = note["env_sustain"]
	var release: float = note["env_release"]
	var total: float = note["duration"]

	if t < attack:
		return t / attack
	elif t < attack + decay:
		return 1.0 - (1.0 - sustain) * (t - attack) / decay
	elif t < total:
		return sustain
	elif t < total + release:
		return sustain * (1.0 - (t - total) / release)
	else:
		return 0.0

func _oscillator(phase: float, voice: int) -> float:
	var s: float = sin(phase)
	var s2: float = sin(2.0 * phase) * 0.3
	var s3: float = sin(3.0 * phase) * 0.15

	match voice:
		0:
			return (s + s2 + s3) / 1.45
		1:
			return (s + s2 * 0.5) / 1.25
		2:
			return s * 0.8 + s2 * 0.2
		3:
			return (s + s2 * 0.7 + s3 * 0.3) / 1.5
		_:
			return s

#=============================================================================
# SFX Playback
#=============================================================================
func play_sfx(type: String) -> void:
	if not sfx_player:
		print("[AudioManager] play_sfx(%s): sfx_player is null!" % [type])
		return

	var gen: AudioStreamGenerator = AudioStreamGenerator.new()
	gen.mix_rate = SAMPLE_RATE
	sfx_player.stream = gen
	sfx_player.play()
	var playback: AudioStreamGeneratorPlayback = sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if not playback:
		print("[AudioManager] play_sfx(%s): playback is null!" % [type])
		return

	var buffer := PackedVector2Array()
	buffer = _fill_sfx_buffer(type)
	if buffer.size() == 0:
		print("[AudioManager] play_sfx(%s): empty buffer!" % [type])
		return

	var peak: float = 0.0
	for i in range(buffer.size()):
		var s: float = buffer[i].x
		if s > peak:
			peak = s
		if -s > peak:
			peak = -s

	playback.push_buffer(buffer)
	print("[AudioManager] SFX %s: pushed %d frames, peak=%.4f" % [type, buffer.size(), peak])

func _fill_sfx_buffer(type: String) -> PackedVector2Array:
	var duration: float = 0.3
	var total_frames: int = int(duration * SAMPLE_RATE)
	var buffer := PackedVector2Array()
	buffer.resize(total_frames)

	match type:
		"jump":
			_buffer_jump(buffer)
		"land":
			_buffer_land(buffer)
		"shoot":
			_buffer_shoot(buffer)
		"collect":
			_buffer_collect(buffer)
		"damage":
			_buffer_damage(buffer)
		"defeat":
			_buffer_defeat(buffer)
		"impact":
			_buffer_impact(buffer)
		"windup":
			_buffer_windup(buffer)
		"lantern_impact":
			_buffer_lantern_impact(buffer)
		"guardian_stone":
			_buffer_guardian_stone(buffer)
		_:
			return PackedVector2Array()

	return buffer

func _buffer_jump(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 220.0 + t * 800.0
		var env: float = clamp(1.0 - t / 0.3, 0.0, 1.0)
		var sample: float = sin(2.0 * PI * freq * t) * env * 0.3
		buffer[i] = Vector2(sample, sample)

func _buffer_land(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 150.0
		var env: float = clamp(1.0 - t / 0.2, 0.0, 1.0)
		var sample: float = sin(2.0 * PI * freq * t) * env * 0.2
		buffer[i] = Vector2(sample, sample)

func _buffer_shoot(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 900.0 - t * 1200.0
		var noise: float = randf_range(-1.0, 1.0)
		var env: float = clamp(t / 0.05, 0.0, 1.0) * clamp(1.0 - t / 0.12, 0.0, 1.0)
		var sample: float = (sin(2.0 * PI * freq * t) * 0.4 + noise * 0.6) * env * 0.25
		buffer[i] = Vector2(sample, sample)

func _buffer_collect(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 1000.0 + sin(2.0 * PI * t * 5.0) * 200.0
		var env: float = clamp(1.0 - t / 0.2, 0.0, 1.0)
		var sample: float = sin(2.0 * PI * freq * t) * env * 0.25
		buffer[i] = Vector2(sample, sample)

func _buffer_damage(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 100.0 + t * 200.0
		var env: float = clamp(1.0 - t / 0.4, 0.0, 1.0)
		var sample: float = sin(2.0 * PI * freq * t) * env * 0.3
		buffer[i] = Vector2(sample, sample)

func _buffer_defeat(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 300.0 - t * 400.0
		var env: float = clamp(1.0 - t / 0.8, 0.0, 1.0)
		var sample: float = sin(2.0 * PI * freq * t) * env * 0.3
		buffer[i] = Vector2(sample, sample)

func _buffer_impact(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 200.0
		var noise: float = randf_range(-1.0, 1.0)
		var env: float = clamp(1.0 - t / 0.1, 0.0, 1.0)
		var sample: float = noise * env * 0.2
		buffer[i] = Vector2(sample, sample)

func _buffer_windup(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 100.0 + t * 300.0
		var env: float = clamp(t / 0.5, 0.0, 1.0) * clamp(1.0 - t / 1.0, 0.0, 1.0)
		var sample: float = sin(2.0 * PI * freq * t) * env * 0.2
		buffer[i] = Vector2(sample, sample)

func _buffer_lantern_impact(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 2000.0 - t * 5000.0
		var noise: float = randf_range(-1.0, 1.0)
		var env: float = pow(clamp(1.0 - t / 0.08, 0.0, 1.0), 3.0)
		var sample: float = (sin(2.0 * PI * freq * t) * 0.7 + noise * 0.3) * env * 0.35
		buffer[i] = Vector2(sample, sample)

func _buffer_guardian_stone(buffer: PackedVector2Array) -> void:
	for i in range(buffer.size()):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = 150.0 + t * 200.0
		var noise: float = randf_range(-1.0, 1.0)
		var env: float = clamp(1.0 - t / 0.4, 0.0, 1.0)
		var sample: float = (sin(2.0 * PI * freq * t) * 0.5 + noise * 0.5) * env * 0.3
		buffer[i] = Vector2(sample, sample)

#=============================================================================
# Process
#=============================================================================
func _process(delta: float) -> void:
	_update_music(delta)
	if fanfare_playing:
		fanfare_frames_remaining -= int(SAMPLE_RATE * delta)
		if fanfare_frames_remaining <= 0:
			fanfare_playing = false
			fanfare_frames_remaining = 0
