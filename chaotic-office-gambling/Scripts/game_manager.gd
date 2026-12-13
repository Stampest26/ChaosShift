extends Node2D

@export var Dollhairs := 0 #Placeholder for when gambling is made
@export var difficultyRamp : float
func GameOver():
	print("GameOver")

func _on_paper_stack_failed_task() -> void:
	Dollhairs -= 10

func _on_paper_stack_completed_task() -> void:
	Dollhairs += 10


func _on_difficulty_tick_timeout() -> void:
	Engine.time_scale += 0.1
