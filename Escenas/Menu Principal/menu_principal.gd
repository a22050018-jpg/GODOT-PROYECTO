extends Control


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/2. Seleccion de personaje/seleccionDePersonaje.tscn")


func _on_button_4_pressed() -> void:
	get_tree().quit()
