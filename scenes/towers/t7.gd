extends Node2D # Inherits properties of node: Node2D


### =================
### === Variables ===
### =================


## === Signals ===

signal selected(tower: Node2D) # Emits when this tower is clicked

## === Constants ===

const TOWER_NAME := "Heli Tower" # Defines tower display name

## === Exports ===

@export var fire_rate: float = 1.0 # Defines how often the tower can shoot
@export var bullet_scene: PackedScene = preload("res://scenes/towers/b1.tscn") # Preloads bullet scene
@export var tower_range: float = 200.0 # Defines tower range
@export var cost: int = 50 # Defines tower placement cost
@export var level: int = 1 # Defines current upgrade level
@export var upgrade_costs: Array[int] = [50, 50] # Defines upgrade costs
@export var sell_refund_rate: float = 0.65 # Defines refund percentage on sell
@export var turret_skin_l1: Texture2D # References level 1–2 turret skin
@export var turret_skin_l3: Texture2D # References level 3 turret skin
@export var muzzle_flash_scene: PackedScene # References muzzle flash scene

## === References ===

@onready var turret = $Turret # References rotating turret sprite
@onready var muzzle1 = $Turret/Muzzle1 # References muzzle marker 1
@onready var click_area: Area2D = $ClickArea # References click detection area
@onready var muzzle2: Marker2D = $Turret/Muzzle2 # References muzzle marker 2
@onready var muzzle3: Marker2D = $Turret/Muzzle3 # References muzzle marker 3
@onready var muzzle4: Marker2D = $Turret/Muzzle4 # References muzzle marker 4
@onready var muzzle5: Marker2D = $Turret/Muzzle5 # References muzzle marker 5
@onready var muzzle6: Marker2D = $Turret/Muzzle6 # References muzzle marker 6

## === Normals ===

var path_node: Node = null # Stores reference to path node
var target_enemy: Node2D = null # Stores current enemy target
var can_shoot: bool = true # Tracks shooting cooldown
var total_invested: int = 0 # Tracks total money invested in this tower


### =================
### === Functions ===
### =================


### === Setup ===

func _ready() -> void: # Called to set up the tower when it spawns
	total_invested = cost # Stores initial investment value
	if click_area: # Checks if click area exists
		click_area.input_pickable = true # Enables mouse input
		click_area.input_event.connect(_on_click_area_input_event) # Connects click detection
	apply_level_stats() # Applies stats for current level

### === Targetting and Movement ===

func _physics_process(_delta: float) -> void: # Called to update targeting and shooting
	update_target() # Updates current target
	if target_enemy and _is_valid_target(target_enemy): # Checks that target is valid
		turret.look_at(target_enemy.global_position) # Rotates turret to face enemy
		if can_shoot: # Checks if cooldown has finished
			shoot() # Fires bullets

func update_target() -> void: # Called to update target in range
	if not path_node: # Checks if path is assigned
		target_enemy = null # Clears target when path is missing
		return
	target_enemy = _get_best_target() # Stores best enemy based on progress

func _get_best_target() -> Node2D: # Called to get frontmost enemy in range
	var best_enemy: Node2D = null # Stores current best enemy
	var best_progress: float = -1.0 # Tracks furthest path progress
	for enemy in path_node.get_children(): # Loops through enemies on this path
		if not _is_valid_target(enemy): # Checks enemy is valid
			continue
		if enemy.progress_ratio > best_progress: # Checks if enemy is further along path
			best_progress = enemy.progress_ratio # Updates furthest progress
			best_enemy = enemy # Stores best enemy
	return best_enemy # Returns best target or null

func _is_valid_target(enemy: Node2D) -> bool: # Called to check if an enemy is targetable
	if enemy == null or not is_instance_valid(enemy): # Checks enemy exists
		return false
	if not enemy.is_inside_tree(): # Checks enemy is in the scene tree
		return false
	if "is_dying" in enemy and enemy.is_dying: # Checks enemy is dying
		return false
	if global_position.distance_to(enemy.global_position) > tower_range: # Checks enemy is within range
		return false
	return true

### === Shooting ===

func shoot() -> void: # Called to shoot enemies
	can_shoot = false # Disables shooting during cooldown
	var map_root: Node2D = get_tree().current_scene.get_node("MapRoot") as Node2D # References map root
	var points: Array[Node2D] = [] # Stores active muzzle points
	if level < 3: # Checks if tower is level 1 or 2
		if muzzle1 and is_instance_valid(muzzle1): # Checks muzzle 1 exists
			points.append(muzzle1) # Uses muzzle 1
		if muzzle5 and is_instance_valid(muzzle5): # Checks muzzle 5 exists
			points.append(muzzle5) # Uses muzzle 5
	else: # Checks if tower is level 3
		if muzzle1 and is_instance_valid(muzzle1): points.append(muzzle1) # Uses muzzle 1
		if muzzle2 and is_instance_valid(muzzle2): points.append(muzzle2) # Uses muzzle 2
		if muzzle3 and is_instance_valid(muzzle3): points.append(muzzle3) # Uses muzzle 3
		if muzzle4 and is_instance_valid(muzzle4): points.append(muzzle4) # Uses muzzle 4
		if muzzle5 and is_instance_valid(muzzle5): points.append(muzzle5) # Uses muzzle 5
		if muzzle6 and is_instance_valid(muzzle6): points.append(muzzle6) # Uses muzzle 6
	for p in points: # Loops through firing points
		var bullet = bullet_scene.instantiate() # Creates bullet instance
		map_root.add_child(bullet) # Adds bullet under map root
		bullet.global_position = p.global_position # Sets bullet position
		bullet.rotation = turret.rotation # Matches turret rotation
		if "target" in bullet: # Checks bullet supports targeting
			bullet.target = target_enemy # Assigns enemy target
		$ShotSFX.play() # Plays firing sound
		if muzzle_flash_scene: # Checks muzzle flash exists
			var flash := muzzle_flash_scene.instantiate() as Node2D # Creates flash instance
			map_root.add_child(flash) # Adds flash under map root
			flash.global_position = p.global_position # Sets flash position
			flash.rotation = turret.rotation # Matches turret rotation
	await get_tree().create_timer(fire_rate).timeout # Waits fire rate delay
	can_shoot = true # Re-enables shooting

### === Input ===

func _on_click_area_input_event(_vp, event: InputEvent, _shape_idx: int) -> void: # Called to detect tower clicks
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: # Checks left click
		emit_signal("selected", self) # Emits selected signal

### === Economics ===

func get_upgrade_cost() -> int: # Called to get next upgrade cost
	var idx := level - 1 # Calculates upgrade index
	if idx >= upgrade_costs.size(): # Checks if max level reached
		return -1
	return int(upgrade_costs[idx]) # Returns upgrade cost

func can_upgrade() -> bool: # Called to check if upgrade is possible
	return get_upgrade_cost() != -1 # Checks upgrade availability

func upgrade() -> void: # Called to upgrade the tower
	var price := get_upgrade_cost() # Gets upgrade price
	if price == -1: # Checks if already maxed
		return
	level += 1 # Increases tower level
	total_invested += price # Tracks money spent
	apply_level_stats() # Applies new stats

func get_sell_refund() -> int: # Called to calculate sell refund
	return int(round(float(total_invested) * sell_refund_rate)) # Calculates refund amount

func apply_level_stats() -> void: # Called to apply level-based stats and visuals
	if level == 1: # Checks if tower is level 1
		pass
	elif level == 2: # Checks if tower is level 2
		tower_range = 280.0 # Increases range
	elif level == 3: # Checks if tower is level 3
		fire_rate = fire_rate * 0.5 # Increases fire speed
		tower_range = 320.0 # Sets maximum range
	if turret != null and is_instance_valid(turret): # Checks turret exists
		if level < 3: # Checks if level is below 3
			if turret_skin_l1:
				turret.texture = turret_skin_l1 # Applies level 1–2 skin
		else:
			if turret_skin_l3:
				turret.texture = turret_skin_l3 # Applies level 3 skin
	if level < 3: # Checks if tower is level 1 or 2
		if muzzle1: muzzle1.visible = true # Shows muzzle 1
		if muzzle2: muzzle2.visible = false # Hides muzzle 2
		if muzzle3: muzzle3.visible = false # Hides muzzle 3
		if muzzle4: muzzle4.visible = false # Hides muzzle 4
		if muzzle5: muzzle5.visible = true # Shows muzzle 5
		if muzzle6: muzzle6.visible = false # Hides muzzle 6
	else: # Checks if tower is level 3
		if muzzle1: muzzle1.visible = true # Shows muzzle 1
		if muzzle2: muzzle2.visible = true # Shows muzzle 2
		if muzzle3: muzzle3.visible = true # Shows muzzle 3
		if muzzle4: muzzle4.visible = true # Shows muzzle 4
		if muzzle5: muzzle5.visible = true # Shows muzzle 5
		if muzzle6: muzzle6.visible = true # Shows muzzle 6
