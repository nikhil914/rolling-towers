extends GutTest

const STEP: float = 1.0 / 60.0

var tokens: UiTokens = UiTokens.load_default()


func _run(m: PieceMotion, seconds: float, speed: float = 0.0) -> void:
	for i: int in int(seconds / STEP):
		m.step(STEP, speed)


func test_idle_piece_stays_on_the_ground() -> void:
	var m: PieceMotion = PieceMotion.new(tokens)
	_run(m, 1.0)
	assert_eq(m.rise_dp(), 0.0)
	assert_eq(m.shake_dp(), 0.0)


func test_grab_lifts_and_release_lands_with_a_squash_that_settles() -> void:
	var m: PieceMotion = PieceMotion.new(tokens)
	m.grab()
	_run(m, 0.5)
	assert_almost_eq(m.rise_dp(), tokens.piece_lift_dp, 0.01)
	m.release()
	m.step(STEP)
	m.step(STEP)
	assert_gt(m.squash, 0.0, "landing widens the piece")
	_run(m, 1.5)
	assert_eq(m.rise_dp(), 0.0)
	assert_true(m.is_settled())


func test_lean_follows_speed_and_is_capped() -> void:
	var m: PieceMotion = PieceMotion.new(tokens)
	_run(m, 0.5, tokens.piece_lean_speed_dp * 10.0)
	assert_almost_eq(m.rotation(), tokens.piece_lean_max, 0.01)
	_run(m, 0.5, -tokens.piece_lean_speed_dp * 10.0)
	assert_almost_eq(m.rotation(), -tokens.piece_lean_max, 0.01)


func test_bonk_shakes_then_stops() -> void:
	var m: PieceMotion = PieceMotion.new(tokens)
	m.bonk()
	var moved: bool = false
	for i: int in 10:
		m.step(STEP)
		moved = moved or absf(m.shake_dp()) > 0.1
	assert_true(moved)
	_run(m, tokens.piece_bonk_seconds)
	assert_eq(m.shake_dp(), 0.0)


func test_hops_rise_and_return() -> void:
	var m: PieceMotion = PieceMotion.new(tokens)
	m.hop(2)
	var highest: float = 0.0
	for i: int in int(tokens.piece_hop_seconds * 2.0 / STEP):
		m.step(STEP)
		highest = maxf(highest, m.rise_dp())
	assert_almost_eq(highest, tokens.piece_hop_dp, tokens.piece_hop_dp * 0.1)
	_run(m, 0.1)
	assert_eq(m.rise_dp(), 0.0)


func test_reduce_motion_halves_distances_and_drops_squash() -> void:
	var full: PieceMotion = PieceMotion.new(tokens)
	var calm: PieceMotion = PieceMotion.new(tokens, true)
	for m: PieceMotion in [full, calm]:
		m.grab()
		_run(m, 0.5, tokens.piece_lean_speed_dp * 10.0)
	assert_almost_eq(calm.rise_dp(), full.rise_dp() * tokens.reduce_motion_factor, 0.01)
	assert_almost_eq(calm.rotation(), full.rotation() * tokens.reduce_motion_factor, 0.01)
	calm.release()
	calm.pop()
	_run(calm, 0.1)
	assert_eq(calm.squash, 0.0)
	assert_eq(calm.body_scale(), Vector2.ONE, "no breathing either")
