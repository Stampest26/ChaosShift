extends Node2D

@export var Dollhairs := 0 #Placeholder for when gambling is made

func GameOver():
	print("GameOver")


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	pass # Replace with function body.


func _on_paper_stack_failed_task() -> void:
	Dollhairs -= 10

func _on_paper_stack_completed_task() -> void:
	Dollhairs += 10
