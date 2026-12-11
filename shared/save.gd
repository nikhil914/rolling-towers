extends Node
## Autoload that owns the player's save file.

signal settings_changed

var store: SaveStore = SaveStore.new()


func _ready() -> void:
	store.load_file()
	settings_changed.connect(UI.refresh_theme)
	UI.refresh_theme()
	for game: GameInfo in GameCatalog.load_default().games:
		if game.unlock_cost <= 0:
			store.unlock(game.id)


func _exit_tree() -> void:
	UI.release()


func write() -> void:
	store.save_file()


func set_setting(key: String, value: Variant) -> void:
	store.set_setting(key, value)
	write()
	settings_changed.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		write()
