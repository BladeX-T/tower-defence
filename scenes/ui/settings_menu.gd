extends Control # Inherits properties of node: Control


### =================
### === Variables ===
### =================


## === References ===

@onready var menu_button: TextureButton = $Panel/MenuButton # Reference to back button
@onready var music_slider: HSlider = $Panel/MusicRow/MusicSlider # Reference to music volume slider
@onready var sfx_slider: HSlider = $Panel/SFXRow/SFXSlider # Reference to SFX volume slider


### =================
### === Functions ===
### =================


## === Setup ===

func _ready() -> void: # Called to set up the settings menu when it opens
	menu_button.pressed.connect(on_menu_pressed) # Connects back button press
	music_slider.value_changed.connect(_on_music_slider_changed) # Connects music slider movement
	sfx_slider.value_changed.connect(_on_sfx_slider_changed) # Connects SFX slider movement
	_sync_sliders_from_buses() # Syncs slider positions with current audio bus volumes

## === Slider Callbacks ===

func _on_music_slider_changed(value: float) -> void: # Called to update music volume when slider changes
	var bus := AudioServer.get_bus_index("Music") # Gets the Music audio bus index
	_set_bus_volume_from_slider(bus, value) # Applies slider value to Music bus volume

func _on_sfx_slider_changed(value: float) -> void: # Called to update SFX volume when slider changes
	var bus := AudioServer.get_bus_index("SFX") # Gets the SFX audio bus index
	_set_bus_volume_from_slider(bus, value) # Applies slider value to SFX bus volume

## === Volume Helpers ===

func _sync_sliders_from_buses() -> void: # Called to align sliders with current audio bus volumes
	var music_bus := AudioServer.get_bus_index("Music") # Gets the Music bus index
	if music_bus >= 0: # Checks if the Music bus exists
		music_slider.value = _get_slider_value_from_bus(music_bus) # Updates music slider position

	var sfx_bus := AudioServer.get_bus_index("SFX") # Gets the SFX bus index
	if sfx_bus >= 0: # Checks if the SFX bus exists
		sfx_slider.value = _get_slider_value_from_bus(sfx_bus) # Updates SFX slider position

func _get_slider_value_from_bus(bus_index: int) -> float: # Called to convert bus volume into slider value
	var muted := AudioServer.is_bus_mute(bus_index) # Checks if the bus is muted
	var db := AudioServer.get_bus_volume_db(bus_index) # Gets current bus volume in decibels
	if muted or db <= -79.0: # Checks if volume is effectively silent
		return 0.0
	var linear := db_to_linear(db) # Converts dB value into linear value
	return clamp(linear * 100.0, 0.0, 100.0) # Converts linear value into 0–100 slider range

func _set_bus_volume_from_slider(bus_index: int, value: float) -> void: # Called to apply slider value to audio bus
	if bus_index < 0: # Checks that the bus exists
		return
	var linear := value / 100.0 # Converts slider value into linear range
	if linear <= 0.0: # Checks if slider is at minimum
		AudioServer.set_bus_mute(bus_index, true) # Mutes the bus
		AudioServer.set_bus_volume_db(bus_index, -80.0) # Sets volume to near silence
	else:
		AudioServer.set_bus_mute(bus_index, false) # Unmutes the bus
		var db := linear_to_db(linear) # Converts linear value back to decibels
		AudioServer.set_bus_volume_db(bus_index, db) # Applies volume to bus

## === Closing ===

func on_menu_pressed() -> void: # Called to close the settings menu
	queue_free() # Removes the settings menu from the scene
	var scene_root: Node = get_tree().current_scene # Gets the current main scene
	if scene_root != null: # Checks that a scene exists
		var pause_menu := scene_root.get_node_or_null("UI/PauseMenu") # Gets pause menu from UI
		if pause_menu != null: # Checks that the pause menu exists
			pause_menu.visible = true # Shows the pause menu again
