extends CanvasLayer

@onready var text_box = $Reciept
@onready var typing_sfx = $TypingSFX

@export var GameManager : Node2D

@export var JanitorVA : AudioStream
@export var BossVA : AudioStream
@export var RoseVA : AudioStream

var hasEnded := false

func ended(causeOfDeath : String):
	print("ENDED")

	if hasEnded:
		return

	hasEnded = true
	print("STARTING RECEIPT")
	show()
	$deathSFX.play()
	match causeOfDeath:
		"rose":
			$deathVa.stream = RoseVA
		"janitor":
			$deathVa.stream = JanitorVA
		"boss":
			$deathVa.stream = BossVA
	$deathVa.play()
	await write_text("Loss to: " + causeOfDeath)
	await write_text("Money made: " +str(GameManager.networth))
	await write_text("Money loss: " +str(GameManager.netloss))
	await write_text("FINAL: " + str(GameManager.dollhair))
	$SlapSFX.play()

func write_text(text: String):
	print("Writing " + text)
	if text_box.text != "":
		text_box.text += "\n"

	for word in text.split(" "):
		text_box.text += word + " "
		typing_sfx.play()

		await get_tree().create_timer(0.2, true, false, true).timeout
	print("finished Writing" + text)
	
func _on_button_pressed() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
