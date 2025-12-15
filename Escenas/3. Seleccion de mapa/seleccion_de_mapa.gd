extends Control

var chosen_stage: String = ""

# Lista de mapas disponibles (sin extensión)
var available_stages := [
	"escenarioCompletoSalon",
	"escenarioCompletoMapa"
]

func _ready():
	_connect_buttons(self)

func _connect_buttons(node):
	for child in node.get_children():
		if child is TextureButton:
			child.connect("pressed", Callable(self, "_on_stage_pressed").bind(child.name))
		_connect_buttons(child) # Recursivo

func _on_stage_pressed(stage_name: String):
	# Si se elige escenarioRandom, elegir uno al azar
	if stage_name == "escenarioRandom":
		chosen_stage = available_stages[randi() % available_stages.size()]
		print("Mapa random elegido automáticamente:", chosen_stage)
	else:
		chosen_stage = stage_name

	# Cargar el mapa inmediatamente
	_load_stage(chosen_stage)


func _load_stage(stage_name: String):
	if stage_name == "":
		push_warning("No se seleccionó ningún mapa")
		return

	GameManager.selected_stage = stage_name
	var path = "res://Escenas/1. UNISIERRA primer mapa/%s.tscn" % stage_name
	var err = get_tree().change_scene_to_file(path)

	if err != OK:
		push_error("No se pudo cargar el mapa en: " + path)


func _on_regresar_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/2. Seleccion de personaje/seleccionDePersonaje.tscn")
