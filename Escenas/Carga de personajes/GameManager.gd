# GameManager.gd
extends Node

# Personajes seleccionados
var selected_character_player1: PackedScene = null
var selected_character_player2: PackedScene = null

# Mapa seleccionado
var selected_stage: String = ""

var winner_player: int = 0
