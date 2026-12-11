extends Node
## Autoload for the coins shared by every game.

signal coins_changed(total: int)

var store: SaveStore


func _ready() -> void:
	if store == null:
		store = Save.store


func coins() -> int:
	return store.get_coins()


func add(amount: int) -> void:
	if amount <= 0:
		return
	store.set_coins(store.get_coins() + amount)
	coins_changed.emit(store.get_coins())


func spend(amount: int) -> bool:
	if amount < 0 or amount > store.get_coins():
		return false
	store.set_coins(store.get_coins() - amount)
	coins_changed.emit(store.get_coins())
	return true


## Spends the game's unlock cost and records the unlock. Returns false if coins
## are short or the game is not built yet.
func buy_unlock(game: GameInfo) -> bool:
	if store.is_unlocked(game.id):
		return true
	if not game.available:
		return false
	if not spend(game.unlock_cost):
		return false
	store.unlock(game.id)
	return true
