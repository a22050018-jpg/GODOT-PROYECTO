extends CanvasLayer

func _physics_process(delta):
	if Input.is_action_just_pressed("pausa"):
		get_tree().paused = not get_tree().paused
		$ColorRect.visible = not $ColorRect.visible


func _on_salir_pressed() -> void:
	get_tree().paused = false 
	get_tree().change_scene_to_file("res://Escenas/Menu Principal/MenuPrincipal.tscn")


func _on_volver_a_elegir_pressed() -> void:
	get_tree().paused = false 
	get_tree().change_scene_to_file("res://Escenas/2. Seleccion de personaje/seleccionDePersonaje.tscn") # Replace with function body.





  
