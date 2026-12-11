extends Node
## Placeholder for a rewarded-ad provider. No ad SDK is included.

signal rewarded_finished(granted: bool)


func is_available() -> bool:
	return OS.is_debug_build()


func show_rewarded(on_done: Callable) -> void:
	var granted: bool = OS.is_debug_build()
	rewarded_finished.emit(granted)
	on_done.call(granted)
