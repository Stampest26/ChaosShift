extends Area2D

@export var minDeadTime := 5.0
@export var maxDeadTime := 15.0

@export var leftSensor : Node2D
@export var rightSensor : Node2D
@export var camera : Node2D

@export var timeNeededForTrap := 2.0
var timeTillTrap = 0.0

var trapped := false

func _ready():
	$Deadtime.start(randf_range(minDeadTime,maxDeadTime))

func _process(delta: float) -> void:
	if !$Alivetime.is_stopped():
		if global_position.x > leftSensor.global_position.x and global_position.x < rightSensor.global_position.x:
			timeTillTrap += delta
			if timeTillTrap > timeNeededForTrap:
				trapped = true
		if trapped:
			camera.global_position = global_position

func _on_deadtime_timeout() -> void:
	$Alivetime.start()
	show()
	$AudioStreamPlayer2D.play()


func _on_alivetime_timeout() -> void:
	hide()
	$Deadtime.start(randf_range(minDeadTime,maxDeadTime))
	trapped = false
	timeTillTrap = 0.0
