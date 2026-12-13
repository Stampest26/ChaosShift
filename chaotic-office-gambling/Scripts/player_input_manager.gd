extends Node2D


@export var HandHeldObject := "None" #What the player is holding in with every first letter Capital and no spaces
@export var Cursor : Area2D

@export var CursorImage : Sprite2D
@export var CupSprite : Texture
@export var PaperSprite : Texture
@export var CursorSprite: Texture



#var mouse_direction := Vector2.ZERO

#func _ready() -> void:
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
#
#func _input(event):
	#if event is InputEventMouseMotion:
		#mouse_direction = event.relative
		
func _process(delta: float) -> void:
	#var direction = mouse_direction
	#print(direction)
	#if !direction.is_zero_approx():
		#Cursor.position += direction * cursorSens
		#if position.distance_to(Cursor.position) > 3:
			#Cursor.position = lerp(Cursor.position, position, 0)
	var world_pos: Vector2 = get_global_mouse_position()
	Cursor.position = world_pos
	
	if Input.is_action_just_pressed("Click"):
		var Items = Cursor.get_overlapping_areas()
		if !Items.is_empty():
			interactWithItem(Items[0])
	
	
func interactWithItem(item):
	match item.ItemName:
		"Rose":
			if HandHeldObject == "Water":
				HandHeldObject = "None"
				CursorImage.texture = CursorSprite 
				item.ChangeWaterLevel(2)
			else:
				print("NO WATER IN HAND") ######TODO MAKE A DISPLAY FOR TEXT
		"WaterCooler":
			if HandHeldObject == "None":
				HandHeldObject = "Water"
				CursorImage.texture = CupSprite
		"Door":
			item.invertDoorState()
		"PaperStack":
			if HandHeldObject == "None":
				item.remove_paper()
				HandHeldObject = "Paper"
				CursorImage.texture = PaperSprite
		"Shredder":
			if HandHeldObject == "Paper" and !item.isShredding:
				item.shred()
				HandHeldObject = "None"
				CursorImage.texture = CursorSprite
			
	
