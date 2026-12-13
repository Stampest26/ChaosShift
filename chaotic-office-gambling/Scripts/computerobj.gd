extends Area2D

@export var ItemName := "Computer"
@export var CompOverlay : CanvasLayer

var mouseOver := false

func _ready() -> void:
	input_pickable = true
	mouse_entered.connect(func(): mouseOver = true)
	mouse_exited.connect(func(): mouseOver = false)
	if !CompOverlay:
		CompOverlay = get_tree().current_scene.find_child("ComputerOvrLay", true, false)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if CompOverlay and !CompOverlay.IsPcOn:
			var col = get_node_or_null("CollisionShape2D")
			if mouseOver or (col and col.shape and col.shape.get_rect().has_point(col.to_local(get_global_mouse_position()))):
				CompOverlay.open_screen()
