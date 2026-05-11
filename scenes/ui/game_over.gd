extends Control # Inherits properties of node: Control


### =================
### === Variables ===
### =================


## === References ===

@onready var start_over_button: TextureButton = $Panel/RetryButton # Reference to restart button
@onready var main_menu_button: TextureButton = $Panel/MenuButton # Reference to main menu button


### =================
### === Functions ===
### =================


## === Setup ===

func _ready() -> void: # Called to make sure the game over screen is set up correctly
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED # Allows this UI to work while the game is paused
	modulate.a = 0.0 # Sets the overlay to fully transparent at the start
	var tween := create_tween() # Creates a tween for fading the overlay in
	tween.tween_property(
		self, # Targets this UI node
		"modulate:a", # Changes the alpha value of the modulate colour
		1.0, # Fades to fully visible
		1.0 # Sets fade duration in seconds
	)
	$GameOverSFX.play() # Plays game over sound effect
	if start_over_button: # Checks if restart button exists
		start_over_button.pressed.connect(_on_start_over_pressed) # Connects restart button
	if main_menu_button: # Checks if main menu button exists
		main_menu_button.pressed.connect(_on_main_menu_pressed) # Connects main menu button

## === Button Callbacks ===

func _on_start_over_pressed() -> void: # Called to make sure the game restarts
	get_tree().paused = false # Unpauses the game before restarting
	get_tree().change_scene_to_file("res://scenes/maps/game.tscn") # Reloads the game scene

func _on_main_menu_pressed() -> void: # Called to make sure the main menu is opened
	get_tree().paused = false # Unpauses the game before leaving
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn") # Loads the main menu scene
