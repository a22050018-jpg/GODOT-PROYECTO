extends Camera2D

# Referencias a los jugadores
# Asegúrate de asignar estos nodos en el editor o en otro script
var player1: Node2D = null
var player2: Node2D = null

# Configuración de la cámara
const MARGIN := 1.2             # Margen adicional alrededor de los jugadores
const MIN_SCALE := 0.5          # Zoom mínimo (más alejado)
const MAX_SCALE := 2.0          # Zoom máximo (más cercano)
const SMOOTHING_SPEED := 5.0    # Velocidad de suavizado del movimiento

# Posición y zoom predeterminados cuando no hay jugadores activos
# **Ajusta estos valores para que la cámara enfoque tu mapa**
const DEFAULT_POSITION := Vector2(243, 114)
const DEFAULT_ZOOM := Vector2(1.0, 1.0)

func _ready():
	# Habilita el suavizado para un movimiento más fluido
	position_smoothing_enabled = true
	position_smoothing_speed = SMOOTHING_SPEED

func _physics_process(delta: float) -> void:
	var active_players: Array = []

	# Revisa si los jugadores existen y no están en estado de "respawning"
	if player1 and not player1.is_respawning:
		active_players.append(player1)
	if player2 and not player2.is_respawning:
		active_players.append(player2)

	# Si no hay jugadores activos, la cámara enfoca el mapa
	if active_players.size() == 0:
		position = DEFAULT_POSITION
		zoom = DEFAULT_ZOOM
		return

	# Si hay jugadores, calcula el área que los contiene
	var min_x = active_players[0].global_position.x
	var max_x = min_x
	var min_y = active_players[0].global_position.y
	var max_y = min_y

	for p in active_players:
		min_x = min(min_x, p.global_position.x)
		max_x = max(max_x, p.global_position.x)
		min_y = min(min_y, p.global_position.y)
		max_y = max(max_y, p.global_position.y)

	var rect_center = Vector2((min_x + max_x) * 0.5, (min_y + max_y) * 0.5)
	var rect_size = Vector2((max_x - min_x) * MARGIN, (max_y - min_y) * MARGIN)

	# Mueve la cámara al centro del área
	position = rect_center

	# Ajusta el zoom dinámicamente
	var screen_size = get_viewport_rect().size
	var zoom_x = screen_size.x / max(rect_size.x, 1.0)
	var zoom_y = screen_size.y / max(rect_size.y, 1.0)

	var target_zoom = clamp(min(zoom_x, zoom_y), MIN_SCALE, MAX_SCALE)
	zoom = Vector2(target_zoom, target_zoom)
