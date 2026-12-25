extends GutTest


func test_third_person_requires_request_alive_and_unscoped_state() -> void:
	assert_true(FirstPersonView.should_use_third_person(true, true, 0.0),
			"requested third person is active while alive and unscoped")
	assert_false(FirstPersonView.should_use_third_person(false, true, 0.0),
			"first-person request keeps the shoulder camera disabled")
	assert_false(FirstPersonView.should_use_third_person(true, false, 0.0),
			"dead players do not keep the third-person shoulder camera active")
	assert_false(FirstPersonView.should_use_third_person(true, true, 0.01),
			"scope blend takes priority once it leaves the hip state")
	assert_false(FirstPersonView.should_use_third_person(true, true, 1.0),
			"fully scoped view is always first person")


func test_touch_view_button_persists_the_selected_mode_visually() -> void:
	var controls := TouchControls.new()
	assert_false(controls._is_pressed({"id": "view"}),
			"view button is not highlighted in first person")
	controls.third_person = true
	assert_true(controls._is_pressed({"id": "view"}),
			"view button remains highlighted after switching to third person")
	controls.third_person = false
	assert_false(controls._is_pressed({"id": "view"}),
			"view button highlight clears when returning to first person")
	controls.free()
