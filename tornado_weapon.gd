extends Node2D

@export var tornado_scene: PackedScene = preload("res://Player/Attack/tornado.tscn")
@export var attack_speed := 1.5
@export var base_ammo := 1
@export var level := 1

@onready var attack_timer: Timer = $AttackTimer
@onready var tornado_container: Node2D = $TornadoContainer

var player: Node2D
var ammo := 0

func init(_player: Node2D):
	player = _player
	attack_timer.wait_time = attack_speed
	attack_timer.one_shot = false
	
	if not attack_timer.timeout.is_connected(_on_attack_timer_timeout):
		attack_timer.timeout.connect(_on_attack_timer_timeout)
	
	attack_timer.start()

func _on_attack_timer_timeout():
	ammo += base_ammo
	spawn_tornado()

func spawn_tornado():
	if ammo <= 0 or not is_instance_valid(player):
		return
	
	var tornado_instance = tornado_scene.instantiate()
	tornado_instance.global_position = player.global_position
	tornado_instance.last_movement = player.last_movement
	tornado_instance.level = level
	tornado_container.add_child(tornado_instance)
	ammo -= 1
	
	if ammo > 0:
		await get_tree().create_timer(0.075).timeout
		spawn_tornado()
