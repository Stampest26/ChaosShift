extends Area2D

@export var ItemName := "PaperStack"
signal failed_task
signal completed_task

func remove_paper():
	if $Papers.frame == 3:
		queue_free()
	else:
		$Papers.frame += 1


func _on_timer_timeout() -> void:
	emit_signal("failed_task")
