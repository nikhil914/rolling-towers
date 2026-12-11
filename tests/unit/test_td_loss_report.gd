extends GutTest


func test_empty_report_has_no_cause() -> void:
	var r: TdLossReport = TdLossReport.new()
	assert_eq(r.cause(), TdLossReport.Cause.NONE)
	assert_eq(r.worst_path(), -1)


func test_worst_path_is_the_one_with_most_damage() -> void:
	var r: TdLossReport = TdLossReport.new()
	r.record_leak(0, 2)
	r.record_leak(1, 3)
	r.record_leak(0, 2)
	assert_eq(r.worst_path(), 0)
	assert_eq(r.leak_damage(), 7)
	assert_eq(r.cause(), TdLossReport.Cause.PATH)


func test_ties_pick_the_lower_path() -> void:
	var r: TdLossReport = TdLossReport.new()
	r.record_leak(2, 4)
	r.record_leak(1, 4)
	assert_eq(r.worst_path(), 1)


func test_own_fire_wins_when_strays_do_as_much_damage() -> void:
	var r: TdLossReport = TdLossReport.new()
	r.record_leak(0, 3)
	r.record_stray(3)
	assert_eq(r.cause(), TdLossReport.Cause.OWN_FIRE)
	r.record_leak(0, 1)
	assert_eq(r.cause(), TdLossReport.Cause.PATH)
