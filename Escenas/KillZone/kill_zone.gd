extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("players"):
		print(body.name, " cayó fuera del escenario")
		if body.has_method("lose_life"):
			body.lose_life()
