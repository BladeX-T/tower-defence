extends PathFollow2D # Inherits properties of node: PathFollow2D


### =================
### === Variables ===
### =================


## === Signals ===

signal died(reward: int) # Sends a money reward when the enemy dies
signal escaped(damage: int) # Sends life damage when the enemy reaches the end of the path

## === Exports ===

@export var speed: float = 100.0 # Controls how fast the enemy moves along the path
@export var health: int = 10 # Stores the enemy's maximum health
@export var damage: int = 1 # Controls how much life damage the enemy deals on escape

## === Normals ===

var current_health: int = 0 # Stores the enemy's current health during gameplay
var is_dying: bool = false # Tracks whether the enemy has already started dying


### =================
### === Functions ===
### =================


## === Setup ===

func _ready() -> void: # Called to set up the enemy when it is spawned
	$Poof.visible = false # Hides the poof effect when the enemy first spawns
	current_health = health # Sets the runtime health to the base health value
	loop = false # Disables looping so the enemy only travels the path once

### === Movement ===

func _physics_process(delta: float) -> void: # Called to move the enemy along the path
	progress += speed * delta # Moves the enemy forward along the path
	if progress_ratio >= 1.0: # Checks if the enemy has reached the end of the path
		emit_signal("escaped", damage) # Sends life damage to the game
		queue_free() # Removes the enemy from the scene

### === Damage and Death ===

func take_damage(amount: int) -> void: # Called to apply damage to the enemy
	if is_dying: # Checks if the enemy is already dying
		return
	current_health -= amount # Reduces the enemy's current health
	if current_health <= 0: # Checks if the enemy has no health left
		death() # Starts the death sequence

func death() -> void: # Called to handle the enemy's death sequence
	if is_dying: # Checks that the death sequence has not already started
		return
	is_dying = true # Marks the enemy as dying so it cannot be targeted
	remove_from_group("enemies") # Removes the enemy from the enemies group
	$AnimationPlayer.play("death") # Plays the death animation
	await $AnimationPlayer.animation_finished # Waits for the animation to finish
	emit_signal("died", health) # Sends a reward based on the enemy's max health
	queue_free() # Removes the enemy from the scene
