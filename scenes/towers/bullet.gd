extends Area2D # Inherits properties of node: Area2D


### =================
### === Variables ===
### =================


## === Exports ===

@export var speed: float = 200.0 # Controls how fast the bullet moves
@export var damage: int = 10 # Controls how much damage the bullet deals
@export var target: Node2D # Stores the enemy this bullet is currently targeting

## === Normals ===

var has_hit: bool = false # Tracks whether this bullet has already dealt damage
var last_target_progress: float = 1.0 # Stores the path progress of the previous target


### =================
### === Functions ===
### =================

## === Setup ===

func _ready() -> void: # Called to make sure the bullet remembers its starting target progress
	if target != null and is_instance_valid(target) and "progress_ratio" in target: # Checks that the starting target exists and has progress data
		last_target_progress = target.progress_ratio # Stores the initial target's progress on the path
	else:
		last_target_progress = 1.0 # Sets progress to the end of the path if no valid target exists

### === Helpers ===

func _enemy_is_dying(enemy: Node) -> bool: # Called to check if an enemy is currently dying
	if enemy == null or not is_instance_valid(enemy): # Checks if the enemy reference is invalid
		return false
	if "is_dying" in enemy and enemy.is_dying: # Checks if the enemy itself is marked as dying
		return true
	for child in enemy.get_children(): # Loops through child nodes of the enemy
		if "is_dying" in child and child.is_dying: # Checks if any child node is marked as dying
			return true
	var parent := enemy.get_parent() # Gets the parent node as a fallback check
	if parent and is_instance_valid(parent) and "is_dying" in parent and parent.is_dying: # Checks if the parent is marked as dying
		return true
	return false

func _apply_hit(enemy: Node2D) -> void: # Called to apply damage and remove the bullet
	if has_hit: # Checks if this bullet has already hit an enemy
		return
	if enemy == null or not is_instance_valid(enemy): # Checks if the enemy reference is invalid
		queue_free() # Removes the bullet from the scene
		return
	if _enemy_is_dying(enemy): # Checks if the enemy is already dying
		queue_free() # Removes the bullet without applying damage
		return
	has_hit = true # Marks the bullet as having hit something
	if enemy.has_method("take_damage"): # Checks that the enemy can take damage
		enemy.take_damage(damage) # Applies damage to the enemy
	queue_free() # Removes the bullet after hitting

func get_new_target() -> Node2D: # Called to find the enemy directly behind the previous target
	var enemy_list = get_tree().get_nodes_in_group("enemies") # Gets all enemies currently in the scene
	if enemy_list.is_empty(): # Checks if there are no enemies left
		return null
	var best_enemy: Node2D = null # Stores the best enemy found
	var best_progress := -1.0 # Stores the highest progress behind the previous target
	for enemy in enemy_list: # Loops through all enemies
		if not is_instance_valid(enemy): # Checks if the enemy reference is invalid
			continue
		if _enemy_is_dying(enemy): # Checks if the enemy is currently dying
			continue
		if not ("progress_ratio" in enemy): # Checks that the enemy has path progress data
			continue
		var p: float = enemy.progress_ratio # Stores the enemy's progress along the path
		if p < last_target_progress and p > best_progress: # Checks if the enemy is behind the last target but closest to it
			best_progress = p # Updates the best progress found
			best_enemy = enemy # Updates the best enemy found
	return best_enemy

### === Movement and Targeting ===

func _physics_process(delta: float) -> void: # Called to move the bullet and manage retargeting
	if target == null \
	or not is_instance_valid(target) \
	or not target.is_inside_tree(): # Checks if the current target has despawned
		target = get_new_target() # Updates the target to the enemy behind the previous one
		if target == null: # Checks if no valid enemy was found
			queue_free() # Removes the bullet from the scene
			return
	else:
		if "progress_ratio" in target: # Checks that the target has progress data
			last_target_progress = target.progress_ratio # Updates the stored target progress
	var to_target: Vector2 = target.global_position - global_position # Gets the vector from the bullet to the target
	var distance := to_target.length() # Calculates the distance to the target
	if distance <= speed * delta: # Checks if the bullet would overshoot the target this frame
		_apply_hit(target) # Applies the hit immediately
		return
	var dir: Vector2 = to_target.normalized() # Normalises the direction towards the target
	global_position += dir * speed * delta # Moves the bullet towards the target
	rotation = dir.angle() # Rotates the bullet to face its movement direction

### === Collisions ===

func _on_body_entered(body: Node) -> void: # Called to handle bullet collision with another body
	if has_hit: # Checks if the bullet has already hit something
		return
	var enemy_parent := body.get_parent() # Gets the parent node of the collided body
	var enemy := enemy_parent if enemy_parent and enemy_parent.is_in_group("enemies") else body # Determines the correct enemy node
	if enemy and enemy.is_in_group("enemies"): # Checks that the collision was with an enemy
		if enemy != target: # Checks that the enemy is the bullet's target
			return
		_apply_hit(enemy) # Applies damage and removes the bullet
