class_name IslandSession
extends RefCounted
## Whether the next island is today's daily one, and whether to pick up the
## saved run instead of starting a new one.

static var daily: bool = false
static var resume: bool = false
