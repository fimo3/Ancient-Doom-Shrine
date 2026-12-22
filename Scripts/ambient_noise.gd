extends Node2D

@onready var audio1 = $audio1
@onready var audio2 = $audio2
@onready var audio3 = $audio3
@onready var cutscene = $"../DialogueStart"

var started := false

func _process(_delta: float) -> void:
	if cutscene.hidden and not started:
		started = true
		start_audio()

func start_audio() -> void:
	audio1.play()
	await get_tree().create_timer(2).timeout
	audio2.play()
	await get_tree().create_timer(2).timeout
	audio3.play()
