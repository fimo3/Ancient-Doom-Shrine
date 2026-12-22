extends Node2D

@onready var player = $Player
@onready var mouse = $Mouse
@onready var string = $rope
@onready var pause_menu = $"Pause Menu"

var mouse_center_pos

@export var ROPE_POINTS = Autoload.segment_count
@export var MAX_ROPE_SAG = 100.0
@export var SAG_MULTIPLIER = 0.6

@export var ROPE_GRAVITY = 980.0
@export var ROPE_DAMPING = 2.0
@export var ROPE_ITERATIONS = 12
@export var ROPE_SUBSTEPS = 3
var killzones_active:=false
var rope_positions = []
var rope_previous_positions = []
var rope_velocities = []

var segment_length = 0.0
var previous_string_length = 0.0
var rope_initialized = false
@onready var kill1 = $"Killzone/collision"
@onready var kill2 = $"Killzone/collision2"
@onready var kill3 = $"Killzone/collision3"
@onready var kill4 = $"Killzone/collision4"
@onready var kill5 = $"Killzone/collision5"
@onready var kill6 = $"Killzone/collision6"
@onready var kill7 = $"Killzone/collision7"
@onready var kill8 = $"Killzone/collision8"
@onready var kill9 = $"Killzone/collision9"
@onready var kill10 = $"Killzone/collision10"
@onready var torch1anim = $"Torch/AnimationPlayer"

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	string.clear_points()
	player.position = Vector2(56, 200)
	for i in range(ROPE_POINTS):
		string.add_point(Vector2.ZERO)
		rope_positions.append(Vector2.ZERO)
		rope_previous_positions.append(Vector2.ZERO)
		rope_velocities.append(Vector2.ZERO)
	string.width = 2
	previous_string_length = player.string_length
	segment_length = player.string_length / float(ROPE_POINTS - 1)

func _process(delta):
	mouse_center_pos = mouse.global_position + Vector2(0, 16)
	update_rope(delta)

	if mouse.is_in_right_place and not killzones_active:
		killzones_active = true

		kill1.set_deferred("disabled", false)
		kill2.set_deferred("disabled", false)
		kill3.set_deferred("disabled", false)
		kill4.set_deferred("disabled", false)
		kill5.set_deferred("disabled", false)
		kill6.set_deferred("disabled", false)
		kill7.set_deferred("disabled", false)
		kill8.set_deferred("disabled", false)
		kill9.set_deferred("disabled", false)
		kill10.set_deferred("disabled", false)

func initialize_rope():
	var start_position = player.global_position
	var end_position = mouse_center_pos
	for i in range(ROPE_POINTS):
		var t = float(i) / float(ROPE_POINTS - 2)
		var position = start_position.lerp(end_position, t)
		rope_positions[i] = position
		rope_previous_positions[i] = position
		rope_velocities[i] = Vector2.ZERO
	rope_initialized = true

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
		rope_velocities[i] = (rope_positions[i] - rope_previous_positions[i]) / delta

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
