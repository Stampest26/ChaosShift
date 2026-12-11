extends Area2D

#SCRIPT IS HEAVILY UNFINISHED DO NOT TOUCH

var ItemName := "Door"
@export var openDoorTexture : Texture
@export var closedDoorTexture : Texture

@export var DoorSprite :Sprite2D

var isDoorOpen := false

@export var PersonSprite : Sprite2D

@export var bossSprite : Texture
@export var coworkerSprite : Texture
@export var janitorSprite : Texture

var PaperStack = preload("res://paper_stack.tscn")

var isBossAtDoor:bool
var isCoWorkerAtDoor:bool
var isJanitorAtDoor

func _on_door_event_timeout() -> void:
	if randf() > 0.33: #1/3 Odds
		#Coworker
		print("CoWorkerHere")
		isCoWorkerAtDoor = true
		change_door_state(true) #Open Door
		PersonSprite.texture = coworkerSprite
		#playaudio
		var newPaperStack = PaperStack.instantiate()
		add_child(newPaperStack)
		newPaperStack.global_position = Vector2(-1015,76)
		$PersonEventTimer.start(3)
	elif randf() > 0.33: 
		isBossAtDoor = true
		PersonSprite.texture = bossSprite
		$PersonEventTimer.start(3)
		
	else:
		print("JanitorHere")
		isJanitorAtDoor = true
		change_door_state(true) #Open Door
		PersonSprite.texture = janitorSprite
		#PlayAudio
		$PersonEventTimer.start(3)

func invertDoorState():
	change_door_state(!isDoorOpen)

func change_door_state(willOpen : bool):
	if willOpen:
		if !isDoorOpen:
			isDoorOpen = true
			PersonSprite.show()
			DoorSprite.texture = openDoorTexture
	else:
		if isDoorOpen:
			isDoorOpen = false
			PersonSprite.hide()
			DoorSprite.texture = closedDoorTexture
		else:
			print("Janitor Blocked")

func clearDoorPerson():
	isBossAtDoor = false
	isCoWorkerAtDoor = false
	isJanitorAtDoor = false
	PersonSprite.texture = null


func _on_person_event_timer_timeout() -> void:
	if isCoWorkerAtDoor:
		#Audio of Coworker leaving
		pass
	elif isBossAtDoor:
		print("BossCame")
	elif isJanitorAtDoor:
		if isDoorOpen:
			print("GAME OVER")
		else:
			print("Blocked")
			pass
	else:
		printerr("NO PERSON FOUND AT DOOR")
	clearDoorPerson()
	$DoorEvent.start()
	
