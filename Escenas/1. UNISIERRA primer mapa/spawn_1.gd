extends Marker2D  # antes era Node2D

@export var player_scene: PackedScene  # arrastra tu escena de jugador aquí
@onready var camera = get_node("res://Escenas/1. UNISIERRA primer mapa/camera_2d.gd") # ruta a la camara

func spawn_player():
	if not player_scene:
		return

	# Instanciar jugador
	var player = player_scene.instantiate()
	player.global_position = global_position  # Marker2D define la posición
	get_tree().current_scene.add_child(player)

	# Registrar jugador en la cámara
	if camera:
		camera.register_player(player)
