extends CanvasLayer

@onready var damage_p1: Label = $DamageP1
@onready var damage_p2: Label = $DamageP2
@onready var lives_p1: Label = $LivesP1
@onready var lives_p2: Label = $LivesP2


func _ready():
	# Esperar un frame para que los jugadores ya estén instanciados
	await get_tree().process_frame
	_connect_to_players()


func _connect_to_players():
	for player in get_tree().get_nodes_in_group("players"):
		if not player.has_method("take_damage"):
			continue

		var pnum = player.player_number

		# --- señales ---
		player.damage_changed.connect(func(damage):
			set_damage(pnum, damage)
		)

		player.lives_changed.connect(func(lives):
			set_lives(pnum, lives)
		)

		# --- inicializar valores ---
		set_damage(pnum, player.damage_percentage)
		set_lives(pnum, player.lives)


# =============================
# DAÑO
# =============================
func set_damage(player_number: int, damage: int) -> void:
	if player_number == 1:
		damage_p1.text = str(damage) + "%"
	elif player_number == 2:
		damage_p2.text = str(damage) + "%"


# =============================
# VIDAS
# =============================
func set_lives(player_number: int, lives: int) -> void:
	if player_number == 1:
		lives_p1.text = "❤️x " + str(lives)
	elif player_number == 2:
		lives_p2.text = "❤️x " + str(lives)
