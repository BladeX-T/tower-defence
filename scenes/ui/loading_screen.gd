extends Control # Inherits properties of node: Control

func _ready() -> void: # Called to make sure the loading screen starts correctly
	$AnimationPlayer.play("load_and_fade") # Plays the loading and fade animation

func _on_animation_finished(anim_name: String) -> void: # Called to check when the loading animation finishes
	if anim_name == "load_and_fade": # Checks that the finished animation is the correct one
		get_tree().change_scene_to_file("res://scenes/maps/game.tscn") # Loads the main game scene
