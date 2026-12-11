extends CanvasLayer

@export var ScreenUI : Control
@export var AppWindow : PanelContainer
@export var WindowTitle : Label
@export var CloseWindowBtn : Button
@export var PowerBtn : Button
@export var CustomCursor : Node2D

@export var FilesBtn : Button
@export var SupportBtn : Button
@export var BlackjackBtn : Button

@export var SupportView : Control
@export var FilesView : Control
@export var BlackjackView : Control

var IsPcOn := false
var IsGambling := false

func _ready() -> void:
	layer = 10
	ScreenUI.hide()
	AppWindow.hide()
	
	CloseWindowBtn.pressed.connect(close_window)
	if PowerBtn:
		PowerBtn.pressed.connect(close_screen)
		
	FilesBtn.pressed.connect(func(): open_app("Files"))
	SupportBtn.pressed.connect(func(): open_app("Support"))
	BlackjackBtn.pressed.connect(func(): open_app("Blackjack"))

func open_screen() -> void:
	ScreenUI.show()
	AppWindow.hide()
	IsPcOn = true
	IsGambling = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if CustomCursor:
		CustomCursor.hide()

func close_screen() -> void:
	ScreenUI.hide()
	AppWindow.hide()
	IsPcOn = false
	IsGambling = false
	if CustomCursor:
		CustomCursor.show()

func open_app(appName : String) -> void:
	AppWindow.show()
	if SupportView: SupportView.hide()
	if FilesView: FilesView.hide()
	if BlackjackView: BlackjackView.hide()
	IsGambling = false
	
	match appName:
		"Files":
			WindowTitle.text = "File Requests"
			if FilesView: FilesView.show()
		"Support":
			WindowTitle.text = "Customer Support"
			if SupportView: SupportView.show()
		"Blackjack":
			WindowTitle.text = "Blackjack.exe"
			if BlackjackView: BlackjackView.show()
			IsGambling = true

func close_window() -> void:
	AppWindow.hide()
	IsGambling = false
