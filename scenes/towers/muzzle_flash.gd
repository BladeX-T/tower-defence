extends Node2D # Inherits properties of node: Node2D

func _ready() -> void: # Called to play the muzzle flash animation when spawned
	var anim: AnimationPlayer = $AnimationPlayer # Gets the animation player for this flash
	anim.animation_finished.connect(on_anim_finished) # Connects signal to detect when animation ends
	anim.play("muzzle_flash") # Plays the muzzle flash animation

func on_anim_finished(_name: StringName) -> void: # Called to clean up after the animation finishes
	queue_free() # Removes the muzzle flash from the scene after playing
