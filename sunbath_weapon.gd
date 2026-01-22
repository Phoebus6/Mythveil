extends Node2D

@export var sunbath_scene: PackedScene = preload("res://Player/Attack/sunbath.tscn")
@export var level = 1
@export var damage = 4
@export var attack_size = 1.0
@export var hit_reset_interval = 1.0

var player: Node2D
var sunbath_instance = null

func init(_player: Node2D):
	player = _player
	spawn_sunbath()

func spawn_sunbath():
	if sunbath_instance == null or not is_instance_valid(sunbath_instance):
		sunbath_instance = sunbath_scene.instantiate()
		sunbath_instance.level = level
		sunbath_instance.player_ref = player
		get_tree().current_scene.call_deferred("add_child", sunbath_instance)

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 2.0,
		GameEnums.Stat.INTERVAL: 0.05,
		GameEnums.Stat.AREA: 0.1
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
			
		GameEnums.Stat.INTERVAL:
			hit_reset_interval = hit_reset_interval * (1.0 - value)
			hit_reset_interval = max(0.1, hit_reset_interval)
			
		GameEnums.Stat.AREA:
			attack_size += value
			
	if is_instance_valid(sunbath_instance):
		sunbath_instance.level += 1
		sunbath_instance.damage = damage
		sunbath_instance.hit_reset_interval = hit_reset_interval
		sunbath_instance.attack_size = attack_size
		sunbath_instance.update_stats()
