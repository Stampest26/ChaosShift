extends Area2D

#SCRIPT IS HEAVILY UNFINISHED DO NOT TOUCH

var ItemName := "Door"
var gm : Node

var isDoorOpen := false

@export var PersonSprite : Sprite2D

@export var bossSprite : Texture
@export var coworkerSprite : Texture
@export var janitorSprite : Texture

@export var doorShutAudio : AudioStream
@export var doorOpenAudio : AudioStream

@export var bossLeavingAudio : AudioStream
@export var coworkerLeavingAudio : AudioStream
@export var janitorLeavingAudio : AudioStream

@export var bossArrivingAudio : AudioStream
@export var bossKnocking : AudioStream
@export var coworkerArrivingAudio : AudioStream
@export var janitorArrivingAudio : AudioStream



var PaperStack = preload("res://Scenes//paper_stack.tscn")

var isBossAtDoor:= false
var isCoWorkerAtDoor:= false
var isJanitorAtDoor:= false

func _ready():
	change_door_state(false)
	gm = get_node("/root/Main/GameManager")


func _on_door_event_timeout() -> void:
	if randf() > 0.33: #1/3 Odds
		$PersonAudio.stream = coworkerArrivingAudio
		print("CoWorkerHere")
		isCoWorkerAtDoor = true
		change_door_state(true) #Open Door
		PersonSprite.texture = coworkerSprite
		$PersonEventTimer.start(3)
	elif randf() > 0.33: 
		if isDoorOpen:
			PersonSprite.texture = bossSprite
			change_door_state(true)
			$PersonAudio.stream = bossArrivingAudio
			isBossAtDoor = true
			$PersonEventTimer.start(3)
		else:
			$PersonAudio.stream = bossKnocking
			$BossKnockTimer.start()
	else:
		print("JanitorHere")
		isJanitorAtDoor = true
		change_door_state(true) #Open Door
		PersonSprite.texture = janitorSprite
		$PersonAudio.stream = janitorArrivingAudio
		$PersonEventTimer.start(6)
	$PersonAudio.play()

func invertDoorState():
	change_door_state(!isDoorOpen)

func change_door_state(willOpen : bool):
	if willOpen:
		if !isDoorOpen:
			isDoorOpen = true
			PersonSprite.show()
			$ClosedDoor.hide()
			$OpenDoor.show()
			$DoorAudio.stream = doorOpenAudio
			$DoorAudio.play()
	else:
		if isDoorOpen:
			isDoorOpen = false
			PersonSprite.hide()
			$OpenDoor.hide()
			$ClosedDoor.show()
			$DoorAudio.stream = doorShutAudio
			$DoorAudio.play()


func clearDoorPerson():
	isBossAtDoor = false
	isCoWorkerAtDoor = false
	isJanitorAtDoor = false
	PersonSprite.texture = null


func _on_person_event_timer_timeout() -> void:
	if isCoWorkerAtDoor:
		if isDoorOpen:
			var newPaperStack = PaperStack.instantiate()
			add_child(newPaperStack)
			newPaperStack.global_position = Vector2(-1015,76)
			$PersonAudio.stream = coworkerLeavingAudio
			$PersonAudio.play()
	elif isBossAtDoor:
		###PLACE HOLDER BOSS NEEDS SPECIAL STUFF
		print("BossCame")
		$PersonAudio.stream = bossLeavingAudio
	elif isJanitorAtDoor:
		if isDoorOpen:
			gm.GameOver("janitor")
		else:
			$PersonAudio.stream = janitorLeavingAudio
			$PersonAudio.play()
	else:
		printerr("NO PERSON FOUND AT DOOR")
	clearDoorPerson()
	$DoorEvent.start()
	


func _on_boss_knock_timer_timeout() -> void:
	PersonSprite.texture = bossSprite
	change_door_state(true)
	$PersonAudio.stream = bossArrivingAudio
	isBossAtDoor = true
	$PersonEventTimer.start(3)
