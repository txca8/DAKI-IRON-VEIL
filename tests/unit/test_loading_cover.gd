extends GutTest
## A failed preload stays on the existing cover and offers a safe retry.


func test_load_error_is_player_facing_and_retry_runs_once() -> void:
	var cover := LoadingCover.new()
	add_child_autofree(cover)
	var attempts := [0]
	cover.show_load_error(func() -> void: attempts[0] += 1)
	assert_eq(cover._status.text, tr("LOADING_FAILED"))
	assert_true(cover._retry_button.visible)
	cover._retry_button.pressed.emit()
	assert_eq(attempts[0], 1)
	assert_false(cover._retry_button.visible)
	assert_eq(cover._status.text, tr("LOADING_MAP"))


func test_load_error_without_retry_action_does_not_show_retry_button() -> void:
	var cover := LoadingCover.new()
	add_child_autofree(cover)
	cover.show_load_error(Callable())
	assert_eq(cover._status.text, tr("LOADING_FAILED"))
	assert_false(cover._retry_button.visible)
