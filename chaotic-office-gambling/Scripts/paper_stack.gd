extends Area2D

@export var ItemName := "PaperStack"

var gm:Node
signal failed_task
signal completed_task

func _ready() -> void:
	gm = get_node("/root/Main/GameManager")
	failed_task.connect(gm._on_paper_stack_failed_task)
	completed_task.connect(gm._on_paper_stack_completed_task)

func remove_paper():
	if $Papers.frame == 3:
		emit_signal("completed_task")
		queue_free()
	else:
		$Papers.frame += 1


func _on_timer_timeout() -> void:
	emit_signal("failed_task")
	queue_free()
