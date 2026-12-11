class_name PieceMotion
extends RefCounted
## Pose of a toy piece over time: idle breathing, lift when held, lean while
## moving, squash on landing, a shake for invalid moves and hops for wins.
## Pure maths with no nodes, so it can be tested headless. Distances are in dp.

var tokens: UiTokens
## Halves distances and drops squash when true.
var reduce: bool = false

var time: float = 0.0
var lift: float = 0.0
var lean: float = 0.0
var squash: float = 0.0
var _squash_vel: float = 0.0
var _held: bool = false
var _bonk_left: float = 0.0
var _hop_left: float = 0.0


func _init(token_set: UiTokens, reduce_motion: bool = false) -> void:
	tokens = token_set
	reduce = reduce_motion


func _scale() -> float:
	return tokens.reduce_motion_factor if reduce else 1.0


func grab() -> void:
	if _held:
		return
	_held = true
	_kick(-tokens.piece_squash * 0.5)


func release() -> void:
	if not _held:
		return
	_held = false
	_kick(tokens.piece_squash)


## Squash-and-pop used when a piece is placed.
func pop() -> void:
	_kick(tokens.piece_squash)


func bonk() -> void:
	_bonk_left = tokens.piece_bonk_seconds


## Queues a number of hops, for example after a win or an upgrade.
func hop(times: int = 1) -> void:
	_hop_left = tokens.piece_hop_seconds * times


func is_held() -> bool:
	return _held


func _kick(amount: float) -> void:
	if reduce:
		return
	_squash_vel += amount * tokens.piece_spring * 0.1


## Advances the pose. speed_dp is the piece's horizontal speed in dp per second.
func step(dt: float, speed_dp: float = 0.0) -> void:
	time += dt
	var lift_target: float = 1.0 if _held else 0.0
	lift = move_toward(lift, lift_target, dt / tokens.motion_fast)
	var lean_target: float = clampf(speed_dp / tokens.piece_lean_speed_dp, -1.0, 1.0) * tokens.piece_lean_max
	lean = lerpf(lean, lean_target, clampf(dt * 12.0, 0.0, 1.0))
	if reduce:
		squash = 0.0
		_squash_vel = 0.0
	else:
		var accel: float = -tokens.piece_spring * squash - tokens.piece_damping * _squash_vel
		_squash_vel += accel * dt
		squash = clampf(squash + _squash_vel * dt, -tokens.piece_squash, tokens.piece_squash)
	_bonk_left = maxf(_bonk_left - dt, 0.0)
	_hop_left = maxf(_hop_left - dt, 0.0)


## Upward offset in dp: lift, hop and breathing.
func rise_dp() -> float:
	var r: float = lift * tokens.piece_lift_dp
	if _hop_left > 0.0:
		var phase: float = fmod(_hop_left, tokens.piece_hop_seconds) / tokens.piece_hop_seconds
		r += sin(phase * PI) * tokens.piece_hop_dp
	return r * _scale()


## Sideways shake in dp while an invalid move is shown.
func shake_dp() -> float:
	if _bonk_left <= 0.0:
		return 0.0
	var fade: float = _bonk_left / tokens.piece_bonk_seconds
	return sin(_bonk_left * tokens.piece_bonk_rate * TAU * 0.5) * tokens.piece_bonk_dp * fade * _scale()


## Scale of the piece: squash and stretch plus gentle idle breathing.
func body_scale() -> Vector2:
	var breathe: float = 0.0 if reduce else sin(time / tokens.piece_breathe_seconds * TAU) * tokens.piece_breathe
	return Vector2(1.0 + squash, 1.0 - squash + breathe)


func rotation() -> float:
	return lean * _scale()


func is_settled() -> bool:
	return absf(squash) < 0.005 and absf(_squash_vel) < 0.05 and _bonk_left == 0.0 and _hop_left == 0.0 and lift == (1.0 if _held else 0.0)
