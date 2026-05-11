extends Node2D # Inherits properties of node: Node2D


### =================
### === Variables ===
### =================


## === References ===

@onready var side_bar = $UI/Sidebar # References the sidebar UI panel
@onready var t1_button = $UI/Sidebar/T1Button # References the tower 1 placement button
@onready var t2_button = $UI/Sidebar/T2Button # References the tower 2 placement button
@onready var t3_button = $UI/Sidebar/T3Button # References the tower 3 placement button
@onready var t4_button = $UI/Sidebar/T4Button # References the tower 4 placement button
@onready var t5_button = $UI/Sidebar/T5Button # References the tower 5 placement button
@onready var t6_button = $UI/Sidebar/T6Button # References the tower 6 placement button
@onready var t7_button = $UI/Sidebar/T7Button # References the tower 7 placement button
@onready var t8_button = $UI/Sidebar/T8Button # References the tower 8 placement button
@onready var start_wave_button = $UI/StartWaveButton # References the button used to start enemy waves
@onready var tower_preview = $BuildLayer/TowerPreview # References the tower preview sprite
@onready var build_layer = $BuildLayer # References the layer used for build mode visuals
@onready var tower_container = $MapRoot/TowerContainer # References the parent node that holds placed towers
@onready var exclusion_layer = $MapRoot/TowerExclusion # References the tilemap layer that blocks tower placement
@onready var path = $MapRoot/Path # References the path that enemies follow
@onready var top_bar: Control = $UI/TopBar # References the top HUD bar
@onready var health_bar: ProgressBar = $UI/TopBar/Row/HealthBar # References the lives bar UI element
@onready var money_label: Label = $UI/TopBar/Row/MoneyLabel # References the money text label
@onready var wave_label: Label = $UI/TopBar/Row/WaveLabel # References the wave number label
@onready var tower_panel: Control = $UI/TowerPanel # References the tower upgrade and sell panel
@onready var tp_title: Label = $UI/TowerPanel/HBox/Title # References the tower panel title text
@onready var tp_level: Label = $UI/TowerPanel/HBox/LevelLabel # References the tower level label
@onready var tp_cost: Label = $UI/TowerPanel/HBox/UpgradeLabel # References the upgrade cost label
@onready var tp_refund: Label = $UI/TowerPanel/HBox/SellLabel # References the sell refund label
@onready var tp_upgrade_btn: TextureButton = $UI/TowerPanel/HBox/UpgradeButton # References the tower upgrade button
@onready var tp_sell_btn: TextureButton = $UI/TowerPanel/HBox/SellButton # References the tower sell button
@onready var pause_button: TextureButton = $UI/PauseButton # References the pause button in the top right
@onready var pause_menu: Control = $UI/PauseMenu # References the full pause menu overlay
@onready var resume_button: TextureButton = $UI/PauseMenu/ResumeButton # References the resume button
@onready var settings_button: TextureButton = $UI/PauseMenu/SettingsButton # References the settings button in pause menu
@onready var help_button: TextureButton = $UI/PauseMenu/HelpButton # References the help button in pause menu
@onready var main_menu_button: TextureButton = $UI/PauseMenu/MenuButton # References the main menu button in pause menu
@onready var money_popups: Control = $UI/MoneyPopups # References the layer used for money popup text
@onready var ui_root: CanvasLayer = $UI # References the root UI canvas layer
@onready var map_root: Node2D = $MapRoot # References the root node of the map
@onready var poor_anim_player: AnimationPlayer = $UI/PoorAnimPlayer # References the animation player for low money feedback
@onready var poor_sfx: AudioStreamPlayer = $UI/PoorSFX # References the sound effect played when money is too low

## === Exports ===

@export var t1_preview_skin: Texture2D # Stores the preview texture for tower 1
@export var t2_preview_skin: Texture2D # Stores the preview texture for tower 2
@export var t3_preview_skin: Texture2D # Stores the preview texture for tower 3
@export var t4_preview_skin: Texture2D # Stores the preview texture for tower 4
@export var t5_preview_skin: Texture2D # Stores the preview texture for tower 5
@export var t6_preview_skin: Texture2D # Stores the preview texture for tower 6
@export var t7_preview_skin: Texture2D # Stores the preview texture for tower 7
@export var t8_preview_skin: Texture2D # Stores the preview texture for tower 8
@export var money_popup_settings: LabelSettings # Stores font and size settings for money popups

## === Constants ===

const START_MONEY: int = 6000 # Defines the amount of money the player starts with
const START_LIVES: int = 100 # Defines the amount of lives the player starts with
const END_WAVE_BONUS_BASE: int = 30 # Defines the base money bonus for completing a wave
const END_WAVE_BONUS_PER_WAVE: int = 6 # Defines extra bonus added per wave number
const GAME_OVER_SCENE: PackedScene = preload("res://scenes/ui/game_over.tscn") # Preloads the game over screen scene
const WAVE_INCOME_INTERVAL: float = 10 # Defines the time between income ticks during a wave
const WAVE_INCOME_BASE: int = 50 # Defines the base income gained per tick
const WAVE_INCOME_PER_WAVE: int = 5 # Defines extra income gained per wave number

## === Normals ===

var t1_scene: PackedScene = preload("res://scenes/towers/t1.tscn") # Preloads the tower 1 scene
var t2_scene: PackedScene = preload("res://scenes/towers/t2.tscn") # Preloads the tower 2 scene
var t3_scene: PackedScene = preload("res://scenes/towers/t3.tscn") # Preloads the tower 3 scene
var t4_scene: PackedScene = preload("res://scenes/towers/t4.tscn") # Preloads the tower 4 scene
var t5_scene: PackedScene = preload("res://scenes/towers/t5.tscn") # Preloads the tower 5 scene
var t6_scene: PackedScene = preload("res://scenes/towers/t6.tscn") # Preloads the tower 6 scene
var t7_scene: PackedScene = preload("res://scenes/towers/t7.tscn") # Preloads the tower 7 scene
var t8_scene: PackedScene = preload("res://scenes/towers/t8.tscn") # Preloads the tower 8 scene
var is_game_over: bool = false # Tracks whether the game over state has been triggered
var selected_tower_scene = preload("res://scenes/towers/t1.tscn") # Preloads the currently selected tower scene
var placing_tower = false # Tracks whether the player is currently placing a tower
var preview_range: float = 200 # Stores the preview range shown during tower placement
var range_indicator: Node2D # Stores the range indicator node used during placement
var current_wave = 0 # Tracks the current wave number
var enemies_alive = 0 # Tracks how many enemies are currently alive
var enemies_scheduled: int = 0 # Tracks how many enemies are planned for this wave
var enemies_resolved: int = 0 # Tracks how many enemies have died or escaped
var money: int = 0 # Tracks the player’s current money amount
var lives: int = 0 # Tracks the player’s current lives amount
var BONUS_DELAY: float = 2.0 # Stores the delay before giving the end of wave bonus
var bonus_timer_active: bool = false # Prevents multiple bonus timers from running
var build_phase: bool = false # Tracks whether the player is between waves
var selected_tower: Node2D = null # Stores the currently selected tower
var wave_income_active: bool = false # Tracks whether wave income is currently active
var income_loop_started: bool = false # Makes sure the income loop only starts once
var waves = [ # Stores the hardcoded content for each wave
	[ # Wave 1
		["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4], ["enemy_1", 0.4],
	],
	[ # Wave 2
		["enemy_2", 0.5], ["enemy_1", 0.49], ["enemy_1", 0.55], ["enemy_1", 0.47], ["enemy_1", 0.47], ["enemy_1", 0.51], ["enemy_1", 0.49], ["enemy_1", 0.56],
		["enemy_1", 0.42], ["enemy_1", 0.48], ["enemy_1", 0.48], ["enemy_1", 0.45], ["enemy_1", 0.45], ["enemy_1", 0.49],
	],
	[ # Wave 3
		["enemy_1", 0.49], ["enemy_1", 0.45], ["enemy_1", 0.43], ["enemy_1", 0.47], ["enemy_2", 0.51], ["enemy_1", 0.43], ["enemy_1", 0.5], ["enemy_1", 0.5],
		["enemy_1", 0.49], ["enemy_1", 0.43], ["enemy_1", 0.49], ["enemy_2", 0.41], ["enemy_1", 0.5], ["enemy_1", 0.47], ["enemy_1", 0.41], ["enemy_1", 0.42],
	],
	[ # Wave 4
		["enemy_1", 0.46], ["enemy_1", 0.44], ["enemy_2", 0.45], ["enemy_1", 0.5], ["enemy_1", 0.49], ["enemy_1", 0.44], ["enemy_1", 0.47], ["enemy_1", 0.44],
		["enemy_2", 0.48], ["enemy_1", 0.42], ["enemy_1", 0.42], ["enemy_1", 0.47], ["enemy_1", 0.41], ["enemy_1", 0.47], ["enemy_1", 0.41], ["enemy_2", 0.49],
		["enemy_1", 0.42], ["enemy_1", 0.49],
	],
	[ # Wave 5
		["enemy_1", 0.42], ["enemy_2", 0.45], ["enemy_1", 0.44], ["enemy_1", 0.43], ["enemy_1", 0.47], ["enemy_2", 0.4], ["enemy_1", 0.45], ["enemy_1", 0.43],
		["enemy_1", 0.42], ["enemy_1", 0.41], ["enemy_1", 0.44], ["enemy_1", 0.43], ["enemy_2", 0.4], ["enemy_1", 0.41], ["enemy_1", 0.4], ["enemy_1", 0.4],
		["enemy_1", 0.42], ["enemy_1", 0.44], ["enemy_1", 0.41], ["enemy_2", 0.4],
	],
	[ # Wave 6
		["enemy_2", 0.36], ["enemy_1", 0.35], ["enemy_2", 0.38], ["enemy_2", 0.33], ["enemy_2", 0.37], ["enemy_2", 0.31], ["enemy_2", 0.32], ["enemy_2", 0.39],
		["enemy_1", 0.34], ["enemy_2", 0.35], ["enemy_1", 0.34], ["enemy_2", 0.33], ["enemy_1", 0.31], ["enemy_2", 0.35], ["enemy_1", 0.4], ["enemy_2", 0.37],
		["enemy_2", 0.4], ["enemy_1", 0.32], ["enemy_2", 0.36], ["enemy_2", 0.33], ["enemy_2", 0.34], ["enemy_2", 0.34], ["enemy_2", 0.37],
	],
	[ # Wave 7
		["enemy_2", 0.37], ["enemy_2", 0.37], ["enemy_2", 0.38], ["enemy_2", 0.34], ["enemy_1", 0.37], ["enemy_2", 0.32], ["enemy_1", 0.32], ["enemy_2", 0.38],
		["enemy_2", 0.31], ["enemy_2", 0.36], ["enemy_2", 0.31], ["enemy_2", 0.31], ["enemy_2", 0.38], ["enemy_2", 0.32], ["enemy_2", 0.32], ["enemy_2", 0.36],
		["enemy_1", 0.38], ["enemy_2", 0.38], ["enemy_2", 0.33], ["enemy_2", 0.31], ["enemy_1", 0.39], ["enemy_2", 0.38], ["enemy_2", 0.39], ["enemy_2", 0.37],
	],
	[ # Wave 8
		["enemy_2", 0.38], ["enemy_2", 0.38], ["enemy_2", 0.32], ["enemy_2", 0.31], ["enemy_2", 0.36], ["enemy_2", 0.31], ["enemy_1", 0.39], ["enemy_2", 0.32],
		["enemy_2", 0.36], ["enemy_2", 0.36], ["enemy_2", 0.37], ["enemy_2", 0.34], ["enemy_2", 0.34], ["enemy_2", 0.32], ["enemy_2", 0.36], ["enemy_2", 0.35],
		["enemy_2", 0.31], ["enemy_2", 0.32], ["enemy_2", 0.39], ["enemy_2", 0.34], ["enemy_1", 0.32], ["enemy_2", 0.36], ["enemy_2", 0.35], ["enemy_2", 0.31],
		["enemy_2", 0.35],
	],
	[ # Wave 9
		["enemy_2", 0.33], ["enemy_1", 0.37], ["enemy_2", 0.3], ["enemy_2", 0.32], ["enemy_2", 0.33], ["enemy_2", 0.31], ["enemy_2", 0.31], ["enemy_2", 0.37],
		["enemy_2", 0.35], ["enemy_2", 0.37], ["enemy_1", 0.35], ["enemy_2", 0.3], ["enemy_2", 0.31], ["enemy_2", 0.36], ["enemy_2", 0.31], ["enemy_2", 0.3],
		["enemy_2", 0.3], ["enemy_2", 0.31], ["enemy_2", 0.32], ["enemy_2", 0.32], ["enemy_2", 0.31], ["enemy_2", 0.35], ["enemy_2", 0.31], ["enemy_2", 0.3],
		["enemy_2", 0.33], ["enemy_2", 0.36], ["enemy_2", 0.37], ["enemy_2", 0.32],
	],
	[ # Wave 10
		["enemy_2", 0.34], ["enemy_2", 0.29], ["enemy_2", 0.34], ["enemy_2", 0.32], ["enemy_2", 0.32], ["enemy_2", 0.34], ["enemy_2", 0.33], ["enemy_2", 0.29],
		["enemy_2", 0.29], ["enemy_2", 0.3], ["enemy_2", 0.29], ["enemy_2", 0.35], ["enemy_2", 0.29], ["enemy_2", 0.35], ["enemy_2", 0.33], ["enemy_2", 0.31],
		["enemy_2", 0.31], ["enemy_2", 0.29], ["enemy_2", 0.3], ["enemy_2", 0.31], ["enemy_2", 0.32], ["enemy_2", 0.3], ["enemy_2", 0.3], ["enemy_2", 0.35],
		["enemy_2", 0.32], ["enemy_2", 0.31], ["enemy_2", 0.3], ["enemy_2", 0.3], ["enemy_2", 0.34], ["enemy_2", 0.3], ["enemy_2", 0.34], ["enemy_2", 0.32],
		["enemy_2", 0.33],
	],
	[ # Wave 11
		["enemy_2", 0.31], ["enemy_2", 0.31], ["enemy_3", 0.28], ["enemy_2", 0.29], ["enemy_2", 0.27], ["enemy_3", 0.32], ["enemy_2", 0.27], ["enemy_2", 0.31],
		["enemy_2", 0.28], ["enemy_2", 0.3], ["enemy_3", 0.3], ["enemy_2", 0.29], ["enemy_2", 0.26], ["enemy_2", 0.29], ["enemy_2", 0.31], ["enemy_2", 0.29],
		["enemy_3", 0.3], ["enemy_2", 0.3], ["enemy_2", 0.3], ["enemy_2", 0.3], ["enemy_3", 0.31], ["enemy_2", 0.32], ["enemy_2", 0.26], ["enemy_3", 0.32],
		["enemy_3", 0.26], ["enemy_2", 0.3], ["enemy_3", 0.27], ["enemy_2", 0.27], ["enemy_2", 0.28],
	],
	[ # Wave 12
		["enemy_2", 0.29], ["enemy_2", 0.27], ["enemy_2", 0.28], ["enemy_3", 0.29], ["enemy_2", 0.28], ["enemy_3", 0.27], ["enemy_2", 0.28], ["enemy_3", 0.26],
		["enemy_2", 0.29], ["enemy_3", 0.29], ["enemy_2", 0.26], ["enemy_2", 0.31], ["enemy_2", 0.3], ["enemy_2", 0.31], ["enemy_2", 0.26], ["enemy_3", 0.29],
		["enemy_2", 0.3], ["enemy_2", 0.27], ["enemy_3", 0.26], ["enemy_2", 0.31], ["enemy_3", 0.31], ["enemy_2", 0.27], ["enemy_2", 0.27], ["enemy_3", 0.29],
		["enemy_2", 0.28], ["enemy_2", 0.29], ["enemy_2", 0.27], ["enemy_3", 0.3], ["enemy_2", 0.3], ["enemy_2", 0.29], ["enemy_3", 0.3], ["enemy_2", 0.31],
		["enemy_2", 0.3],
	],
	[ # Wave 13
		["enemy_2", 0.26], ["enemy_2", 0.28], ["enemy_3", 0.28], ["enemy_2", 0.26], ["enemy_3", 0.29], ["enemy_3", 0.29], ["enemy_2", 0.29], ["enemy_2", 0.3],
		["enemy_2", 0.28], ["enemy_3", 0.29], ["enemy_2", 0.27], ["enemy_2", 0.29], ["enemy_2", 0.29], ["enemy_2", 0.28], ["enemy_2", 0.26], ["enemy_3", 0.28],
		["enemy_2", 0.29], ["enemy_2", 0.27], ["enemy_2", 0.3], ["enemy_2", 0.3], ["enemy_3", 0.29], ["enemy_2", 0.29], ["enemy_3", 0.26], ["enemy_2", 0.27],
		["enemy_2", 0.27], ["enemy_3", 0.3], ["enemy_2", 0.3], ["enemy_2", 0.26], ["enemy_3", 0.3], ["enemy_2", 0.27], ["enemy_3", 0.29], ["enemy_2", 0.29],
		["enemy_2", 0.28], ["enemy_3", 0.29], ["enemy_2", 0.29],
	],
	[ # Wave 14
		["enemy_2", 0.27], ["enemy_3", 0.27], ["enemy_2", 0.27], ["enemy_2", 0.29], ["enemy_2", 0.3], ["enemy_2", 0.25], ["enemy_3", 0.29], ["enemy_2", 0.29],
		["enemy_2", 0.27], ["enemy_3", 0.29], ["enemy_2", 0.27], ["enemy_3", 0.27], ["enemy_3", 0.29], ["enemy_2", 0.25], ["enemy_2", 0.25], ["enemy_2", 0.28],
		["enemy_2", 0.3], ["enemy_2", 0.26], ["enemy_2", 0.29], ["enemy_3", 0.27], ["enemy_2", 0.26], ["enemy_3", 0.27], ["enemy_2", 0.29], ["enemy_3", 0.3],
		["enemy_2", 0.26], ["enemy_2", 0.29], ["enemy_3", 0.28], ["enemy_2", 0.3], ["enemy_3", 0.25], ["enemy_2", 0.3], ["enemy_2", 0.29], ["enemy_3", 0.28],
		["enemy_2", 0.29], ["enemy_2", 0.3], ["enemy_2", 0.3], ["enemy_2", 0.29],
	],
	[ # Wave 15
		["enemy_2", 0.27], ["enemy_2", 0.26], ["enemy_2", 0.26], ["enemy_3", 0.26], ["enemy_3", 0.29], ["enemy_3", 0.3], ["enemy_2", 0.29], ["enemy_2", 0.26],
		["enemy_3", 0.25], ["enemy_2", 0.3], ["enemy_2", 0.27], ["enemy_2", 0.25], ["enemy_3", 0.27], ["enemy_2", 0.26], ["enemy_3", 0.27], ["enemy_2", 0.29],
		["enemy_2", 0.29], ["enemy_2", 0.28], ["enemy_3", 0.25], ["enemy_2", 0.26], ["enemy_2", 0.25], ["enemy_2", 0.29], ["enemy_3", 0.26], ["enemy_2", 0.27],
		["enemy_2", 0.27], ["enemy_2", 0.29], ["enemy_3", 0.3], ["enemy_2", 0.26], ["enemy_2", 0.27], ["enemy_2", 0.26], ["enemy_2", 0.29], ["enemy_3", 0.29],
		["enemy_2", 0.3], ["enemy_3", 0.29], ["enemy_2", 0.26], ["enemy_3", 0.27], ["enemy_2", 0.28], ["enemy_2", 0.3],
	],
	[ # Wave 16
		["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_2", 0.26], ["enemy_2", 0.27], ["enemy_3", 0.26], ["enemy_2", 0.24], ["enemy_2", 0.27], ["enemy_3", 0.24],
		["enemy_3", 0.24], ["enemy_2", 0.24], ["enemy_3", 0.25], ["enemy_3", 0.23], ["enemy_2", 0.23], ["enemy_2", 0.26], ["enemy_2", 0.25], ["enemy_2", 0.26],
		["enemy_3", 0.23], ["enemy_2", 0.27], ["enemy_3", 0.27], ["enemy_2", 0.23], ["enemy_2", 0.27], ["enemy_3", 0.25], ["enemy_2", 0.24], ["enemy_2", 0.26],
		["enemy_3", 0.25], ["enemy_2", 0.27], ["enemy_3", 0.24], ["enemy_2", 0.27], ["enemy_2", 0.26], ["enemy_3", 0.24], ["enemy_2", 0.27], ["enemy_3", 0.27],
		["enemy_2", 0.27], ["enemy_2", 0.27], ["enemy_3", 0.23],
	],
	[ # Wave 17
		["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_3", 0.26], ["enemy_2", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_2", 0.24], ["enemy_3", 0.23],
		["enemy_3", 0.27], ["enemy_3", 0.25], ["enemy_2", 0.24], ["enemy_2", 0.26], ["enemy_3", 0.26], ["enemy_2", 0.27], ["enemy_2", 0.25], ["enemy_3", 0.24],
		["enemy_3", 0.26], ["enemy_2", 0.24], ["enemy_3", 0.26], ["enemy_3", 0.26], ["enemy_2", 0.23], ["enemy_3", 0.27], ["enemy_3", 0.26], ["enemy_3", 0.23],
		["enemy_3", 0.26], ["enemy_2", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_2", 0.26], ["enemy_3", 0.24],
		["enemy_3", 0.27], ["enemy_2", 0.27], ["enemy_3", 0.26], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_2", 0.27], ["enemy_2", 0.23], ["enemy_3", 0.23],
	],
	[ # Wave 18
		["enemy_3", 0.23], ["enemy_2", 0.26], ["enemy_3", 0.25], ["enemy_2", 0.24], ["enemy_2", 0.25], ["enemy_3", 0.26], ["enemy_2", 0.26], ["enemy_2", 0.25],
		["enemy_3", 0.25], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_3", 0.26], ["enemy_2", 0.24], ["enemy_3", 0.27], ["enemy_3", 0.26],
		["enemy_3", 0.26], ["enemy_3", 0.27], ["enemy_2", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_2", 0.26], ["enemy_3", 0.25], ["enemy_3", 0.26],
		["enemy_2", 0.26], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_2", 0.25], ["enemy_3", 0.27], ["enemy_3", 0.24], ["enemy_2", 0.24], ["enemy_3", 0.23],
		["enemy_2", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_3", 0.23], ["enemy_3", 0.26], ["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_3", 0.24],
	],
	[ # Wave 19
		["enemy_2", 0.24], ["enemy_2", 0.24], ["enemy_3", 0.23], ["enemy_2", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.24],
		["enemy_3", 0.26], ["enemy_3", 0.27], ["enemy_3", 0.26], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.25],
		["enemy_3", 0.26], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_3", 0.27], ["enemy_3", 0.27], ["enemy_3", 0.27], ["enemy_3", 0.25], ["enemy_3", 0.24],
		["enemy_3", 0.27], ["enemy_2", 0.27], ["enemy_3", 0.27], ["enemy_3", 0.26], ["enemy_2", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.23],
		["enemy_3", 0.26], ["enemy_3", 0.27], ["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.27], ["enemy_3", 0.27], ["enemy_3", 0.26],
	],
	[ # Wave 20
		["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_2", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.27], ["enemy_3", 0.24],
		["enemy_3", 0.24], ["enemy_3", 0.26], ["enemy_3", 0.25], ["enemy_3", 0.27], ["enemy_3", 0.23], ["enemy_3", 0.27], ["enemy_3", 0.26], ["enemy_3", 0.26],
		["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.26], ["enemy_3", 0.25], ["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.27],
		["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_3", 0.26], ["enemy_3", 0.25], ["enemy_3", 0.26], ["enemy_3", 0.25], ["enemy_3", 0.25],
		["enemy_3", 0.26], ["enemy_3", 0.24], ["enemy_3", 0.26], ["enemy_3", 0.25], ["enemy_3", 0.27], ["enemy_3", 0.26], ["enemy_3", 0.24], ["enemy_3", 0.23],
		["enemy_3", 0.24], ["enemy_3", 0.27],
	],
	[ # Wave 21
		["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_4", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.25], ["enemy_4", 0.25],
		["enemy_3", 0.22], ["enemy_3", 0.25], ["enemy_3", 0.22], ["enemy_3", 0.23], ["enemy_4", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.25],
		["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_4", 0.24],
		["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_4", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.24],
		["enemy_4", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.23],
	],
	[ # Wave 22
		["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_4", 0.23], ["enemy_3", 0.22], ["enemy_4", 0.22], ["enemy_3", 0.23],
		["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.25], ["enemy_3", 0.22],
		["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_4", 0.25], ["enemy_3", 0.22], ["enemy_3", 0.25],
		["enemy_3", 0.25], ["enemy_3", 0.22], ["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.24],
		["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.25], ["enemy_3", 0.23], ["enemy_4", 0.23], ["enemy_3", 0.25],
		["enemy_3", 0.22],
	],
	[ # Wave 23
		["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_4", 0.25], ["enemy_4", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_3", 0.23],
		["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_4", 0.23], ["enemy_3", 0.25],
		["enemy_4", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.25], ["enemy_3", 0.22],
		["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.22], ["enemy_3", 0.25], ["enemy_4", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.23],
		["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_4", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_3", 0.24],
		["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.23],
	],
	[ # Wave 24
		["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_4", 0.22], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.22],
		["enemy_3", 0.23], ["enemy_3", 0.25], ["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_4", 0.24],
		["enemy_4", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.25], ["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.25], ["enemy_3", 0.22],
		["enemy_3", 0.22], ["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.25],
		["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.25],
		["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_4", 0.24], ["enemy_3", 0.24],
	],
	[ # Wave 25
		["enemy_4", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.24], ["enemy_5", 0.21], ["enemy_3", 0.24], ["enemy_4", 0.22], ["enemy_3", 0.21],
		["enemy_4", 0.23], ["enemy_3", 0.21], ["enemy_3", 0.22], ["enemy_4", 0.22], ["enemy_3", 0.21], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.24],
		["enemy_3", 0.23], ["enemy_3", 0.21], ["enemy_4", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.21], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_5", 0.22],
		["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.21], ["enemy_3", 0.24], ["enemy_3", 0.21], ["enemy_3", 0.21], ["enemy_4", 0.22], ["enemy_3", 0.23],
		["enemy_4", 0.24], ["enemy_3", 0.21], ["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.22], ["enemy_3", 0.23],
		["enemy_3", 0.23], ["enemy_4", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_4", 0.23], ["enemy_3", 0.24],
	],
	[ # Wave 26
		["enemy_3", 0.23], ["enemy_4", 0.22], ["enemy_3", 0.21], ["enemy_3", 0.23], ["enemy_4", 0.22], ["enemy_3", 0.21], ["enemy_5", 0.21], ["enemy_3", 0.21],
		["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_3", 0.24], ["enemy_4", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_4", 0.21], ["enemy_3", 0.21],
		["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.21], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.22],
		["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_4", 0.24], ["enemy_3", 0.22], ["enemy_4", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.22],
		["enemy_3", 0.23], ["enemy_4", 0.21], ["enemy_3", 0.21], ["enemy_4", 0.21], ["enemy_3", 0.22], ["enemy_3", 0.21], ["enemy_4", 0.23], ["enemy_3", 0.21],
		["enemy_4", 0.23], ["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_5", 0.22], ["enemy_3", 0.24], ["enemy_4", 0.24], ["enemy_3", 0.23],
	],
	[ # Wave 27
		["enemy_3", 0.21], ["enemy_3", 0.21], ["enemy_3", 0.22], ["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.21], ["enemy_4", 0.21],
		["enemy_3", 0.21], ["enemy_3", 0.23], ["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_5", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.22],
		["enemy_3", 0.24], ["enemy_3", 0.21], ["enemy_3", 0.21], ["enemy_3", 0.21], ["enemy_4", 0.23], ["enemy_3", 0.21], ["enemy_3", 0.23], ["enemy_3", 0.23],
		["enemy_3", 0.22], ["enemy_3", 0.21], ["enemy_4", 0.23], ["enemy_4", 0.21], ["enemy_3", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.21], ["enemy_4", 0.23],
		["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.24],
		["enemy_4", 0.24], ["enemy_3", 0.22], ["enemy_4", 0.23], ["enemy_4", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_5", 0.24],
		["enemy_3", 0.24],
	],
	[ # Wave 28
		["enemy_3", 0.21], ["enemy_3", 0.23], ["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_4", 0.23],
		["enemy_3", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_3", 0.21], ["enemy_3", 0.22], ["enemy_3", 0.23], ["enemy_3", 0.22],
		["enemy_3", 0.24], ["enemy_3", 0.24], ["enemy_4", 0.22], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_4", 0.23], ["enemy_3", 0.23], ["enemy_3", 0.21],
		["enemy_3", 0.21], ["enemy_3", 0.21], ["enemy_4", 0.23], ["enemy_3", 0.22], ["enemy_3", 0.22], ["enemy_4", 0.23], ["enemy_3", 0.21], ["enemy_3", 0.23],
		["enemy_3", 0.22], ["enemy_4", 0.21], ["enemy_3", 0.21], ["enemy_3", 0.24], ["enemy_3", 0.21], ["enemy_3", 0.21], ["enemy_4", 0.21], ["enemy_3", 0.24],
		["enemy_3", 0.24], ["enemy_3", 0.22], ["enemy_4", 0.22], ["enemy_3", 0.24], ["enemy_3", 0.23], ["enemy_3", 0.23], ["enemy_4", 0.23], ["enemy_3", 0.24],
		["enemy_5", 0.23], ["enemy_3", 0.24], ["enemy_4", 0.22],
	],
	[ # Wave 29
		["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_5", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_5", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.2],
		["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_5", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.22],
		["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_5", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.22],
		["enemy_4", 0.22], ["enemy_6", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.2],
		["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_4", 0.22], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.21],
		["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.22], ["enemy_4", 0.2], ["enemy_5", 0.22],
		["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_4", 0.22],
	],
	[ # Wave 30
		["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_5", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.2],
		["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_6", 0.2],
		["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_5", 0.2], ["enemy_4", 0.2],
		["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.22],
		["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.22], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.22],
		["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.22],
		["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_5", 0.2], ["enemy_4", 0.22], ["enemy_4", 0.2], ["enemy_4", 0.22],
	],
	[ # Wave 31
		["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.19], ["enemy_5", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.21],
		["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_6", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21],
		["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.2],
		["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_5", 0.2], ["enemy_4", 0.2],
		["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.2],
		["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.2],
		["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_5", 0.21], ["enemy_4", 0.21],
	],
	[ # Wave 32
		["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_6", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.19], ["enemy_4", 0.19],
		["enemy_4", 0.2], ["enemy_5", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.21],
		["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.19], ["enemy_4", 0.2],
		["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.2], ["enemy_4", 0.19],
		["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.2],
		["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_5", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.19], ["enemy_4", 0.21],
		["enemy_4", 0.21], ["enemy_4", 0.19], ["enemy_4", 0.2], ["enemy_4", 0.19], ["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.21], ["enemy_4", 0.21],
		["enemy_4", 0.21],
	],
	[ # Wave 33
		["enemy_5", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_5", 0.18], ["enemy_7", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19],
		["enemy_5", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_5", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.19],
		["enemy_6", 0.19], ["enemy_5", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_5", 0.18], ["enemy_6", 0.19], ["enemy_7", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_5", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19],
		["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_7", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18],
	],
	[ # Wave 34
		["enemy_5", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_7", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18],
		["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_5", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.19], ["enemy_6", 0.18],
		["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.19], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_5", 0.18],
	],
	[ # Wave 35
		["enemy_5", 0.19], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_5", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.18],
		["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.19], ["enemy_6", 0.18], ["enemy_6", 0.19], ["enemy_6", 0.19],
	],
	[ # Wave 36
		["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_8", 0.18], ["enemy_6", 0.17], ["enemy_7", 0.17], ["enemy_6", 0.17],
		["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17],
		["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.17], ["enemy_7", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_7", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_8", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_7", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.17],
	],
	[ # Wave 37
		["enemy_6", 0.17], ["enemy_7", 0.17], ["enemy_7", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17],
		["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.17],
		["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.17], ["enemy_6", 0.17],
		["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18],
		["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_8", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.17],
	],
	[ # Wave 38
		["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18],
		["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_8", 0.17],
		["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18],
		["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18],
		["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.17], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.18],
		["enemy_6", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18],
		["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18], ["enemy_6", 0.18],
		["enemy_6", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_8", 0.17], ["enemy_6", 0.18],
	],
	[ # Wave 39
		["enemy_7", 0.17], ["enemy_7", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_6", 0.18],
		["enemy_7", 0.18], ["enemy_6", 0.18], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18],
		["enemy_7", 0.17], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_8", 0.18],
		["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.18],
		["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_6", 0.18], ["enemy_7", 0.18],
		["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_6", 0.17], ["enemy_7", 0.18],
		["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_7", 0.17], ["enemy_7", 0.18], ["enemy_7", 0.18], ["enemy_7", 0.17], ["enemy_7", 0.18],
		["enemy_7", 0.18], ["enemy_7", 0.18],
	],
	[ # Wave 40
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_8", 0.16], ["enemy_7", 0.16], ["enemy_8", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_8", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_8", 0.15],
	],
	[ # Wave 41
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_8", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_8", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_8", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
	],
	[ # Wave 42
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_8", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
	],
	[ # Wave 43
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_8", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
	],
	[ # Wave 44
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_8", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_8", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
	],
	[ # Wave 45
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_8", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_8", 0.15], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
	],
	[ # Wave 46
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_8", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
	],
	[ # Wave 47
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_8", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
	],
	[ # Wave 48
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_8", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16],
	],
	[ # Wave 49
		["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_8", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.15],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.16], ["enemy_7", 0.15], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16], ["enemy_7", 0.16],
		["enemy_7", 0.15], ["enemy_7", 0.16],
	],
	[ # Wave 50
		["enemy_8", 0.14], ["enemy_8", 0.14], ["enemy_8", 0.14], ["enemy_8", 0.14], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.12], ["enemy_8", 0.14],
		["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14],
		["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14],
		["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.14], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13],
		["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13],
		["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13],
		["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14],
		["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13],
		["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14],
		["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13],
		["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.14],
		["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13],
		["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.13], ["enemy_8", 0.14], ["enemy_8", 0.13],
		["beefy", 1.0],
	],
]


### =================
### === Functions ===
### =================


## === Setup ===

func _ready(): # Called to make sure the game starts in a clean state
	get_tree().paused = false # Forces the scene tree to be unpaused
	start_wave_button.pressed.connect(start_next_wave) # Connects start wave button to wave starter
	start_wave_button.visible = true # Shows the start wave button
	t1_button.pressed.connect(on_t1_button_pressed) # Connects tower 1 button to build mode
	t2_button.pressed.connect(on_t2_button_pressed) # Connects tower 2 button to build mode
	t3_button.pressed.connect(on_t3_button_pressed) # Connects tower 3 button to build mode
	t4_button.pressed.connect(on_t4_button_pressed) # Connects tower 4 button to build mode
	t5_button.pressed.connect(on_t5_button_pressed) # Connects tower 5 button to build mode
	t6_button.pressed.connect(on_t6_button_pressed) # Connects tower 6 button to build mode
	t7_button.pressed.connect(on_t7_button_pressed) # Connects tower 7 button to build mode
	t8_button.pressed.connect(on_t8_button_pressed) # Connects tower 8 button to build mode
	pause_button.pressed.connect(_on_pause_pressed) # Connects pause button to pause menu
	resume_button.pressed.connect(_on_resume_pressed) # Connects resume button to unpause
	settings_button.pressed.connect(_on_pause_settings_pressed) # Connects settings button to settings menu
	help_button.pressed.connect(_on_pause_help_pressed) # Connects help button to help menu
	main_menu_button.pressed.connect(_on_pause_main_menu_pressed) # Connects menu button to main menu
	pause_menu.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows pause menu to process while paused
	resume_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows resume button to work while paused
	settings_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows settings button to work while paused
	help_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows help button to work while paused
	main_menu_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows menu button to work while paused
	tower_preview.visible = false # Hides tower preview at game start
	money = START_MONEY # Sets starting money value
	lives = START_LIVES # Sets starting lives value
	update_hud() # Updates all HUD values immediately
	setup_tower_panel() # Sets up upgrade and sell panel
	if tower_panel: # Checks that tower panel exists
		tower_panel.visible = false # Hides tower panel at game start
	pause_menu.visible = false # Hides pause menu at game start
	get_tree().paused = false # Ensures the game starts unpaused

func setup_tower_panel() -> void: # Called to make sure tower panel buttons are wired
	if tower_panel: # Checks that tower panel exists
		tower_panel.visible = false # Keeps tower panel hidden by default
	if tp_upgrade_btn: # Checks that upgrade button exists
		tp_upgrade_btn.pressed.connect(_on_upgrade_pressed) # Connects upgrade button logic
	if tp_sell_btn: # Checks that sell button exists
		tp_sell_btn.pressed.connect(_on_sell_pressed) # Connects sell button logic

func update_hud() -> void: # Called to update all HUD elements
	health_bar.max_value = START_LIVES # Keeps health bar scale consistent
	health_bar.value = lives # Updates health bar value
	money_label.text = "£%d" % money # Updates money text
	if build_phase: # Checks if player is between waves
		wave_label.text = "Wave %d — Build phase" % current_wave # Shows build phase text
	else:
		wave_label.text = "Wave %d" % current_wave # Shows current wave number
	if tower_panel and tower_panel.visible and selected_tower != null and is_instance_valid(selected_tower):
		refresh_tower_panel() # Updates tower panel values

## === Input ===

func _physics_process(_delta: float) -> void: # Called to update placement visuals every frame
	if placing_tower: # Checks if player is in build mode
		var mouse_world: Vector2 = get_global_mouse_position() # Gets mouse position in world space
		var cell: Vector2i = exclusion_layer.local_to_map(exclusion_layer.to_local(mouse_world)) # Converts mouse position to tile cell
		var tile_world: Vector2 = exclusion_layer.to_global(exclusion_layer.map_to_local(cell)) # Converts cell to world position
		tower_preview.global_position = tile_world # Moves preview to snapped tile
		if range_indicator: # Checks that range indicator exists
			range_indicator.global_position = tile_world # Moves range indicator with preview

func _input(event: InputEvent) -> void: # Called to handle build placement input
	if not placing_tower: # Checks if build mode is inactive
		return
	if event is InputEventMouseButton and event.pressed: # Checks if mouse button is pressed
		if _is_mouse_over_sidebar() or _is_mouse_over_panel(): # Checks if mouse is over UI
			return
		if event.button_index == MOUSE_BUTTON_LEFT: # Checks for left click
			var world_pos: Vector2 = get_global_mouse_position() # Gets mouse world position
			var cell: Vector2i = exclusion_layer.local_to_map(exclusion_layer.to_local(world_pos)) # Converts mouse to tile cell
			if can_place_tower(cell): # Checks that placement is valid
				place_tower(cell) # Places the tower
			else:
				poor_sfx.play()
		elif event.button_index == MOUSE_BUTTON_RIGHT: # Checks for right click
			placing_tower = false # Exits build mode
			tower_preview.visible = false # Hides tower preview
			if tower_panel: # Checks that tower panel exists
				tower_panel.visible = false # Hides tower panel
			clear_selected_range_indicator() # Clears range indicator

func _unhandled_input(event: InputEvent) -> void: # Called to handle deselection clicks
	if placing_tower: # Checks if player is placing a tower
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: # Checks for left click
		if _is_mouse_over_sidebar() or _is_mouse_over_panel(): # Checks if click is on UI
			return
		deselect_tower() # Deselects tower and hides UI

## === Waves ===

func start_next_wave() -> void: # Called to make sure the next wave starts
	if current_wave >= waves.size(): # Checks if there are no waves left
		print("All waves complete!")
		return
	start_wave_button.visible = false # Hides start wave button
	current_wave += 1 # Increments wave number
	build_phase = false # Leaves build phase
	update_hud() # Updates HUD values
	var wave_data = waves[current_wave - 1] # Stores data for current wave
	enemies_alive = 0 # Resets active enemy counter
	enemies_scheduled = wave_data.size() # Stores total enemies for this wave
	enemies_resolved = 0 # Resets resolved enemy counter
	await get_tree().create_timer(1.0).timeout # Waits before spawning enemies
	wave_income_active = true # Enables passive income
	if not income_loop_started: # Checks if income loop has started
		income_loop_started = true # Marks income loop as started
		passive_income() # Starts passive income loop
	await spawn_enemies(wave_data) # Spawns enemies for this wave

func spawn_enemies(wave_data): # Called to spawn enemies for a wave
	for enemy_data in wave_data: # Loops through enemy list
		var scene_path = "res://scenes/enemies/%s.tscn" % enemy_data[0] # Builds enemy scene path
		var enemy_scene: PackedScene = load(scene_path) # Loads enemy scene
		if enemy_scene == null: # Checks if scene failed to load
			continue
		var new_enemy = enemy_scene.instantiate() # Instantiates enemy
		path.add_child(new_enemy, true) # Adds enemy to path
		enemies_alive += 1 # Increments active enemy count
		if new_enemy.has_signal("died"): # Checks if enemy has died signal
			new_enemy.connect("died", Callable(self, "_on_enemy_died")) # Connects death handler
		if new_enemy.has_signal("escaped"): # Checks if enemy has escaped signal
			new_enemy.connect("escaped", Callable(self, "_on_enemy_escaped")) # Connects escape handler
		await get_tree().create_timer(enemy_data[1]).timeout # Waits before spawning next enemy

func award_end_of_wave_bonus() -> void: # Called to make sure the end-of-wave bonus is awarded
	if not is_inside_tree(): # Checks if this node is still inside the scene tree
		return
	if bonus_timer_active: # Checks if a bonus timer is already running
		return
	bonus_timer_active = true # Locks bonus logic while timer is running
	var __bonus:int = END_WAVE_BONUS_BASE + END_WAVE_BONUS_PER_WAVE * current_wave # Calculates end-of-wave bonus amount
	var tree := get_tree() # Gets reference to the scene tree
	if tree == null: # Checks that the scene tree exists
		bonus_timer_active = false # Unlocks bonus logic
		return
	await tree.create_timer(BONUS_DELAY).timeout # Waits before applying the bonus
	if not is_inside_tree(): # Checks if this node still exists after the delay
		bonus_timer_active = false # Unlocks bonus logic
		return
	money += __bonus # Adds bonus money to total
	update_hud() # Updates HUD values
	show_money_popup(__bonus, true) # Shows positive money popup
	bonus_timer_active = false # Unlocks bonus logic for next wave

## === Income ===

func passive_income() -> void: # Called to make sure passive income is paid during waves
	while is_inside_tree(): # Keeps loop running while scene exists
		await get_tree().create_timer(WAVE_INCOME_INTERVAL).timeout # Waits before next income tick
		if not is_inside_tree(): # Checks if scene is being freed
			break
		if not wave_income_active: # Checks if wave income should currently be active
			continue
		var amount: int = WAVE_INCOME_BASE + WAVE_INCOME_PER_WAVE * current_wave # Calculates passive income amount
		money += amount # Adds passive income to total money
		update_hud() # Updates HUD values
		show_money_popup(amount, true) # Shows positive money popup

## === Enemy Events ===

func _on_enemy_died(_reward: int) -> void: # Called to check when an enemy is killed
	if not is_inside_tree(): # Checks if game scene is still active
		return
	enemies_alive -= 1 # Decreases number of active enemies
	if enemies_alive < 0: # Checks that enemy count does not go negative
		enemies_alive = 0
	enemies_resolved += 1 # Increases resolved enemy counter
	if enemies_resolved >= enemies_scheduled: # Checks if all enemies are dealt with
		wave_income_active = false # Stops passive income
		start_wave_button.visible = true # Shows start wave button
		build_phase = true # Enters build phase
		update_hud() # Updates HUD to show build phase
		award_end_of_wave_bonus() # Triggers end-of-wave bonus

func _on_enemy_escaped(damage: int) -> void: # Called to check when an enemy escapes
	if not is_inside_tree(): # Checks if game scene is still active
		return
	lives -= damage # Subtracts lives by escape damage
	if lives < 0: # Checks that lives do not go negative
		lives = 0
	update_hud() # Updates HUD values
	if lives <= 0: # Checks if player has no lives left
		game_over() # Ends the game
		return
	enemies_alive -= 1 # Decreases number of active enemies
	if enemies_alive < 0: # Checks that enemy count does not go negative
		enemies_alive = 0
	enemies_resolved += 1 # Increases resolved enemy counter
	if enemies_resolved >= enemies_scheduled: # Checks if all enemies are dealt with
		wave_income_active = false # Stops passive income
		start_wave_button.visible = true # Shows start wave button
		build_phase = true # Enters build phase
		update_hud() # Updates HUD to show build phase
		award_end_of_wave_bonus() # Triggers end-of-wave bonus

## === Build Mode and Placement ===

func on_tower_button_pressed() -> void: # Called to make sure build mode starts correctly
	placing_tower = true # Enables build mode
	selected_tower = null # Clears selected tower
	tower_preview.visible = true # Shows tower preview
	if tower_panel: # Checks that tower panel exists
		tower_panel.visible = false # Hides tower panel while placing
	clear_selected_range_indicator() # Clears any existing range indicator
	if range_indicator and is_instance_valid(range_indicator): # Checks if a preview ring exists
		range_indicator.queue_free() # Removes old preview ring
	range_indicator = make_range_indicator(preview_range) # Creates new preview ring
	build_layer.add_child(range_indicator) # Adds preview ring to build layer
	var mouse_world: Vector2 = get_global_mouse_position() # Gets mouse position in world space
	var cell: Vector2i = exclusion_layer.local_to_map(exclusion_layer.to_local(mouse_world)) # Converts mouse position to tile cell
	var tile_world: Vector2 = exclusion_layer.to_global(exclusion_layer.map_to_local(cell)) # Converts tile cell to world position
	range_indicator.global_position = tile_world # Moves range indicator to snapped tile
	tower_preview.global_position = tile_world # Moves preview sprite to snapped tile

func can_place_tower(cell: Vector2i) -> bool: # Called to check if a tower can be placed
	if exclusion_layer.get_cell_source_id(cell) != -1: # Checks if tile is blocked
		return false
	for tower in tower_container.get_children(): # Checks all placed towers
		var tower_cell: Vector2i = exclusion_layer.local_to_map(exclusion_layer.to_local((tower as Node2D).global_position)) # Gets tower tile cell
		if tower_cell == cell: # Checks if a tower already occupies this cell
			return false
	return true

func place_tower(tile_pos: Vector2i) -> void: # Called to make sure a tower is placed correctly
	var tower = selected_tower_scene.instantiate() # Creates a new tower instance
	var __cost: int = 0 # Stores tower cost
	if "cost" in tower: # Checks that the tower has a cost variable
		__cost = int(tower.cost) # Reads cost from tower
	if money < __cost: # Checks if player can afford the tower
		not_enough_money() # Plays not enough money feedback
		tower.queue_free() # Removes unused tower instance
		return
	money -= __cost # Subtracts tower cost from money
	update_hud() # Updates HUD values
	show_money_popup(-__cost, false) # Shows negative money popup
	tower.position = exclusion_layer.map_to_local(tile_pos) # Snaps tower to tile centre
	if "path_node" in tower: # Checks that tower expects a path reference
		tower.path_node = path # Assigns path to tower
	if tower.has_signal("selected"): # Checks if tower emits selected signal
		tower.connect("selected", Callable(self, "_on_tower_selected")) # Connects tower selection logic
	tower_container.add_child(tower) # Adds tower to the map
	placing_tower = false # Exits build mode
	tower_preview.visible = false # Hides tower preview
	if range_indicator: # Checks if a range indicator exists
		range_indicator.queue_free() # Removes range indicator
		range_indicator = null

## === Selection and Panel ===

func _on_tower_selected(tower: Node2D) -> void: # Called to check when a tower is clicked
	if placing_tower: # Checks if the player is currently placing a tower
		return
	if selected_tower != null and is_instance_valid(selected_tower) and selected_tower == tower: # Checks if the same tower is clicked again
		deselect_tower() # Clears tower selection and hides UI
		return
	selected_tower = tower # Stores the newly selected tower
	refresh_tower_panel() # Updates tower panel information
	if tower_panel: # Checks that the tower panel exists
		tower_panel.visible = true # Shows the tower panel
	show_selected_range_indicator() # Draws range indicator for selected tower

func deselect_tower() -> void: # Called to make sure tower selection is cleared
	selected_tower = null # Clears selected tower reference
	if tower_panel: # Checks that the tower panel exists
		tower_panel.visible = false # Hides the tower panel
	clear_selected_range_indicator() # Removes any visible range indicator

func refresh_tower_panel() -> void: # Called to make sure tower panel values stay up to date
	if selected_tower == null or not is_instance_valid(selected_tower): # Checks if there is no valid tower selected
		if tower_panel: # Checks that the tower panel exists
			tower_panel.visible = false # Hides the panel if nothing is selected
		clear_selected_range_indicator() # Removes range indicator
		return
	if tp_title: # Checks that the title label exists
		var name_text := "Tower" # Sets default tower name
		if "TOWER_NAME" in selected_tower: # Checks if tower defines a custom name
			name_text = str(selected_tower.TOWER_NAME) # Reads tower name
		tp_title.text = name_text # Updates title text
	if tp_level: # Checks that the level label exists
		var lvl_text := "Level 1" # Sets default level text
		if "level" in selected_tower: # Checks if tower tracks a level value
			lvl_text = "Level %d" % int(selected_tower.level) # Formats level text
		tp_level.text = lvl_text # Updates level label
	var next_cost := -1 # Stores next upgrade cost
	if selected_tower.has_method("get_upgrade_cost"): # Checks if tower supports upgrades
		next_cost = int(selected_tower.call("get_upgrade_cost")) # Reads upgrade cost
	if tp_cost: # Checks that the cost label exists
		if next_cost == -1: # Checks if tower is max level
			tp_cost.text = "Upgrade: MAX" # Shows max upgrade text
		else:
			tp_cost.text = "Upgrade: £%d" % next_cost # Shows upgrade cost
	if tp_upgrade_btn: # Checks that upgrade button exists
		tp_upgrade_btn.disabled = (next_cost == -1) # Disables button if maxed
	if tp_refund: # Checks that refund label exists
		var refund := 0 # Stores refund value
		if selected_tower.has_method("get_sell_refund"): # Checks if tower supports selling
			refund = int(selected_tower.call("get_sell_refund")) # Reads sell refund value
		tp_refund.text = "Sell refund: £%d" % refund # Updates refund label

## === Range Indicator ===

func show_selected_range_indicator() -> void: # Called to make sure the selected tower range is shown
	clear_selected_range_indicator() # Removes any existing range indicator
	if selected_tower == null or not is_instance_valid(selected_tower): # Checks if no valid tower is selected
		return
	var r: float = 0.0 # Stores raw tower range
	if "tower_range" in selected_tower: # Checks if tower defines a range value
		r = float(selected_tower.tower_range) # Reads gameplay range value
	if r <= 0.0: # Checks that range is valid
		return
	var radius := r # Stores corrected radius value
	var s := (selected_tower as Node2D).global_scale.x # Reads tower scale value
	if s != 0.0: # Checks that scale is not zero
		radius = r / s # Corrects radius to account for scaling
	var ring := make_range_indicator(radius) # Creates circular range indicator
	selected_tower.add_child(ring) # Parents indicator to tower so it follows movement
	range_indicator = ring # Stores reference for later removal

func clear_selected_range_indicator() -> void: # Called to make sure the range indicator is removed
	if range_indicator and is_instance_valid(range_indicator): # Checks if a range indicator exists
		range_indicator.queue_free() # Removes the range indicator
	range_indicator = null # Clears stored reference

func make_range_indicator(radius: float) -> Line2D: # Called to make sure a circular range indicator is created
	var line := Line2D.new() # Creates new Line2D
	line.width = 2.0 # Sets line thickness
	line.texture_mode = Line2D.LINE_TEXTURE_NONE # Disables texture usage
	line.default_color = Color(1, 1, 1, 0.9) # Sets line colour and transparency
	var points: Array[Vector2] = [] # Stores points that form the circle
	var segments := 64 # Sets smoothness of the circle
	for i in range(segments + 1): # Loops through each segment
		var t := TAU * float(i) / float(segments) # Calculates angle for this segment
		points.append(Vector2(cos(t) * radius, sin(t) * radius)) # Adds point to circle
	line.points = points # Applies points to the line
	return line # Returns completed range indicator

## === upgrade and Sell ===

func _on_upgrade_pressed() -> void: # Called to make sure the selected tower is upgraded
	if selected_tower == null or not is_instance_valid(selected_tower): # Checks if no valid tower is selected
		return
	if not selected_tower.has_method("get_upgrade_cost") or not selected_tower.has_method("upgrade"): # Checks that the tower supports upgrading
		return
	var price := int(selected_tower.call("get_upgrade_cost")) # Gets the upgrade price from the tower
	if price == -1 or money < price: # Checks if the tower is max level or unaffordable
		not_enough_money() # Plays poor animation and sound effect
		return
	money -= price # Deducts money for the upgrade
	selected_tower.call("upgrade") # Applies the upgrade to the tower
	update_hud() # Updates money and HUD values
	show_money_popup(-price, false) # Shows negative money popup
	refresh_tower_panel() # Refreshes tower panel values
	show_selected_range_indicator() # Updates range indicator after upgrade

func _on_sell_pressed() -> void: # Called to make sure the selected tower is sold
	if selected_tower == null or not is_instance_valid(selected_tower): # Checks if no valid tower is selected
		return
	var refund := 0 # Stores sell refund amount
	if selected_tower.has_method("get_sell_refund"): # Checks if tower supports selling
		refund = int(selected_tower.call("get_sell_refund")) # Gets refund value from tower
	money += refund # Adds refund money
	update_hud() # Updates HUD values
	show_money_popup(refund, true) # Shows positive money popup
	selected_tower.queue_free() # Removes tower from the scene
	selected_tower = null # Clears selected tower reference
	if tower_panel: # Checks that the tower panel exists
		tower_panel.visible = false # Hides tower panel
	clear_selected_range_indicator() # Removes range indicator

## === HUD Helpers ===

func _is_mouse_over_sidebar() -> bool: # Called to check if the mouse is over the sidebar
	var sb := get_node_or_null("UI/Sidebar") # Gets reference to sidebar
	if sb == null: # Checks if sidebar does not exist
		return false
	var mouse: Vector2 = get_viewport().get_mouse_position() # Gets mouse position in viewport space
	return (sb as Control).get_global_rect().has_point(mouse) # Checks if mouse is inside sidebar area

func _is_mouse_over_panel() -> bool: # Called to check if the mouse is over the tower panel
	if tower_panel == null: # Checks if the panel does not exist
		return false
	if not tower_panel.visible: # Checks if the panel is currently hidden
		return false
	var mouse: Vector2 = get_viewport().get_mouse_position() # Gets mouse position in viewport space
	return (tower_panel as Control).get_global_rect().has_point(mouse) # Checks if mouse is inside panel area

func _on_pause_pressed() -> void: # Called to make sure the game is paused
	get_tree().paused = true # Pauses all game logic
	pause_menu.visible = true # Shows pause menu overlay

func _on_resume_pressed() -> void: # Called to make sure the game resumes
	pause_menu.visible = false # Hides pause menu overlay
	get_tree().paused = false # Unpauses game logic

func _on_pause_settings_pressed() -> void: # Called to open the settings menu from pause
	pause_menu.visible = false # Hides pause menu behind settings
	var existing := get_tree().root.get_node_or_null("SettingsOverlay") # Checks if settings is already open
	if existing != null: # Prevents multiple settings menus
		return
	var scene: PackedScene = load("res://scenes/ui/settings_menu.tscn") # Loads settings scene
	var settings_instance: Control = scene.instantiate() # Creates settings menu instance
	settings_instance.name = "SettingsOverlay" # Sets unique overlay name
	settings_instance.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows settings to work while paused
	get_tree().root.add_child(settings_instance) # Adds settings overlay to the scene

func _on_pause_help_pressed() -> void: # Called to open the help menu from pause
	pause_menu.visible = false # Hides pause menu behind help
	var existing := get_tree().root.get_node_or_null("HelpOverlay") # Checks if help menu already exists
	if existing != null: # Prevents multiple help menus
		return
	var scene: PackedScene = load("res://scenes/ui/help_menu.tscn") # Loads help scene
	var help_instance: Control = scene.instantiate() # Creates help menu instance
	help_instance.name = "HelpOverlay" # Sets unique overlay name
	help_instance.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows help menu while paused
	get_tree().root.add_child(help_instance) # Adds help overlay to the scene

func _on_pause_main_menu_pressed() -> void: # Called to return to the main menu
	get_tree().paused = false # Unpauses the game before leaving the scene
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn") # Loads the main menu scene

func on_t1_button_pressed() -> void: # Called to make sure tower 1 is selected
	selected_tower_scene = t1_scene # Sets which tower scene will be placed
	preview_range = 180.0 # Sets preview range to match tower 1 range
	tower_preview.texture = t1_preview_skin # Displays tower 1 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func on_t2_button_pressed() -> void: # Called to make sure tower 2 is selected
	selected_tower_scene = t2_scene # Sets which tower scene will be placed
	preview_range = 230.0 # Sets preview range to match tower 2 range
	tower_preview.texture = t2_preview_skin # Displays tower 2 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func on_t3_button_pressed() -> void: # Called to make sure tower 3 is selected
	selected_tower_scene = t3_scene # Sets which tower scene will be placed
	preview_range = 190.0 # Sets preview range to match tower 3 range
	tower_preview.texture = t3_preview_skin # Displays tower 3 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func on_t4_button_pressed() -> void: # Called to make sure tower 4 is selected
	selected_tower_scene = t4_scene # Sets which tower scene will be placed
	preview_range = 200.0 # Sets preview range to match tower 4 range
	tower_preview.texture = t4_preview_skin # Displays tower 4 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func on_t5_button_pressed() -> void: # Called to make sure tower 5 is selected
	selected_tower_scene = t5_scene # Sets which tower scene will be placed
	preview_range = 210.0 # Sets preview range to match tower 5 range
	tower_preview.texture = t5_preview_skin # Displays tower 5 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func on_t6_button_pressed() -> void: # Called to make sure tower 6 is selected
	selected_tower_scene = t6_scene # Sets which tower scene will be placed
	preview_range = 230.0 # Sets preview range to match tower 6 range
	tower_preview.texture = t6_preview_skin # Displays tower 6 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func on_t7_button_pressed() -> void: # Called to make sure tower 7 is selected
	selected_tower_scene = t7_scene # Sets which tower scene will be placed
	preview_range = 240.0 # Sets preview range to match tower 7 range
	tower_preview.texture = t7_preview_skin # Displays tower 7 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func on_t8_button_pressed() -> void: # Called to make sure tower 8 is selected
	selected_tower_scene = t8_scene # Sets which tower scene will be placed
	preview_range = 260.0 # Sets preview range to match tower 8 range
	tower_preview.texture = t8_preview_skin # Displays tower 8 preview sprite
	on_tower_button_pressed() # Enters build mode using common logic

func show_money_popup(amount: int, gained: bool) -> void: # Called to make sure a money popup is shown
	if ui_root == null or money_label == null: # Checks that required UI nodes exist
		return
	var popup := Label.new() # Creates a new label for the popup
	var _sign := "+" if gained else "-" # Chooses correct sign based on gain or loss
	popup.text = "%s%d" % [_sign, abs(amount)] # Builds popup text value
	if money_popup_settings != null: # Checks if label settings exist
		popup.label_settings = money_popup_settings # Applies shared font and size
	var color := Color(0.2, 1.0, 0.2) if gained else Color(1.0, 0.2, 0.2) # Picks green or red colour
	popup.modulate = color # Applies colour tint to popup
	popup.z_index = 1000 # Draws popup above most UI elements
	var money_rect := money_label.get_global_rect() # Gets global rect of money label
	var global_pos: Vector2 = money_rect.position + Vector2(money_rect.size.x - 130, money_rect.size.y + 30.0) # Offsets popup under label
	ui_root.add_child(popup) # Adds popup to UI CanvasLayer
	popup.global_position = global_pos # Positions popup under the money label
	var tween := get_tree().create_tween() # Creates animation tween
	tween.tween_property(popup, "position:y", popup.position.y - 40.0, 1.5) # Moves popup upward over time
	tween.parallel().tween_property(popup, "modulate:a", 0.0, 1.5) # Fades popup out over time
	tween.tween_callback(popup.queue_free) # Removes popup after animation finishes

func not_enough_money() -> void: # Called to make sure a warning plays when money is too low
	if poor_anim_player: # Checks if animation player exists
		poor_anim_player.play("poor") # Plays warning animation
	if poor_sfx: # Checks if sound effect exists
		poor_sfx.play() # Plays warning sound effect

## === Game Over ===

func game_over() -> void: # Called to make sure the game ends properly
	if not is_inside_tree(): # Checks that the game scene is still active
		return
	if get_tree().paused: # Checks if the game is already paused
		return
	wave_income_active = false # Stops passive income loop
	get_tree().paused = true # Pauses the game immediately
	var scene: PackedScene = load("res://scenes/ui/game_over.tscn") # Loads game over overlay scene
	var overlay: Control = scene.instantiate() # Creates game over overlay instance
	overlay.name = "GameOverOverlay" # Sets a clear name for the overlay
	overlay.process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows overlay to run while paused
	get_tree().root.add_child(overlay) # Adds overlay on top of everything
