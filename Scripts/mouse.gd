extends CharacterBody2D

@export var is_in_right_place := false
@export var start_position := Vector2(112, 240)
@onready var camera = $"../Camera2D"
@onready var player = $"../Player"

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	global_position = start_position
	var viewport_position = get_viewport().get_canvas_transform() * global_position
	Input.warp_mouse(viewport_position)


func _process(_delta: float) -> void:
	print(MouseDirection.mouse_direction_vector)
	var target_position = get_global_mouse_position() + Vector2(-16, 0)
	var movement = target_position - global_position
	if movement.length() <= 0.001:
		return
	var query = PhysicsRayQueryParameters2D.create(
		global_position,
		target_position
	)
	query.collision_mask = 2
	query.exclude = [self]
	var result = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		global_position = target_position
	else:
		var collision_position = result.position
		var direction = movement.normalized()
		var safe_position = collision_position - direction * 2.0
		global_position = safe_position
	move_and_slide()
func _on_mouse_position_check_body_entered(body: Node2D) -> void:
	if body.name == "Mouse":
		is_in_right_place = true
func _on_mouse_position_check_body_exited(body: Node2D) -> void:
	if body.name == "Mouse":
		is_in_right_place = false
