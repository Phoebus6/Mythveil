extends Node2D

@export var sunbath_scene: PackedScene = preload("res://Player/Attack/sunbath.tscn")

# Stats Bank
var damage: float = 4.0
var attack_size: float = 1.0
var hit_reset_interval: float = 1.0

var player: Node2D
var sunbath_instance = null

func init(_player: Node2D):
	player = _player
	player.stats_updated.connect(refresh_instance_stats)
	spawn_sunbath()

func spawn_sunbath():
	if sunbath_instance == null or not is_instance_valid(sunbath_instance):
		sunbath_instance = sunbath_scene.instantiate()
		sunbath_instance.player_ref = player
		
		# Apply Initial Stats
		refresh_instance_stats()
		
		get_tree().current_scene.call_deferred("add_child", sunbath_instance)

# --- Helper to Update the Active Instance ---
func refresh_instance_stats():
	if is_instance_valid(sunbath_instance) and is_instance_valid(player):
		# Apply Global Modifiers Here!
		sunbath_instance.damage = damage * (1.0 + player.damage_modifier)
		sunbath_instance.attack_size = attack_size * (1.0 + player.area_modifier)
		
		# Interval (Cooldown Reduction Logic)
		var final_interval = hit_reset_interval * (1.0 - player.cooldown_reduction_modifier)
		sunbath_instance.hit_reset_interval = max(0.1, final_interval)
		
		# Trigger visual/logic update
		sunbath_instance.update_stats()

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 2.0,
		GameEnums.Stat.INTERVAL: 0.05,
		GameEnums.Stat.AREA: 0.1,
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
		GameEnums.Stat.INTERVAL:
			hit_reset_interval = hit_reset_interval * (1.0 - value)
		GameEnums.Stat.AREA:
			attack_size += value
			
	refresh_instance_stats()
