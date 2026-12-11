extends SceneTree
## Renders every sound effect and the music loop into res://audio/.
## Run: godot --headless --path . -s res://tools/make_audio.gd

const SFX: Dictionary = {
	"tap": [{"wave": "triangle", "from": 900.0, "to": 700.0, "length": 0.05, "gain": 0.35}],
	"pickup": [{"wave": "sine", "from": 380.0, "to": 620.0, "length": 0.09, "gain": 0.4}],
	"place": [
		{"wave": "sine", "from": 220.0, "to": 150.0, "length": 0.16, "gain": 0.6},
		{"wave": "noise", "to": 2500.0, "length": 0.04, "gain": 0.35},
	],
	"land": [
		{"wave": "sine", "from": 260.0, "to": 180.0, "length": 0.1, "gain": 0.45},
		{"wave": "noise", "to": 1800.0, "length": 0.03, "gain": 0.25},
	],
	"upgrade": [
		{"wave": "triangle", "from": 523.0, "length": 0.1, "gain": 0.4},
		{"wave": "triangle", "from": 784.0, "start": 0.08, "length": 0.16, "gain": 0.4},
	],
	"sell": [
		{"wave": "sine", "from": 1318.0, "length": 0.08, "gain": 0.3},
		{"wave": "sine", "from": 1760.0, "start": 0.06, "length": 0.14, "gain": 0.3},
	],
	"invalid": [
		{"wave": "square", "from": 196.0, "length": 0.07, "gain": 0.25},
		{"wave": "square", "from": 165.0, "start": 0.1, "length": 0.09, "gain": 0.25},
	],
	"leak": [
		{"wave": "sine", "from": 160.0, "to": 70.0, "length": 0.25, "gain": 0.6},
		{"wave": "noise", "to": 600.0, "length": 0.12, "gain": 0.3},
	],
	"base_hit": [
		{"wave": "sine", "from": 120.0, "to": 60.0, "length": 0.3, "gain": 0.65},
		{"wave": "noise", "to": 900.0, "length": 0.15, "gain": 0.35},
	],
	"stun": [{"wave": "square", "from": 330.0, "to": 260.0, "length": 0.18, "gain": 0.2}],
	"kill": [
		{"wave": "triangle", "from": 700.0, "to": 1100.0, "length": 0.06, "gain": 0.25},
		{"wave": "noise", "to": 4000.0, "length": 0.03, "gain": 0.12},
	],
	"unlock": [
		{"wave": "triangle", "from": 523.0, "length": 0.1, "gain": 0.35},
		{"wave": "triangle", "from": 659.0, "start": 0.08, "length": 0.1, "gain": 0.35},
		{"wave": "triangle", "from": 784.0, "start": 0.16, "length": 0.1, "gain": 0.35},
		{"wave": "triangle", "from": 1046.0, "start": 0.24, "length": 0.25, "gain": 0.35},
	],
	"star": [
		{"wave": "sine", "from": 1046.0, "length": 0.18, "gain": 0.35},
		{"wave": "sine", "from": 1568.0, "length": 0.12, "gain": 0.15},
	],
	"win": [
		{"wave": "triangle", "from": 392.0, "length": 0.14, "gain": 0.35},
		{"wave": "triangle", "from": 523.0, "start": 0.12, "length": 0.14, "gain": 0.35},
		{"wave": "triangle", "from": 659.0, "start": 0.24, "length": 0.14, "gain": 0.35},
		{"wave": "triangle", "from": 784.0, "start": 0.36, "length": 0.4, "gain": 0.4},
		{"wave": "sine", "from": 1046.0, "start": 0.36, "length": 0.4, "gain": 0.15},
	],
	"lose": [
		{"wave": "triangle", "from": 392.0, "length": 0.2, "gain": 0.3},
		{"wave": "triangle", "from": 330.0, "start": 0.18, "length": 0.2, "gain": 0.3},
		{"wave": "triangle", "from": 262.0, "start": 0.36, "length": 0.45, "gain": 0.3},
	],
	"build": [
		{"wave": "sine", "from": 300.0, "to": 220.0, "length": 0.12, "gain": 0.5},
		{"wave": "triangle", "from": 660.0, "start": 0.04, "length": 0.1, "gain": 0.2},
	],
	"flood": [{"wave": "noise", "to": 500.0, "length": 0.6, "attack": 0.15, "gain": 0.7}],
	"hint": [
		{"wave": "sine", "from": 1318.0, "length": 0.1, "gain": 0.25},
		{"wave": "sine", "from": 1760.0, "start": 0.07, "length": 0.1, "gain": 0.25},
		{"wave": "sine", "from": 2093.0, "start": 0.14, "length": 0.16, "gain": 0.25},
	],
}

## Pentatonic notes for the calm music loop, in Hz.
const SCALE: Array[float] = [261.6, 293.7, 329.6, 392.0, 440.0, 523.3]
const MUSIC_RATE: int = 11025
const MUSIC_BEATS: int = 32
const MUSIC_BEAT_SECONDS: float = 0.5


func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://audio/sfx")
	DirAccess.make_dir_recursive_absolute("res://audio/music")
	var seed_value: int = 1
	for sound_name: String in SFX:
		var samples: PackedFloat32Array = SfxSynth.render(SFX[sound_name], seed_value)
		SfxSynth.to_stream(samples).save_to_wav("res://audio/sfx/%s.wav" % sound_name)
		seed_value += 1
	SfxSynth.to_stream(_music(), MUSIC_RATE).save_to_wav("res://audio/music/calm.wav")
	print("saved %d sounds and 1 music loop" % SFX.size())
	quit()


## A soft plucked loop that ends where it starts.
func _music() -> PackedFloat32Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	var recipe: Array = []
	var bass: Array[float] = [130.8, 98.0, 110.0, 87.3]
	for bar: int in MUSIC_BEATS / 8:
		recipe.append({"wave": "sine", "from": bass[bar], "start": bar * 8 * MUSIC_BEAT_SECONDS, "length": 8 * MUSIC_BEAT_SECONDS * 0.95, "attack": 0.4, "gain": 0.18})
	for beat: int in MUSIC_BEATS:
		if rng.randf() < 0.35:
			continue
		var note: float = SCALE[rng.randi_range(0, SCALE.size() - 1)]
		recipe.append({"wave": "triangle", "from": note, "start": beat * MUSIC_BEAT_SECONDS, "length": MUSIC_BEAT_SECONDS * 1.6, "attack": 0.01, "gain": 0.16})
	var samples: PackedFloat32Array = SfxSynth.render(recipe, 3, MUSIC_RATE)
	samples.resize(int(MUSIC_BEATS * MUSIC_BEAT_SECONDS * MUSIC_RATE))
	return samples
