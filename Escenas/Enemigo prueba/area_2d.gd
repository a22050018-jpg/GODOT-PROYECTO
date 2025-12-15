extends Area2D

@export var damage_amount: int = 10
@export var knockback_force: float = 200.0

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body):
	# Solo aplica si el nodo tiene los métodos necesarios
	if body.has_method("take_damage") and body.has_method("apply_knockback"):
		var direction = (body.global_position - global_position).normalized()
		body.take_damage(damage_amount)
		body.apply_knockback(direction, knockback_force)
