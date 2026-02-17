extends Control

var god_ares = preload("res://Gods/ares_data.tscn")
var god_zeus = preload("res://Gods/zeus_data.tscn")
"""var god_hera = preload("res://Gods/hera_data.tscn")
var god_demeter = preload("res://Gods/demeter_data.tscn")
var god_artemis = preload("res://Gods/artemis_data.tscn")
var god_hades = preload("res://Gods/hades_data.tscn")
var god_athena = preload("res://Gods/athena_data.tscn")
var god_helios = preload("res://Gods/helios_data.tscn")"""




func _on_ares_pressed() -> void:
	start_game(god_ares)


func _on_zeus_pressed() -> void:
	start_game(god_zeus)


"""func _on_hera_pressed() -> void:
	start_game(god_hera)


func _on_demeter_pressed() -> void:
	start_game(god_demeter)


func _on_artemis_pressed() -> void:
	start_game(god_artemis)


func _on_hades_pressed() -> void:
	start_game(god_hades)


func _on_athena_pressed() -> void:
	start_game(god_athena)


func _on_helios_pressed() -> void:
	start_game(god_helios)"""


func start_game(god_scene):
	Global.selected_god_scene = god_scene
	get_tree().change_scene_to_file("res://World/world.tscn")
