extends GutTest

var feel: FeelConfig = FeelConfig.load_default()


func test_patterns_cover_every_feedback_moment() -> void:
	for key: String in ["tick", "double", "success", "thud"]:
		assert_false(feel.pulses(StringName(key)).is_empty(), key)


func test_double_tick_is_two_short_pulses() -> void:
	var p: Array[Vector2i] = feel.pulses(&"double")
	assert_eq(p.size(), 2)
	assert_eq(p[0].x, 0)
	assert_gt(p[1].x, p[0].x + p[0].y, "a gap between pulses")


func test_patterns_stay_short() -> void:
	for key: String in feel.haptics:
		var pulses: Array[Vector2i] = feel.pulses(StringName(key))
		var last: Vector2i = pulses[pulses.size() - 1]
		assert_lte(last.x + last.y, 400, key)


func test_unknown_pattern_is_empty() -> void:
	assert_true(feel.pulses(&"nope").is_empty())


func test_pool_never_exceeds_capacity_and_life_cap() -> void:
	var pool: ParticlePool = ParticlePool.new(feel.max_particles, feel.max_particle_life, 3)
	for i: int in 10:
		pool.burst(Vector2.ZERO, 30, Color.WHITE, 100.0, 3.0, 5.0)
	assert_eq(pool.alive_count(), feel.max_particles)
	for i: int in pool.capacity:
		assert_lte(pool.life[i], feel.max_particle_life + 0.0001)
	for i: int in int(feel.max_particle_life * 60.0) + 2:
		pool.step(1.0 / 60.0)
	assert_eq(pool.alive_count(), 0)


func test_pool_limits_match_the_brief() -> void:
	assert_lte(feel.max_particles, 40)
	assert_lte(feel.max_particle_life, 1.2)


func test_pool_is_reproducible_with_a_seed() -> void:
	var a: ParticlePool = ParticlePool.new(8, 1.0, 5)
	var b: ParticlePool = ParticlePool.new(8, 1.0, 5)
	a.burst(Vector2.ONE, 8, Color.RED, 50.0, 2.0, 0.5)
	b.burst(Vector2.ONE, 8, Color.RED, 50.0, 2.0, 0.5)
	a.step(0.1)
	b.step(0.1)
	assert_eq(a.pos, b.pos)


func test_every_sfx_file_exists_and_is_short_and_not_clipping() -> void:
	for key: String in ["tap", "pickup", "place", "land", "upgrade", "sell", "invalid", "leak", "base_hit", "stun", "kill", "unlock", "star", "win", "lose", "build", "flood", "hint"]:
		var path: String = "res://audio/sfx/%s.wav" % key
		assert_true(ResourceLoader.exists(path), path)
		var stream: AudioStreamWAV = load(path) as AudioStreamWAV
		assert_lte(stream.get_length(), 1.0, key)
	var samples: PackedFloat32Array = SfxSynth.render([{"wave": "sine", "from": 440.0, "length": 0.1, "gain": 0.5}])
	assert_lte(SfxSynth.peak(samples), 0.5 + 0.001)
	assert_true(ResourceLoader.exists("res://audio/music/calm.wav"))


func test_synth_is_reproducible() -> void:
	var recipe: Array = [{"wave": "noise", "to": 800.0, "length": 0.05, "gain": 0.4}]
	assert_eq(SfxSynth.render(recipe, 9), SfxSynth.render(recipe, 9))
