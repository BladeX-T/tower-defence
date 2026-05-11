extends Node2D # Inherits properties of node: Node2D


### =================
### === Variables ===
### =================


## === Signals ===

signal selected(tower: Node2D) # Emits when this tower is clicked

## === Constants ===

const TOWER_NAME := "Quad Tower" # Defines tower display name

## === Exports ===

@export var fire_rate: float = 1.0 # Defines how often the tower can shoot
@export var bullet_scene: PackedScene = preload("res://scenes/towers/b1.tscn") # Preloads bullet scene
@export var tower_range: float = 200.0 # Defines tower range
@export var cost: int = 50 # Defines tower placement cost
@export var level: int = 1 # Defines current upgrade level
@export var upgrade_costs: Array[int] = [50, 50] # Defines upgrade costs for each level
@export var sell_refund_rate: float = 0.65 # Defines refund percentage on sell
@export var turret_skin_l1: Texture2D # References level 1–2 turret skin
@export var turret_skin_l3: Texture2D # References level 3 turret skin
@export var muzzle_flash_scene: PackedScene # References muzzle flash scene

## === References ===

@onready var turret = $Turret # References rotating turret sprite
@onready var muzzle1 = $Turret/Muzzle1 # References outer left muzzle
@onready var click_area: Area2D = $ClickArea # References click detection area
@onready var muzzle2: Marker2D = $Turret/Muzzle2 # References inner left muzzle
@onready var muzzle3: Marker2D = $Turret/Muzzle3 # References inner right muzzle
@onready var muzzle4: Marker2D = $Turret/Muzzle4 # References outer right muzzle

## === Normals ===

var path_node: Node = null # Stores reference to path node
var target_enemy: Node2D = null # Stores current enemy target
var can_shoot: bool = true # Tracks shooting cooldown
var total_invested: int = 0 # Tracks total money spent on this tower


### =================
### === Functions ===
### =================


### === Setup ===

func _ready() -> void: # Called to set up the tower when it spawns
	total_invested = cost # Stores initial investment value
	if click_area: # Checks if click area exists
		click_area.input_pickable = true # Enables mouse input on click area
		click_area.input_event.connect(_on_click_area_input_event) # Connects click detection
	apply_level_stats() # Applies stats for current level

### === Targeting and Movement ===

func _physics_process(_delta: float) -> void: # Called to update targeting and shooting
	update_target() # Updates current target
	if target_enemy and _is_valid_target(target_enemy): # Checks that target is valid
		turret.look_at(target_enemy.global_position) # Rotates turret to face enemy
		if can_shoot: # Checks if cooldown has finished
			shoot() # Fires bullets

func update_target() -> void: # Called to update the best enemy target
	if not path_node: # Checks if path has been assigned
		target_enemy = null # Clears target when path is missing
		return
	target_enemy = _get_best_target() # Stores best enemy in range

func _get_best_target() -> Node2D: # Called to get the frontmost enemy in range
	var best_enemy: Node2D = null # Stores current best enemy
	var best_progress: float = -1.0 # Tracks furthest progress on path
	for enemy in path_node.get_children(): # Loops through enemies on this path
		if not _is_valid_target(enemy): # Checks enemy is valid
			continue
		if enemy.progress_ratio > best_progress: # Checks if enemy is further along path
			best_progress = enemy.progress_ratio # Updates furthest progress
			best_enemy = enemy # Stores best candidate
	return best_enemy # Returns best target or null

func _is_valid_target(enemy: Node2D) -> bool: # Called to check if an enemy can be targeted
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

func shoot() -> void: # Called to shoot bullets at the target
	can_shoot = false # Disables shooting during cooldown
	var map_root: Node2D = get_tree().current_scene.get_node("MapRoot") as Node2D # References map root
	var points: Array[Node2D] = [] # Stores active muzzle points
	if level < 3: # Checks if tower is level 1 or 2
		if muzzle2 and is_instance_valid(muzzle2): # Checks inner left muzzle exists
			points.append(muzzle2) # Uses inner left muzzle
		if muzzle3 and is_instance_valid(muzzle3): # Checks inner right muzzle exists
			points.append(muzzle3) # Uses inner right muzzle
	else: # Checks if tower is level 3
		if muzzle1 and is_instance_valid(muzzle1): # Checks outer left muzzle exists
			points.append(muzzle1) # Uses outer left muzzle
		if muzzle2 and is_instance_valid(muzzle2): # Checks inner left muzzle exists
			points.append(muzzle2) # Uses inner left muzzle
		if muzzle3 and is_instance_valid(muzzle3): # Checks inner right muzzle exists
			points.append(muzzle3) # Uses inner right muzzle
		if muzzle4 and is_instance_valid(muzzle4): # Checks outer right muzzle exists
			points.append(muzzle4) # Uses outer right muzzle
	for p in points: # Loops through each firing point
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

func get_upgrade_cost() -> int: # Called to get the next upgrade cost
	var idx := level - 1 # Calculates upgrade index
	if idx >= upgrade_costs.size(): # Checks if max level reached
		return -1
	return int(upgrade_costs[idx]) # Returns upgrade cost

func can_upgrade() -> bool: # Called to check if tower can upgrade
	return get_upgrade_cost() != -1 # Checks upgrade availability

func upgrade() -> void: # Called to upgrade the tower
	var price := get_upgrade_cost() # Gets upgrade price
	if price == -1: # Checks if already maxed
		return
	level += 1 # Increases tower level
	total_invested += price # Tracks money spent
	apply_level_stats() # Applies new level stats

func get_sell_refund() -> int: # Called to calculate sell refund
	return int(round(float(total_invested) * sell_refund_rate)) # Calculates refund amount

func apply_level_stats() -> void: # Called to apply stats, skins, and muzzle visibility
	if level == 1:
		pass
	elif level == 2:
		tower_range = 230.0 # Increases tower range
	elif level == 3:
		tower_range = 260.0 # Further increases tower range
	if turret != null and is_instance_valid(turret): # Checks turret exists
		if level < 3: # Checks if level is below 3
			if turret_skin_l1:
				turret.texture = turret_skin_l1 # Applies level 1–2 skin
		else:
			if turret_skin_l3:
				turret.texture = turret_skin_l3 # Applies level 3 skin
	if level < 3: # Checks if tower is level 1 or 2
		if muzzle1: muzzle1.visible = false # Hides outer left muzzle
		if muzzle4: muzzle4.visible = false # Hides outer right muzzle
		if muzzle2: muzzle2.visible = true  # Shows inner left muzzle
		if muzzle3: muzzle3.visible = true  # Shows inner right muzzle
	else: # Checks if tower is level 3
		if muzzle1: muzzle1.visible = true # Shows outer left muzzle
		if muzzle4: muzzle4.visible = true # Shows outer right muzzle
		if muzzle2: muzzle2.visible = true # Shows inner left muzzle
		if muzzle3: muzzle3.visible = true # Shows inner right muzzle
