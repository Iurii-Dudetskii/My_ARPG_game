extends Control

func _ready():
	pass

func _process(_delta):
	pass

func _on_play_pressed():
	var music_player = get_node("main_manu_music2")
	if music_player and music_player.is_playing():
		music_player.stop()
	get_tree().change_scene_to_file("res://scens/locations/lacation_1.tscn")

func _on_exit_pressed():
	get_tree().quit()
