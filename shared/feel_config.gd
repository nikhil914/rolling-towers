class_name FeelConfig
extends Resource
## Haptic patterns, sound pacing and particle limits.

const DEFAULT_PATH: String = "res://shared/feel.tres"

## Pattern name -> milliseconds alternating on, off, on, ...
@export var haptics: Dictionary = {}
## Vibration strength from 0 to 1 for each pattern; missing means 1.
@export var haptic_strength: Dictionary = {}
## The same sound never starts twice within this many seconds.
@export var sfx_min_interval: float = 0.05
## Random pitch spread for repeated sounds, as a fraction.
@export var sfx_pitch_spread: float = 0.06
@export var music_track: String = "calm"
@export var max_particles: int = 40
@export var max_particle_life: float = 1.2


static func load_default() -> FeelConfig:
	return load(DEFAULT_PATH) as FeelConfig


## Vibration pulses of a pattern as [start_ms, duration_ms] pairs.
func pulses(pattern: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var steps: Array = haptics.get(String(pattern), [])
	var at: int = 0
	for i: int in steps.size():
		var ms: int = int(steps[i])
		if i % 2 == 0:
			out.append(Vector2i(at, ms))
		at += ms
	return out
