extends Node2D

@export var javelin_scene: PackedScene = preload("res://Player/Attack/javelin.tscn")
@export var level := 1
@export var javelin_count := 1

var player: Node2D
var active_javelins := []

func init(_player: Node2D):
	player = _player
	spawn_javelins()

func spawn_javelins():
	for javelin in active_javelins:
		if is_instance_valid(javelin):
			javelin.queue_free()
	active_javelins.clear()
	
	for i in range(javelin_count):
		var javelin = javelin_scene.instantiate()
		javelin.level = level
		javelin.player_ref = player
		javelin.orbit_angle = (TAU / javelin_count) * i  # Spread them out
		add_child(javelin)
		active_javelins.append(javelin)
