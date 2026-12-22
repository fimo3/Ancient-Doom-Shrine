extends Node2D

@export var has_cutscene_started := false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_final_cutscene_body_entered(body: Node2D) -> void:
	has_cutscene_started = true
