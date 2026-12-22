extends Node

@export var mouse_direction_vector: Vector2

func _process(delta: float) -> void:
	var prev_mouse_direction = get_viewport().get_mouse_position()
	await get_tree().create_timer(0.01).timeout
	var direction = prev_mouse_direction.direction_to(get_viewport().get_mouse_position())
	mouse_direction_vector = direction
