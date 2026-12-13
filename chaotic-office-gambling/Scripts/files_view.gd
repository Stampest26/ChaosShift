extends VBoxContainer
var GameMan : Node

@export var CashLabel : Label
@export var RequestLabel : Label
@export var BackBtn : Button
@export var PathLabel : Label
@export var FileGrid : GridContainer
@export var StatusLabel : Label

var folders := {
	"Finance": ["Q4_Budget.xls", "Tax_Evasion_2026.xls", "Coffee_Receipts.pdf", "Payroll_Leak.csv"],
	"HR": ["Boss_Alibi.doc", "Fired_List.txt", "Dress_Code.pdf", "Complaint_Log.doc"],
	"Top_Secret": ["Project_X.zip", "Server_Passwords.txt", "Alien_Backup.dat", "Layoff_Plan.pdf"],
	"Memes": ["Cat_Boss.png", "Monday_Mood.gif", "Printer_Fire.jpg", "Not_Working.mp4"]
}

var currentFolder := ""
var targetFolder := ""
var targetFile := ""
var rewardAmount := 20
var fallbackCash := 50

func _ready() -> void:
	GameMan = get_tree().current_scene.find_child("GameManager", true, false)
	if !GameMan and has_node("/root/GameManager"):
		GameMan = get_node("/root/GameManager")
	
	BackBtn.pressed.connect(go_root)
	visibility_changed.connect(on_visibility_changed)
	
	update_cash_ui()
	pick_new_request()
	go_root()

func on_visibility_changed() -> void:
	if visible:
		update_cash_ui()
		if targetFile == "":
			pick_new_request()
		go_root()

func get_dollhair() -> int:
	if GameMan and "dollhair" in GameMan:
		return GameMan.dollhair
	return fallbackCash

func add_dollhair(amount : int) -> void:
	if GameMan and "dollhair" in GameMan:
		GameMan.dollhair += amount
	else:
		fallbackCash += amount
	update_cash_ui()

func update_cash_ui() -> void:
	CashLabel.text = "DOLLHAIRS: $" + str(get_dollhair())

func set_status(msg : String, col : Color) -> void:
	StatusLabel.text = msg
	StatusLabel.add_theme_color_override("font_color", col)

func pick_new_request() -> void:
	var folderNames = folders.keys()
	targetFolder = folderNames[randi() % folderNames.size()]
	var fileList = folders[targetFolder]
	targetFile = fileList[randi() % fileList.size()]
	rewardAmount = [15, 20, 25][randi() % 3]
	RequestLabel.text = 'REQUEST: Send "' + targetFile + '" from ' + targetFolder + ' (+$' + str(rewardAmount) + ')'

func go_root() -> void:
	currentFolder = ""
	PathLabel.text = "C:\\OFFICE\\"
	BackBtn.disabled = true
	populate_grid(folders.keys(), true)

func open_folder(folderName : String) -> void:
	currentFolder = folderName
	PathLabel.text = "C:\\OFFICE\\" + folderName + "\\"
	BackBtn.disabled = false
	populate_grid(folders[folderName], false)

func populate_grid(items : Array, isFolder : bool) -> void:
	for child in FileGrid.get_children():
		child.queue_free()
	
	for itemName in items:
		var btn = Button.new()
		btn.text = ("[DIR] " + itemName) if isFolder else itemName
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 32)
		if isFolder:
			btn.pressed.connect(func(): open_folder(itemName))
		else:
			btn.pressed.connect(func(): submit_file(itemName))
		FileGrid.add_child(btn)

func submit_file(fileName : String) -> void:
	if currentFolder == targetFolder and fileName == targetFile:
		add_dollhair(rewardAmount)
		set_status('SENT "' + fileName + '"! +$' + str(rewardAmount) + ' DOLLHAIRS!', Color(0.35, 1.0, 0.45))
		pick_new_request()
		go_root()
	else:
		add_dollhair(-5)
		set_status('WRONG FILE ("' + fileName + '")! -$5 penalty!', Color(1.0, 0.35, 0.35))
