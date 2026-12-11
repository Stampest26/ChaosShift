extends Area2D

@export var ItemName := "Shredder"
var isShredding := false

func shred():
	$PaperShredder.frame = 1
	isShredding = true
	$Timer.start(1)
	#Play Shredding sound


func _on_timer_timeout() -> void:
	isShredding = false
	$PaperShredder.frame = 1
