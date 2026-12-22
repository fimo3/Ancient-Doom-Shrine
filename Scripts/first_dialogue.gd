extends Node2D

class Texts:
	var texts = ["We finally reached it!","I can't wait to be rich!","Hey! Watch out with that mask! You better not try to steal it!","Pfff, stop with these curse things of yours. That is just propaganda for the mass used to scare adventurers."]
	var speaker = [0, 1, 0, 1]

var dialogue = Texts.new()
var current_text = 0
@onready var panel_text = $"Panel/PanelText"
@onready var lights = $"../Lights"
@onready var player_light = $"../Player/PointLight2D"
@onready var mouse_here = $"MousePositionCheck"
@onready var mouse_here_coll = $"MousePositionCheck/collision"
@onready var info = $"Panel/info"
@onready var mouse = $"../Mouse"
@onready var helmet = $"../Hall/Helmet"
@onready var ped_helmet_coll = $"../Hall/Helmet/collision"
@export var character_delay = 0.05
@onready var ambience1 = $"../AmbientNoise/audio1"
@onready var ambience2 = $"../AmbientNoise/audio2"
@onready var ambience3 = $"../AmbientNoise/audio3"
@onready var playerSpeaker = $"CurrentSpeaker/PlayerSprite"
@onready var cursorSpeaker = $"CurrentSpeaker/CursorSprite"
@onready var newcharaudio = $"New Char"
@onready var enteraudio = $"Enter"
var ambience_volume := -20.0
var typing = false

func _ready() -> void:
	lights.hide()
	ambience1.volume_db = ambience_volume
	ambience2.volume_db = ambience_volume
	ambience3.volume_db = ambience_volume
	player_light.hide()
	mouse_here.hide()
	cursorSpeaker.hide()
	playerSpeaker.hide()
	mouse_here_coll.disabled = true
	ped_helmet_coll.set_deferred("disabled", true)
	helmet.hide()
	show_text()

func show_text() -> void:
	typing = true
	panel_text.text = ""
	ambience1.volume_db = ambience_volume
	ambience2.volume_db = ambience_volume
	ambience3.volume_db = ambience_volume
	if dialogue.speaker[current_text] == 0:
		cursorSpeaker.show()
		playerSpeaker.hide()
	else:
		cursorSpeaker.hide()
		playerSpeaker.show()
	
	for character in dialogue.texts[current_text]:
		newcharaudio.play()
		panel_text.text += character
		await get_tree().create_timer(character_delay).timeout
		newcharaudio.stop()
	typing = false
	ambience_volume+=5

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("next_dialogue") or typing:
		return
	if current_text >= dialogue.texts.size() - 1:
		if mouse.is_in_right_place:
			hide()
			lights.show()
			player_light.show()
			helmet.show()
			mouse_here_coll.disabled = false
			ped_helmet_coll.set_deferred("disabled", false)
			return
		else:
			info.show()
			info.global_position = Vector2(242, 100)
			info.size = Vector2(700, 200)
			info.add_theme_color_override("font_readonly_color",Color("#ee003a"))
			info.add_theme_font_size_override("font_size", 100)
			info.text = "CLICK ON THE INTENDED PLACE!"
			return
	current_text += 1
	if current_text >= dialogue.texts.size() - 1:
		mouse_here.show()
		mouse_here_coll.disabled = false
		info.hide()
	show_text()
