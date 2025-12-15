extends Control

var chosen_character_player1 := ""
var chosen_character_player2 := ""
var current_player := 1

# Lista de personajes para seleccion aleatoria
var available_characters := [
	"TRECH",
	"caballero",
	"samurai"
]

func _ready():
	_update_label()

	# Iterar todos los botones del GridContainer
	for button in $GridContainer.get_children():
		if button is TextureButton:
			button.connect("pressed", Callable(self, "_on_character_pressed").bind(button.name))
			button.connect("mouse_entered", Callable(self, "_on_character_hovered").bind(button.name))
			button.connect("mouse_exited", Callable(self, "_on_character_hover_exited"))

# -----------------------------
# CLICK EN PERSONAJE
# -----------------------------
func _on_character_pressed(character_name: String):
	var final_character := character_name

	# Si se presiona Aleatorio → elegir uno al azar
	if character_name == "Aleatorio":
		final_character = available_characters.pick_random()
		print("Personaje aleatorio elegido:", final_character)

	if current_player == 1:
		chosen_character_player1 = final_character
	elif current_player == 2:
		chosen_character_player2 = final_character

	_update_label()

# -----------------------------
# HOVER
# -----------------------------
func _on_character_hovered(character_name: String):
	if character_name == "Aleatorio":
		$LabelPreview.text = "Personaje aleatorio"
	else:
		$LabelPreview.text = character_name

func _on_character_hover_exited():
	_update_label()

# -----------------------------
# CONFIRMAR
# -----------------------------
func _on_confirmar_pressed():
	if current_player == 1:
		if chosen_character_player1 != "":
			current_player = 2
			_update_label()
		else:
			print("Selecciona un personaje para el Jugador 1")

	elif current_player == 2:
		if chosen_character_player2 != "":
			GameManager.selected_character_player1 = load(
				"res://Escenas/1.1 personajes/%s.tscn" % chosen_character_player1
			)
			GameManager.selected_character_player2 = load(
				"res://Escenas/1.1 personajes/%s.tscn" % chosen_character_player2
			)

			get_tree().change_scene_to_file(
				"res://Escenas/3. Seleccion de mapa/seleccionDeMapa.tscn"
			)
		else:
			print("Selecciona un personaje para el Jugador 2")

# -----------------------------
# LABEL
# -----------------------------
func _update_label():
	if current_player == 1:
		if chosen_character_player1 != "":
			$LabelPreview.text = "Jugador 1: " + chosen_character_player1
		else:
			$LabelPreview.text = "Jugador 1: selecciona tu personaje"
	else:
		if chosen_character_player2 != "":
			$LabelPreview.text = "Jugador 2: " + chosen_character_player2
		else:
			$LabelPreview.text = "Jugador 2: selecciona tu personaje"

# -----------------------------
# REGRESAR
# -----------------------------
func _on_regresar_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://Escenas/Menu Principal/MenuPrincipal.tscn"
	)
