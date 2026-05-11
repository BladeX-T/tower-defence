extends Control # Inherits properties of node: Control


### =================
### === Variables ===
### =================


## === References ===

@onready var menu_button = $Panel/MenuButton # Reference to back button


### =================
### === Functions ===
### =================


### === Setup ===

func _ready() -> void: # Called to make sure the help menu is set up correctly
	menu_button.pressed.connect(on_menu_pressed) # Connects the back button to close the menu


### === Closing ===

func on_menu_pressed() -> void: # Called to make sure the help menu is closed
	queue_free() # Removes the help menu from the scene
	var scene_root: Node = get_tree().current_scene # Gets the current main scene
	if scene_root != null: # Checks that a main scene exists
		var pause_menu := scene_root.get_node_or_null("UI/PauseMenu") # Finds the pause menu in the UI
		if pause_menu != null: # Checks that the pause menu exists
			pause_menu.visible = true # Shows the pause menu again
