# SpawnPlayers.gd (attach to Main Node2D)
extends Node2D

@onready var spawn_player1 := $SpawnPlayer1   # Marker2D
@onready var spawn_player2 := $SpawnPlayer2   # Marker2D
@onready var camera := $Camera2D              # Ajusta si tu ruta/nombre es diferente
@onready var hud := $HUD                      # Ruta a tu HUD (CanvasLayer con DamageP1 y DamageP2)

func _ready() -> void:
	# Player 1
	if GameManager.selected_character_player1:
		var p1 = GameManager.selected_character_player1.instantiate()
		p1.global_position = spawn_player1.global_position
		add_child(p1)
		p1.name = "Player1"
		p1.add_to_group("players")
		camera.player1 = p1
		p1.player_number = 1

		# 🔗 conectar señal de daño al HUD
		p1.damage_changed.connect(func(damage):
			hud.set_damage(1, damage)
		)

	# Player 2
	if GameManager.selected_character_player2:
		var p2 = GameManager.selected_character_player2.instantiate()
		p2.global_position = spawn_player2.global_position
		add_child(p2)
		p2.name = "Player2"
		p2.add_to_group("players")
		camera.player2 = p2
		p2.player_number = 2

		# 🔗 conectar señal de daño al HUD
		p2.damage_changed.connect(func(damage):
			hud.set_damage(2, damage)
		)
