extends CanvasLayer

@onready var damage_label = $DamageL  # Asegúrate de nombrar el Label así

func _on_player_damage_changed(percentage):
	damage_label.text = str(percentage) + "%"
