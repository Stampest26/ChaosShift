extends Camera2D

var lookingLeft := false
var lookingRight := false

@export var scrollSpeed := 10.0 #how many units it moves every 0.1s

@export var maxDistance : float #how far till not allowed


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#dir decides which way the camera looks
	var dir := 0
	dir = 1 if lookingRight else dir
	dir = -1 if lookingLeft else dir
	
	#moves the camera by scrollspeed in dir
	if (lookingLeft and global_position.x > -maxDistance) or (lookingRight and global_position.x < maxDistance):
		global_position = global_position.lerp(Vector2(global_position.x+scrollSpeed*dir,0),0.1)
	
	

#Checks if mouse is on left of screen
func _on_left_collider_mouse_entered() -> void:
	lookingLeft = true
func _on_left_collider_mouse_exited() -> void:
	lookingLeft = false

#Checks if mouse is on right of screen
func _on_right_collider_mouse_entered() -> void:
	lookingRight = true
func _on_right_collider_mouse_exited() -> void:
	lookingRight = false
