extends GutTest
## Confere o roteiro da cutscene de abertura: ordem dos acontecimentos e fades.


func test_starts_black_and_ends_black() -> void:
	assert_eq(IntroTimeline.fade_alpha(0.0), 1.0)
	assert_eq(IntroTimeline.fade_alpha(IntroTimeline.FADE_IN_SECONDS), 0.0)
	assert_eq(IntroTimeline.fade_alpha(IntroTimeline.TOTAL), 1.0)
	assert_eq(IntroTimeline.fade_alpha(4.0), 0.0)


func test_is_finished_only_at_the_end() -> void:
	assert_false(IntroTimeline.is_finished(IntroTimeline.TOTAL - 0.01))
	assert_true(IntroTimeline.is_finished(IntroTimeline.TOTAL))


func test_cat_walks_right_and_stops_before_the_portal() -> void:
	var start := IntroTimeline.cat_x(IntroTimeline.WALK_START)
	var middle := IntroTimeline.cat_x(1.5)
	var stopped := IntroTimeline.cat_x(IntroTimeline.walk_end() + 1.0)
	assert_lt(start, middle)
	assert_lt(middle, stopped)
	assert_eq(stopped, IntroTimeline.CAT_STOP_X)
	assert_lt(stopped, IntroTimeline.PORTAL_POSITION.x)


func test_cat_poses_in_order() -> void:
	assert_eq(IntroTimeline.cat_pose(1.0), IntroTimeline.CatPose.WALK)
	assert_eq(IntroTimeline.cat_pose(IntroTimeline.walk_end() + 0.5), IntroTimeline.CatPose.IDLE)
	assert_eq(IntroTimeline.cat_pose(IntroTimeline.JUMP_START - 0.05), IntroTimeline.CatPose.CROUCH)
	assert_eq(IntroTimeline.cat_pose(IntroTimeline.JUMP_START + 0.1), IntroTimeline.CatPose.AIR)
	assert_eq(IntroTimeline.cat_pose(IntroTimeline.jump_end()), IntroTimeline.CatPose.GONE)


func test_jump_arcs_and_shrinks_into_the_portal() -> void:
	var midpoint := IntroTimeline.JUMP_START + IntroTimeline.JUMP_SECONDS / 2.0
	assert_almost_eq(IntroTimeline.cat_lift(midpoint), IntroTimeline.JUMP_HEIGHT, 0.01)
	assert_eq(IntroTimeline.cat_lift(IntroTimeline.JUMP_START - 0.1), 0.0)
	assert_eq(IntroTimeline.cat_scale(IntroTimeline.JUMP_START), 1.0)
	assert_almost_eq(IntroTimeline.cat_scale(IntroTimeline.jump_end()), 0.0, 0.001)


func test_portal_opens_before_the_alert_and_closes_after_the_flash() -> void:
	assert_eq(IntroTimeline.portal_scale(IntroTimeline.PORTAL_OPEN_START - 0.1), 0.0)
	assert_eq(IntroTimeline.portal_scale(IntroTimeline.PORTAL_OPEN_END), 1.0)
	assert_eq(IntroTimeline.portal_scale(IntroTimeline.FLASH_PEAK), 1.0)
	assert_eq(IntroTimeline.portal_scale(IntroTimeline.PORTAL_CLOSE_END), 0.0)
	assert_lt(IntroTimeline.PORTAL_OPEN_END, IntroTimeline.ALERT_START + 0.01)


func test_alert_shows_only_while_the_cat_waits() -> void:
	assert_false(IntroTimeline.alert_visible(IntroTimeline.ALERT_START - 0.1))
	assert_true(IntroTimeline.alert_visible(IntroTimeline.ALERT_START + 0.5))
	assert_false(IntroTimeline.alert_visible(IntroTimeline.JUMP_START))


func test_flash_peaks_after_the_cat_is_gone() -> void:
	assert_eq(IntroTimeline.flash_alpha(IntroTimeline.FLASH_START), 0.0)
	assert_almost_eq(
		IntroTimeline.flash_alpha(IntroTimeline.FLASH_PEAK), IntroTimeline.FLASH_MAX_ALPHA, 0.001
	)
	assert_eq(IntroTimeline.flash_alpha(IntroTimeline.FLASH_END), 0.0)
	assert_gt(IntroTimeline.FLASH_START, IntroTimeline.jump_end() - 0.2)


func test_reduced_effects_soften_the_flash() -> void:
	var normal := IntroTimeline.flash_alpha(IntroTimeline.FLASH_PEAK)
	var reduced := IntroTimeline.flash_alpha(IntroTimeline.FLASH_PEAK, true)
	assert_lt(reduced, normal)
	assert_almost_eq(reduced, IntroTimeline.FLASH_REDUCED_ALPHA, 0.001)
