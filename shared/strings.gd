class_name Strings
extends RefCounted
## Every player-facing string of the shell and game screens, kept in one place
## for later localization. Game and building names live in their data files.

const APP_TITLE: String = "Rolling Towers"
const BACK: String = "Back"
const SETTINGS: String = "Settings"
const PLAY: String = "Play"
const COINS: String = "%d coins"
const COINS_SHORT: String = "%d"
const LOCKED: String = "Locked"
const UNLOCK_FOR: String = "Unlock for %d"
const NEED_MORE_COINS: String = "Need %d more"
const BEST_STARS: String = "Best stars %d"
const STARS: String = "Stars %d/%d"
const FRACTION: String = "%d/%d"
const COMING_SOON: String = "Coming soon"
const QUIT_TITLE: String = "Quit"
const QUIT_TEXT: String = "Quit the game?"
const QUIT_OK: String = "Quit"
const QUIT_CANCEL: String = "Stay"

# Settings
const MUSIC_VOLUME: String = "Music volume"
const SFX_VOLUME: String = "Sound effects"
const VIBRATION: String = "Vibration"
const SLOW_MOTION: String = "Slow motion while dragging"
const REDUCE_MOTION: String = "Reduce motion"
const THEME: String = "Theme"
const THEME_SYSTEM: String = "System"
const THEME_LIGHT: String = "Light"
const THEME_DARK: String = "Dark"
const TEXT_SIZE: String = "Text size"
const TEXT_SIZES: PackedStringArray = ["Normal", "Large", "Larger"]
const ON: String = "On"
const OFF: String = "Off"

# Level select
const WAVES: String = "%d waves"
const NEEDS_STARS: String = "Needs %d stars"

# Shared play HUD
const PAUSE: String = "Pause"
const PAUSED: String = "Paused"
const RESUME: String = "Resume"
const RETRY: String = "Retry"
const LEVELS: String = "Levels"
const MENU: String = "Menu"
const NEXT_MAP: String = "Next map"
const SPEED: String = "%dx"
const START_WAVE: String = "Start wave (%d)"
const WAVE: String = "Wave %d/%d"
const GOLD: String = "Gold %d"
const UPGRADE: String = "Upgrade %d"
const MAX_LEVEL: String = "Max level"
const SELL: String = "Sell +%d"
const PRICE: String = "%s  %d"
const COINS_GAINED: String = "+%d coins"

# Rolling Towers
const LEAKS: String = "Leaks %d/%d"
const MOTOR: String = "Motor %d"
const MOTOR_FITTED: String = "Motor fitted"
const RT_BAR_HINT: String = "Tap a tower to upgrade or sell it."
const RT_HINT_BUY: String = "Drag a tower from the bar onto a grey rail"
const RT_HINT_DRAG: String = "Drag your tower along its rail to follow the enemies"
const RT_HINT_UPGRADE: String = "Tap a tower, then Upgrade to make it stronger"
const RT_RESULT_LINE: String = "Leaks %d   Kills %d"
const RT_WON: String = "Map cleared"
const RT_LOST: String = "Too many leaks"

# Friendly Fire Defense
const BASE_HP: String = "Base %d/%d"
const WALL_PRICE: String = "Wall  %d"
const FF_BAR_HINT: String = "Missed shots keep flying. Watch the red lines."
const FF_RESULT_LINE: String = "Base %d/%d   Stray hits %d"
const FF_WON: String = "Base held"
const FF_LOST: String = "Base destroyed"

# Tiny Island Builder
const ISLAND_RULES: String = "Place one building per turn. Neighbours change the score. Every 5 turns the outer ring of land floods, twice, and takes its buildings with it. The game ends when no empty land is left."
const FREE_PLAY: String = "Free play"
const FREE_PLAY_TEXT: String = "A new island every time."
const DAILY_ISLAND: String = "Daily island"
const DAILY_TEXT: String = "Same offers for everyone today."
const BEST: String = "Best %d"
const SCORE: String = "Score %d"
const TURN_LINE: String = "Turn %d   Empty land %d"
const FLOOD_IN_ONE: String = "Outer ring floods in 1 turn"
const FLOOD_IN: String = "Outer ring floods in %d turns"
const COAST_SAFE: String = "The coast is safe now"
const PICK_BUILDING: String = "Pick a building:"
const PICK_THEN_TAP: String = "Pick a building, then tap an empty tile."
const THEN_TAP: String = "Then tap an empty tile."
const TAP_EMPTY: String = "Tap an empty tile."
const POINTS_HERE: String = "%s points here. Tap again to build."
const FLOODS_SOON: String = "This tile floods soon."
const BUILD_HERE: String = "Build here"
const ON_ITS_OWN: String = "%s: %d on its own"
const WATER_BONUS: String = "+%d per side on water"
const PAIR_POINTS: String = "%s %s"
const FINAL_SCORE: String = "Final score %d"
const BEST_LINE: String = "Best %d"
const BEST_NEW: String = "Best %d  (new)"
const ISLAND_DONE: String = "Island complete"
const PLAY_AGAIN: String = "Play again"


## "+3" or "-2".
static func signed(value: int) -> String:
	return ("+%d" if value >= 0 else "%d") % value
