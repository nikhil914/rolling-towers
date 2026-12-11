class_name FxLayer
extends Node2D
## One overlay layer that draws a pooled particle system. Reduce motion halves
## particle counts and distances.

var pool: ParticlePool


func _init(gravity: Vector2 = Vector2.ZERO) -> void:
	var feel: FeelConfig = FeelConfig.load_default()
	pool = ParticlePool.new(feel.max_particles, feel.max_particle_life, int(Time.get_ticks_usec()))
	pool.gravity = gravity
	z_index = 50


func burst(at: Vector2, count: int, tint: Color, speed_dp: float = 120.0, size_dp: float = 3.0, seconds: float = 0.6, direction: Vector2 = Vector2.UP, spread: float = PI) -> void:
	var calm: bool = UI.reduce_motion()
	pool.burst(at, maxi(int(count * 0.5), 1) if calm else count, tint, UI.px(UI.motion(speed_dp)), UI.px(size_dp), seconds, direction, spread)


var _had_particles: bool = false


## Steps and redraws only while particles live, plus one frame to clear them.
func _process(delta: float) -> void:
	var live: bool = pool.alive_count() > 0
	if live:
		pool.step(delta / maxf(Engine.time_scale, 0.01))
	if live or _had_particles:
		queue_redraw()
	_had_particles = live


func _draw() -> void:
	for i: int in pool.capacity:
		if pool.is_alive(i):
			var f: float = pool.fade(i)
			draw_circle(pool.pos[i], pool.radius[i] * (0.5 + 0.5 * f), Color(pool.color[i], pool.color[i].a * f))
