extends Node2D

@export var statLabel : Label
@export var dollhair := 0: #Placeholder for when gambling is made
	get:
		return dollhair
	set(value):
		var difference = value - dollhair
		dollhair = value
		networth += difference if difference > 0 else 0
		netloss += difference if difference < 0 else 0

var networth = 0
var netloss = 0
@export var difficultyRamp : float
@export var gameOverScreen : Node

var elapsedTime : float




func GameOver(death : String):
	if gameOverScreen.hasEnded:
		return
	gameOverScreen.ended(death)
	Engine.time_scale = 0.0

func _process(delta: float) -> void:
	elapsedTime += delta
	if get_node("/root/Main/Door").isBossAtDoor:
		if get_node("/root/Main/ComputerOvrLay").BlackjackView.visible or !get_node("/root/Main/Door").isDoorOpen:
			GameOver("boss")
	statLabel.text = "Dollhairs: " + str(dollhair) + "\nTime: " + str(round(elapsedTime)) + "\nDifficulty scale: " + str(Engine.time_scale)
	

func changeMoney(difference : float):
	dollhair+=difference
	print(dollhair)

func _on_paper_stack_failed_task():
	changeMoney(-10)
func _on_paper_stack_completed_task() -> void:
	changeMoney(10)


func _on_difficulty_tick_timeout() -> void:
	Engine.time_scale += difficultyRamp
