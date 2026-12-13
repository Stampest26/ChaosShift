extends Node2D

@export var Dollhairs := 0 #Placeholder for when gambling is made
@export var difficultyRamp : float
func GameOver(death : String):
	print("GameOver to " + death)

func _process(delta: float) -> void:
	if get_node("/root/Main/Door").isBossAtDoor:
		if get_node("/root/Main/ComputerOvrLay").BlackjackView.visible or !get_node("/root/Main/Door").isDoorOpen:
			GameOver("boss")

func changeMoney(difference : float):
	Dollhairs+=difference
	print(Dollhairs)

func _on_paper_stack_failed_task():
	changeMoney(-10)
func _on_paper_stack_completed_task() -> void:
	changeMoney(10)


func _on_difficulty_tick_timeout() -> void:
	Engine.time_scale += difficultyRamp
