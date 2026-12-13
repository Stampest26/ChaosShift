extends Area2D

@export var ItemName := "Computer"
@export var CompOverlay : CanvasLayer

func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("Click") and !CompOverlay.ScreenUI.visible:
		CompOverlay.open_screen()
