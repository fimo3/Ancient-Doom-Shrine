extends CharacterBody2D

@export var gravity := 1000.0
@export var string_length := 300.0
@export var air_damping := 0.995
@export var friction := 0.96
@export var mass := 60.0
@export var has_helmet := false

@onready var mouse = $"../Mouse"
@onready var helmet = $"Helmet"
@onready var camera = get_safe_node("../Camera2D")
@onready var ped_helmet_coll = get_safe_node("../Hall/Helmet/collision")
@onready var ped_helmet = get_safe_node("../Hall/Helmet/Helmet") 
@onready var oliinlaser = get_safe_node("../Lights/LaserEye")
@onready var oliinnonactive = get_safe_node("../Hall/OliinNonActive")
@onready var oliinactive = get_safe_node("../Hall/OliinActive")
@onready var door = get_safe_node("../Hall/door")
@onready var moveablewall = get_safe_node("../Hall/MoveableWall")
@onready var currentlevel := get_parent()
@onready var exit_coll = get_safe_node("../Hall/NextLvlTrig/collision")
@onready var currentScene = get_tree().current_scene
@export var lastlevelscene = currentScene
func _physics_process(delta):
	var viewport_size = get_viewport().get_visible_rect().size
	velocity.y += gravity * (mass / 20) * delta
	apply_string_constraint()
	velocity *= air_damping
	if is_on_floor():
		velocity *= friction
	if currentlevel.name != "Main":
		has_helmet = true
		helmet.show()
	if has_helmet:
		if ped_helmet:
			ped_helmet.hide()
		if oliinnonactive:
			oliinnonactive.modulate.a = move_toward(oliinnonactive.modulate.a, 0.0,1 * delta)
		if oliinactive:
			oliinactive.modulate.a = move_toward(oliinactive.modulate.a,1.0,1 * delta)
		if oliinlaser:
			oliinlaser.scale.x = move_toward(oliinlaser.scale.x, 12.0,12.0 * delta)
			oliinlaser.scale.y = move_toward( oliinlaser.scale.y, 12.0, 12.0 * delta)
			oliinlaser.energy = move_toward(oliinlaser.energy,2.5,2.5 * delta)
			if oliinlaser.energy >=2.5:
				moveablewall.position.x = move_toward(moveablewall.position.x, viewport_size.x, 100*delta)
	move_and_slide()

func get_safe_node(path: NodePath) -> Node:
	if has_node(path):
		return get_node(path)
	return null
func apply_string_constraint():
	var difference = global_position - mouse.global_position
	var distance = difference.length()
	if distance > string_length:
		var direction = difference.normalized()
		global_position = mouse.global_position + direction * string_length
		var outward_velocity = velocity.dot(direction)
		if outward_velocity > 0:
			velocity -= direction * outward_velocity

func _on_helmet_body_entered(body: Node2D) -> void:
	if body == self:
		has_helmet = true
		camera.apply_shake()
		oliinlaser.show()
		oliinlaser.scale = Vector2.ONE
		oliinlaser.energy = 0.0
		oliinnonactive.show()
		oliinnonactive.modulate.a = 1.0
		oliinactive.show()
		oliinactive.modulate.a = 0.0
		helmet.show()
		door.enabled = false
		exit_coll.set_deferred("disabled", false)
		moveablewall.show()

func _on_next_lvl_trig_body_entered(body: Node2D) -> void:
	if body != self:
		return
	if currentlevel.name == "Main":
		get_tree().change_scene_to_file("res://Scenes/lvl_1.tscn")
	elif currentlevel.name == "Lvl 1":
		get_tree().change_scene_to_file("res://Scenes/the_end.tscn")

func _on_killzone_body_entered(body: Node2D) -> void:
	if body != self:
		return
	Autoload.lastlevelscene = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_file("res://Scenes/game_over.tscn")

func _on_spikes_body_entered(body: Node2D) -> void:
	if body != self:
		return
	Autoload.lastlevelscene = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
