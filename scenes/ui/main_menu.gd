extends Control # Inherits properties of node: Control


### =================
### === Variables ===
### =================


## === Constants ===

const GAME_SCENE = preload("res://scenes/maps/game.tscn") # Preloads the main game scene
const SETTINGS_SCENE = preload("res://scenes/ui/settings_menu.tscn") # Preloads the settings menu scene
const HELP_SCENE = preload("res://scenes/ui/help_menu.tscn") # Preloads the help menu scene

## === References ===

@onready var play_button = $MarginContainer/VBoxContainer/PlayButton # Reference to the play button
@onready var settings_button = $MarginContainer/VBoxContainer/SettingsButton # Reference to the settings button
@onready var help_button = $MarginContainer/VBoxContainer/HelpButton # Reference to the help button
@onready var quit_button = $MarginContainer/VBoxContainer/QuitButton # Reference to the quit button
@onready var music_player: AudioStreamPlayer = $MusicPlayer # Reference to the menu background music player
@onready var fade_rect: ColorRect = $FadeRect # Reference to the full-screen fade overlay

### =================
### === Functions ===
### =================


## === Setup ===

func _ready(): # Called to make sure the main menu is set up correctly
	get_tree().paused = false # Ensures the game is not paused while on the main menu
	play_button.pressed.connect(on_play_pressed) # Connects play button to start game
	settings_button.pressed.connect(on_settings_pressed) # Connects settings button to open settings menu
	help_button.pressed.connect(on_help_pressed) # Connects help button to open help menu
	quit_button.pressed.connect(on_quit_pressed) # Connects quit button to close the game

## === Button Presses ===

func on_play_pressed() -> void: # Called to start the game when play is pressed
	await start_transition() # Waits for screen and music fade to finish
	get_tree().change_scene_to_file("res://scenes/ui/loading_screen.tscn") # Changes to loading screen

func on_settings_pressed() -> void: # Called to open the settings menu
	var settings_menu = SETTINGS_SCENE.instantiate() # Creates a settings menu instance
	add_child(settings_menu) # Adds settings menu on top of main menu

func on_help_pressed(): # Called to open the help menu
	var help_menu = HELP_SCENE.instantiate() # Creates a help menu instance
	add_child(help_menu) # Adds help menu on top of main menu

func on_quit_pressed(): # Called to close the game
	get_tree().quit() # Exits the application

func start_transition() -> void: # Called to fade screen and music before starting game
	var tween := create_tween() # Creates a tween for transition animations
	if fade_rect != null and is_instance_valid(fade_rect): # Checks that the fade overlay exists
		fade_rect.visible = true # Makes sure fade overlay is visible
		fade_rect.color.a = 0.0 # Sets fade overlay to fully transparent
		tween.parallel().tween_property(
			fade_rect,
			"color:a", # Animates the alpha channel of the fade overlay
			1.0, # Fades to fully opaque
			2.0 # Takes two seconds
		)
	if music_player != null and is_instance_valid(music_player): # Checks that music player exists
		tween.parallel().tween_property(
			music_player,
			"volume_db", # Animates music volume
			-80.0, # Fades music to silence
			2.0 # Matches the screen fade duration
		)
	await tween.finished # Waits until both fade animations finish
	if music_player != null and is_instance_valid(music_player): # Checks music player still exists
		music_player.stop() # Fully stops the background music
