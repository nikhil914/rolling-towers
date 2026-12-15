class_name TdLevel
extends Resource

@export var map: TdMapDef
@export var waves: TdWaveSet
## Wave file loaded only when it is needed, so long level lists open fast.
## Used when waves is empty.
@export_file("*.tres") var waves_path: String = ""
## Total stars across all levels needed to play this one.
@export var stars_to_unlock: int = 0
## Save key for this level's stars. Empty uses the map id, as saves made
## before levels had their own ids do.
@export var id: String = ""
## What this level brings that is new, shown on its card and before the first wave.
@export var note: String = ""
## Tower ids that can be built here. Empty allows every tower.
@export var towers: PackedStringArray = []


func wave_set() -> TdWaveSet:
	if waves != null:
		return waves
	return load(waves_path) as TdWaveSet if waves_path != "" else null


func key() -> String:
	return id if id != "" else map.id


func allows_tower(tower_id: String) -> bool:
	return towers.is_empty() or towers.has(tower_id)
