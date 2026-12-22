extends Node2D

@onready var player = $Player
@onready var mouse_anchor = $Mouse
@onready var string = $rope
@onready var pause_menu =$"Pause Menu"
var mouse_center_pos
@export var ROPE_POINTS = Autoload.segment_count
@export var MAX_ROPE_SAG = 100.0
@export var SAG_MULTIPLIER = 0.6
@export var ROPE_GRAVITY = 980.0
@export var ROPE_DAMPING = 2.0
@export var ROPE_ITERATIONS = 12
@export var ROPE_SUBSTEPS = 3
var rope_positions = []
var rope_previous_positions = []
var rope_velocities = []
var rope_fully_stretched = false
var segment_length = 0.0
var previous_string_length = 0.0
@onready var animation = $AnimationPlayer
var rope_initialized = false
var target_mouse_position
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	string.clear_points()
	for i in range(ROPE_POINTS):
		string.add_point(Vector2.ZERO)
		rope_positions.append(Vector2.ZERO)
		rope_previous_positions.append(Vector2.ZERO)
		rope_velocities.append(Vector2.ZERO)
	string.width = 2
	previous_string_length = player.string_length
	segment_length = player.string_length / float(ROPE_POINTS - 1)
func _process(delta):
	target_mouse_position = get_global_mouse_position() + Vector2(-16, -16)
	mouse_center_pos = mouse_anchor.global_position + Vector2(0, 16)
	update_mouse_pos()
	mouse_center_pos = mouse_anchor.global_position + Vector2(0, 16)
	update_rope(delta)
	animation.play("default")
	
	
func initialize_rope():
	var start_position = player.global_position
	var end_position = mouse_center_pos
	for i in range(ROPE_POINTS):
		var t = float(i) / float(ROPE_POINTS - 1)
		var position = start_position.lerp(end_position, t)
		rope_positions[i] = position
		rope_previous_positions[i] = position
		rope_velocities[i] = Vector2.ZERO
	rope_initialized = true
	
func update_mouse_pos():
	var current_mouse_center = mouse_anchor.global_position + Vector2(0, 16)
	rope_fully_stretched = (player.global_position.distance_to(current_mouse_center)>= player.string_length - 1.0)
	if not rope_fully_stretched:
		mouse_anchor.global_position = target_mouse_position
		return
	var mouse_movement = target_mouse_position - mouse_anchor.global_position
	for i in range(player.get_slide_collision_count()):
		var collision = player.get_slide_collision(i)
		var normal = collision.get_normal()
		var into_wall = mouse_movement.dot(-normal)
		if into_wall > 0.0:
			mouse_movement += normal * into_wall
	mouse_anchor.global_position += mouse_movement

func update_rope(delta):
	if ROPE_POINTS < 2:
		return
	if not rope_initialized:
		initialize_rope()

	if player.string_length != previous_string_length:
		update_string_length()
	var substep_delta = delta / float(ROPE_SUBSTEPS)
	for substep in range(ROPE_SUBSTEPS):
		simulate_rope(substep_delta)
	for i in range(ROPE_POINTS):
		string.set_point_position(i, rope_positions[i])

func update_string_length():
	var old_segment_length = segment_length
	segment_length = player.string_length / float(ROPE_POINTS - 1)
	previous_string_length = player.string_length
	if old_segment_length <= 0.001:
		return
	var scale = segment_length / old_segment_length
	
	for i in range(1, ROPE_POINTS - 1):
		var direction_from_player = rope_positions[i] - player.global_position
		rope_positions[i] = player.global_position + direction_from_player * scale
		var previous_direction = rope_previous_positions[i] - player.global_position
		rope_previous_positions[i] = player.global_position + previous_direction * scale
		rope_velocities[i] = Vector2.ZERO

func simulate_rope(delta):
	rope_positions[0] = player.global_position
	rope_positions[ROPE_POINTS - 1] = mouse_center_pos
	for i in range(1, ROPE_POINTS - 1):
		var current_position = rope_positions[i]
		var previous_position = rope_previous_positions[i]
		var velocity = current_position - previous_position
		velocity *= exp(-ROPE_DAMPING * delta)
		rope_previous_positions[i] = current_position
		rope_positions[i] += velocity
		rope_positions[i].y += ROPE_GRAVITY * delta * delta
		
	
	for iteration in range(ROPE_ITERATIONS):
		rope_positions[0] = player.global_position
		rope_positions[ROPE_POINTS - 1] = mouse_center_pos
		for i in range(ROPE_POINTS - 1):
			var point_a = rope_positions[i]
			var point_b = rope_positions[i + 1]
			var difference = point_b - point_a
			var distance = difference.length()
			if distance <= segment_length:
				continue
			var direction = difference / distance
			var correction = direction * (distance - segment_length)
			if i == 0:
				rope_positions[i + 1] -= correction
			elif i + 1 == ROPE_POINTS - 1:
				rope_positions[i] += correction
			else:
				rope_positions[i] += correction * 0.5
				rope_positions[i + 1] -= correction * 0.5
		rope_positions[0] = player.global_position
		rope_positions[ROPE_POINTS - 1] = mouse_center_pos
	for i in range(1, ROPE_POINTS - 1):
		rope_velocities[i] = (rope_positions[i] - rope_previous_positions[i])/ delta
		
func _unhandled_input(event):
	if Input.is_action_just_pressed("wind_up_rope"):
		player.string_length -= 10.0
		
	if Input.is_action_just_pressed("wind_down_rope"):
		player.string_length += 10.0
		
	player.string_length = clamp(
		player.string_length,
		50.0,
		300.0
	)
