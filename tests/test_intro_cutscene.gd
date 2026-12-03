extends GutTest
## Confere a cutscene de abertura: roda, pode ser pulada e abre a cabana.

const CutsceneScene := preload("res://scenes/ui/intro_cutscene.tscn")


func after_each() -> void:
	AudioSettings.reduce_effects = false
	GameState.new_game()


func _open() -> IntroCutscene:
	var cutscene: IntroCutscene = autofree(CutsceneScene.instantiate())
	cutscene.change_scene_on_finish = false
	add_child(cutscene)
	return cutscene


func _action_event(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func test_starts_black_with_nothing_on_screen() -> void:
	var cutscene := _open()
	assert_eq((cutscene.get_node("Fade") as ColorRect).color.a, 1.0)
	assert_false((cutscene.get_node("World/Portal") as Sprite2D).visible)
	assert_false((cutscene.get_node("World/Alert") as Sprite2D).visible)


func test_shows_the_cat_the_portal_and_the_alert_at_the_right_moments() -> void:
	var cutscene := _open()
	cutscene.apply_time(1.0)
	assert_true((cutscene.get_node("World/Cat") as Sprite2D).visible)
	assert_false((cutscene.get_node("World/Portal") as Sprite2D).visible)
	cutscene.apply_time(IntroTimeline.ALERT_START + 0.5)
	assert_true((cutscene.get_node("World/Portal") as Sprite2D).visible)
	assert_true((cutscene.get_node("World/Alert") as Sprite2D).visible)
	cutscene.apply_time(IntroTimeline.jump_end() + 0.1)
	assert_false((cutscene.get_node("World/Cat") as Sprite2D).visible)


func test_flash_is_softer_with_reduced_effects() -> void:
	var cutscene := _open()
	var flash := cutscene.get_node("Flash") as ColorRect
	cutscene.apply_time(IntroTimeline.FLASH_PEAK)
	var normal := flash.color.a
	AudioSettings.reduce_effects = true
	cutscene.apply_time(IntroTimeline.FLASH_PEAK)
	assert_lt(flash.color.a, normal)


func test_skip_events() -> void:
	for action in [&"interact", &"ui_accept", &"ui_cancel", &"pause"]:
		assert_true(IntroCutscene.is_skip_event(_action_event(action)), str(action))
	assert_false(IntroCutscene.is_skip_event(_action_event(&"move_left")))
	var click := InputEventMouseButton.new()
	click.pressed = true
	assert_true(IntroCutscene.is_skip_event(click))
	click.pressed = false
	assert_false(IntroCutscene.is_skip_event(click))


func test_skip_finishes_once() -> void:
	var cutscene := _open()
	watch_signals(cutscene)
	cutscene.elapsed = 1.0
	cutscene._unhandled_input(_action_event(&"interact"))
	cutscene._unhandled_input(_action_event(&"interact"))
	assert_true(cutscene.is_done())
	assert_signal_emit_count(cutscene, "finished", 1)


func test_ignores_a_skip_in_the_first_instants() -> void:
	var cutscene := _open()
	cutscene._unhandled_input(_action_event(&"interact"))
	assert_false(cutscene.is_done())


func test_finishes_by_itself_at_the_end() -> void:
	var cutscene := _open()
	cutscene.elapsed = IntroTimeline.TOTAL
	await wait_process_frames(2)
	assert_true(cutscene.is_done())


func test_opens_the_cabin_when_it_ends() -> void:
	GameState.new_game()
	var cutscene: IntroCutscene = CutsceneScene.instantiate()
	get_tree().root.add_child(cutscene)
	get_tree().current_scene = cutscene
	cutscene.elapsed = 1.0
	cutscene._unhandled_input(_action_event(&"ui_accept"))
	await wait_process_frames(2)
	var cabin := get_tree().current_scene as Cabin
	assert_not_null(cabin)
	if cabin != null:
		assert_true(cabin.is_in_dialogue(), "Novo jogo segue com a conversa introdutória")
		cabin.queue_free()


func test_plays_the_intro_music_on_the_music_bus() -> void:
	var cutscene := _open()
	var music := cutscene.get_node("Music") as AudioStreamPlayer
	assert_eq(music.bus, &"Music")
	assert_not_null(music.stream)
	assert_true(music.playing)
	cutscene.elapsed = 1.0
	cutscene.finish()
	assert_false(music.playing)
