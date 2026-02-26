extends CharacterBody2D

@export var movement_speed := 50.0
@export var hp := 80.0
var max_hp = hp
var damage_modifier: float = 0.0
var cooldown_reduction_modifier: float = 0.0
var area_modifier: float = 0.0
var movement_speed_modifier: float = 0.0 
var duration_modifier: float = 0.0
var attack_count_modifier: float = 0.0 
var summon_count_modifier: float = 0.0 
var global_crit_chance: float = 0.0
var global_crit_damage: float = 0.0
var damage_reduction_modifier: float = 0.0
var gold_modifier: float = 0.0
var temp_damage_reduction = 0.0
var is_statue_active = false
var damage_absorbed = 0.0
var is_wrath_active = false

var gold_collected = 0.0


@export var starting_weapon: PackedScene


@onready var sprite: Sprite2D = $Sprite2D
@onready var walkTimer: Timer = %walkTimer
@onready var experience_manager: Node = $ExperienceManager

var enemy_close: Array = []
var last_movement = Vector2.UP
var weapons: Array = []
var relics: Array = []

# GUI
@onready var gui_layer = $GUILayer
@onready var experience_bar: TextureProgressBar = %ExperienceBar
@onready var label_level: Label = %LabelLevel
var damage_num_scene = preload("res://Utility/damage_number.tscn")

signal health_changed(current, max)
signal exp_collected(amount)
signal player_hit(damage_amount)
signal stats_updated
signal gold_updated(current_gold)

func _ready():
	UpgradeManager.player_ref = self
	
	if Global.selected_god_scene:
		# Instantiate the God Data Node
		var god_instance = Global.selected_god_scene.instantiate()
		
		# Add it as a child so it processes and stays with us
		add_child(god_instance)
		
		# Initialize the God (Pass self so it can change our stats/weapons)
		if god_instance.has_method("init"):
			god_instance.init(self)
		
		print("Loaded God: ", god_instance.name)
		
		
	if starting_weapon:
		add_weapon(starting_weapon)
	
	# Connect experience manager signals
	experience_manager.experience_changed.connect(_on_experience_changed)
	experience_manager.level_up.connect(_on_level_up)
	
	# Initialize UI
	var exp_cap = experience_manager.calculate_experience_cap()
	set_exp_bar(0, exp_cap)
	label_level.text = str("Level ", experience_manager.get_current_level())
	
	health_changed.connect(gui_layer._on_player_health_changed)
	health_changed.emit(hp, max_hp)

func _physics_process(_delta):
	movement()

func movement():
	
	if is_statue_active:
		velocity = Vector2.ZERO # Force stop
		# Optional: Play "Idle" animation to prevent running in place
		return 
		
	var mov = Vector2(
		Input.get_action_strength("input_right") - Input.get_action_strength("input_left"),
		Input.get_action_strength("input_down") - Input.get_action_strength("input_up")
	)
	if mov.x > 0:
		sprite.flip_h = true
	elif mov.x < 0:
		sprite.flip_h = false
	
	if mov != Vector2.ZERO:
		last_movement = mov
		if walkTimer.is_stopped():
			sprite.frame = (sprite.frame + 1) % sprite.hframes
			walkTimer.start()
	
	velocity = mov.normalized() * movement_speed * (1 + movement_speed_modifier)
	move_and_slide()

func add_weapon(weapon_scene: PackedScene):
	var weapon_instance = weapon_scene.instantiate()
	add_child(weapon_instance)
	weapon_instance.init(self)
	weapons.append(weapon_instance)

func add_relic(relic_scene: PackedScene):
	var relic_instance = relic_scene.instantiate()
	add_child(relic_instance)
	relic_instance.init(self)
	relics.append(relic_instance)

func get_random_target() -> Vector2:
	if enemy_close.size() > 0:
		return enemy_close.pick_random().global_position
	return Vector2.UP

func _on_enemy_detection_area_body_entered(body: Node2D) -> void:
	if not enemy_close.has(body):
		enemy_close.append(body)

func _on_enemy_detection_area_body_exited(body: Node2D) -> void:
	if enemy_close.has(body):
		enemy_close.erase(body)

func _on_hurt_box_hurt(damage, _angle, _knockback):
	
	if is_statue_active:
		# ABSORB DAMAGE
		damage_absorbed += damage
		damage_absorbed = min(damage_absorbed, 999.0) # Cap at 999
		# Show "Absorbed!" text or play sound here
		return # Stop here, do not subtract HP
	
	var total_reduction = damage_reduction_modifier + temp_damage_reduction
	total_reduction = min(0.9, total_reduction)
	var final_damage = damage * (1.0 - total_reduction)
	hp -= final_damage
	health_changed.emit(hp, max_hp)
	player_hit.emit(final_damage)
	if hp <= 0:
		player_death()

func _on_grab_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("loot"):
		area.target = self

func _on_collect_area_area_entered(area):
	if area.is_in_group("loot"):
		if area.has_method("collect"):
			var value = area.collect()
			
			# Use groups or class checks to distinguish
			if area.is_in_group("experience"):
				experience_manager.calculate_experience(value)
			elif area.is_in_group("gold"):
				add_gold(value)
			
			area.queue_free()

func _on_experience_changed(current_exp: int, required_exp: int):
	set_exp_bar(current_exp, required_exp)

func _on_level_up(new_level: int):
	label_level.text = str("Level ", new_level)
	print("Player leveled up to level ", new_level, "!")

func set_exp_bar(set_value = 1, set_max_value = 100):
	experience_bar.max_value = set_max_value
	experience_bar.value = set_value

func heal(amount):
	var healed_amount = min(amount, max_hp - hp) # Calculate actual healing done
	if healed_amount <= 0: return # Don't show text if full HP
	
	hp += healed_amount
	health_changed.emit(hp, max_hp)
	
	# --- SPAWN TEXT ---
	if healed_amount >= 1.0:
		var popup = damage_num_scene.instantiate()
		popup.position = global_position + Vector2(0, -30)
		popup.set_values(healed_amount, false, true)
		get_tree().current_scene.call_deferred("add_child", popup)

func apply_global_stat(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE_PERCENTAGE:
			damage_modifier += value
			print("Global Damage Bonus: ", damage_modifier)
			
		GameEnums.Stat.COOLDOWN:
			cooldown_reduction_modifier += value
			
		GameEnums.Stat.AREA:
			area_modifier += value
			
		GameEnums.Stat.SPEED:
			movement_speed_modifier += value
			
		GameEnums.Stat.DURATION:
			duration_modifier += value
			
		GameEnums.Stat.SUMMON_COUNT:
			summon_count_modifier += value
			
		GameEnums.Stat.ATTACK_COUNT:
			attack_count_modifier += value
			
		GameEnums.Stat.CRIT_CHANCE:
			global_crit_chance += value
		
	stats_updated.emit()

func add_gold(amount):
	var final_amount = amount * (1.0 + gold_modifier)
	
	gold_collected += final_amount
	gold_updated.emit(gold_collected)

func player_death():
	get_tree().call_deferred("change_scene_to_file", "res://Title/main_menu.tscn")
