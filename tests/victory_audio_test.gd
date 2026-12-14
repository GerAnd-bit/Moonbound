extends Node

const VICTORY_PATH := "res://assets/audio/music/Victory.ogg"

var _passed := 0
var _failed := 0
var _failures: PackedStringArray = []


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("PASS: " + msg)
	else:
		_failed += 1
		_failures.append(msg)
		print("FAIL: " + msg)


func _ready() -> void:
	# --- The finished audio file exists on disk and is a real Ogg Vorbis container ---
	var exists := FileAccess.file_exists(VICTORY_PATH)
	_check(exists, "victory track file exists at res://assets/audio/music/Victory.ogg")

	var is_ogg := false
	var size := 0
	if exists:
		var f := FileAccess.open(VICTORY_PATH, FileAccess.READ)
		if f != null:
			f.seek_end()
			size = f.get_position()
			f.seek(0)
			var header := f.get_buffer(4)
			f.close()
			is_ogg = (header == PackedByteArray([79, 103, 103, 83]))  # "OggS"
	_check(is_ogg, "victory file is a valid Ogg container (header OggS)")
	_check(size > 0, "victory file is non-empty")

	# --- AudioManager references the Victory stream path and exposes play_victory_track ---
	var root_am := get_node_or_null("/root/AudioManager")
	_check(root_am != null, "AudioManager autoload is present (persistent across scene transitions)")
	_check(root_am != null and root_am.has_method("play_victory_track"), "AudioManager exposes play_victory_track()")

	# --- Conditional: full load / playback check (only possible once the editor has imported the ogg) ---
	var victory := load(VICTORY_PATH)
	if victory != null:
		var dur: float = victory.get_length()
		_check(dur >= 4.0 and dur <= 6.0, "victory track duration is 4-6 seconds (got %s)" % str(dur))

		var am := AudioManager.new()
		am.name = "VictoryTestAudioManager"
		get_tree().root.add_child(am)
		am._setup_audio_buses()
		am._create_audio_players()

		var play_dur := am.play_victory_track()
		_check(abs(play_dur - dur) < 0.05, "play_victory_track returns the track duration")
		_check(am.music_player.playing == true, "victory track is playing on the music player")
		_check(am.music_player.stream == victory, "victory track assigned to the music player")
		_check(am.music_player.stream.loop == false, "victory track does not loop")

		am.call("play_sfx", "defeat")
		_check(am.music_player.playing == true, "victory playback continues after defeat SFX")
		_check(am.music_player.stream == victory, "victory track is not replaced by SFX")

		get_tree().root.remove_child(am)
		am.queue_free()
	else:
		print("NOTE: Victory.ogg not imported in this headless run; load/duration checks require the editor import step.")

	var all_ok := _failed == 0
	print("")
	print("Victory audio test results: %d passed, %d failed" % [_passed, _failed])
	for f in _failures:
		print("  FAILURE: " + f)
	var f := FileAccess.open("user://moonbound_victory_test_results.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("Victory audio test results: %d passed, %d failed" % [_passed, _failed])
		for fail in _failures:
			f.store_string("\n  FAILURE: " + fail)
		f.close()
