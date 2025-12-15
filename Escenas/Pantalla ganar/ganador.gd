extends Control

@onready var label := $Label

func _ready():
	label.text = "¡GANA EL JUGADOR " + str(GameManager.winner_player) + "!"

	


func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://Escenas/2. Seleccion de personaje/seleccionDePersonaje.tscn"
	)
