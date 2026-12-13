extends Node2D

@export var WaterLevel := 0
@export var ItemName := "Rose"
var gm : Node

func _ready() -> void:
	gm = get_node("/root/Main/GameManager")

func ChangeWaterLevel(difference : int):
	if WaterLevel == 0 and difference > 0:
		$Timer.start()
	WaterLevel += difference
	if WaterLevel < -3:
		gm.GameOver("rose")
	WaterLevel = clampf(WaterLevel,-3,0)
	$Roses.frame = WaterLevel * -1
	if difference < 0:
		$WhilterAudio.play()

func _on_timer_timeout() -> void:
	ChangeWaterLevel(-1)
