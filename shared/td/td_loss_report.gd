class_name TdLossReport
extends RefCounted
## Tracks where damage came from during a TD run, so a loss can say why.

enum Cause { NONE, PATH, OWN_FIRE }

var leak_damage_by_path: Dictionary = {}
var stray_damage: int = 0


func record_leak(path_index: int, damage: int) -> void:
	leak_damage_by_path[path_index] = int(leak_damage_by_path.get(path_index, 0)) + damage


func record_stray(damage: int) -> void:
	stray_damage += damage


func leak_damage() -> int:
	var total: int = 0
	for key: Variant in leak_damage_by_path:
		total += int(leak_damage_by_path[key])
	return total


## The path that let the most damage through, or -1 if none did.
func worst_path() -> int:
	var worst: int = -1
	var most: int = 0
	for key: Variant in leak_damage_by_path:
		var dmg: int = int(leak_damage_by_path[key])
		if dmg > most or (dmg == most and worst != -1 and int(key) < worst):
			most = dmg
			worst = int(key)
	return worst


## The main reason for the damage taken: friendly fire when stray shots did at
## least as much as enemies, else the worst path.
func cause() -> Cause:
	if stray_damage == 0 and leak_damage() == 0:
		return Cause.NONE
	if stray_damage >= leak_damage():
		return Cause.OWN_FIRE
	return Cause.PATH
