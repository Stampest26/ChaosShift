extends VBoxContainer

var GameMan : Node

@export var CashLabel : Label
@export var StreakLabel : Label
@export var TicketText : Label
@export var OptionABtn : Button
@export var OptionBBtn : Button
@export var StatusLabel : Label

var tickets := [
	{
		"msg": "TICKET #101: \"My monitor is black!\" (User didn't plug in the power cord.)",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "b",
		"good": "Fixed! Plugged it in. +$15",
		"bad": "Wrong! Refunded a working PC. -$10"
	},
	{
		"msg": "TICKET #102: \"You double-charged my card $49.99 twice!\"",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "a",
		"good": "Duplicate refunded! +$15",
		"bad": "Wrong! Rebooting doesn't fix billing. -$10"
	},
	{
		"msg": "TICKET #103: \"My keyboard only types IN ALL CAPS!\"",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "b",
		"good": "Told them to press Caps Lock! +$15",
		"bad": "Wrong! It's just Caps Lock. -$10"
	},
	{
		"msg": "TICKET #104: \"I accidentally bought 500 toner cartridges!\"",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "a",
		"good": "Order cancelled & refunded! +$15",
		"bad": "Wrong! They don't need tech support. -$10"
	},
	{
		"msg": "TICKET #105: \"The Wi-Fi icon has an X and nothing loads.\"",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "b",
		"good": "Turned off Airplane Mode! +$15",
		"bad": "Wrong! They just hit Airplane Mode. -$10"
	},
	{
		"msg": "TICKET #106: \"Box arrived completely empty, no laptop inside!\"",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "a",
		"good": "Replacement & refund issued! +$15",
		"bad": "Wrong! Can't troubleshoot an empty box. -$10"
	},
	{
		"msg": "TICKET #107: \"My mouse cursor won't move—optical light is off.\"",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "b",
		"good": "Replaced dead AA battery! +$15",
		"bad": "Wrong! Just needed a fresh battery. -$10"
	},
	{
		"msg": "TICKET #108: \"Charged me for Pro Plan after I cancelled yesterday!\"",
		"a": "REFUND ($)",
		"b": "TECH FIX",
		"correct": "a",
		"good": "Subscription refunded! +$15",
		"bad": "Wrong! That's a billing issue. -$10"
	}
]

var queue := []
var currentTicket := {}
var streak := 0

func _ready() -> void:
	GameMan = find_game_manager()
	if !CashLabel: CashLabel = find_child("CashLabel", true, false)
	if !StreakLabel: StreakLabel = find_child("StreakLabel", true, false)
	if !TicketText: TicketText = find_child("TicketText", true, false)
	if !OptionABtn: OptionABtn = find_child("OptionABtn", true, false)
	if !OptionBBtn: OptionBBtn = find_child("OptionBBtn", true, false)
	if !StatusLabel: StatusLabel = find_child("StatusLabel", true, false)

	if OptionABtn:
		OptionABtn.pressed.connect(func(): submit_answer("a"))
	if OptionBBtn:
		OptionBBtn.pressed.connect(func(): submit_answer("b"))
	visibility_changed.connect(on_visibility_changed)
	
	refill_queue()
	load_next_ticket()
	update_ui()

func on_visibility_changed() -> void:
	if visible:
		update_ui()
		if currentTicket.is_empty():
			load_next_ticket()

func find_game_manager() -> Node:
	if GameMan and is_instance_valid(GameMan):
		return GameMan
	var root = get_tree().current_scene
	if root:
		GameMan = root.find_child("GameManager", true, false)
		if !GameMan:
			GameMan = root.find_child("*GameMan*", true, false)
	if !GameMan and has_node("/root/GameManager"):
		GameMan = get_node("/root/GameManager")
	return GameMan

func get_dollhair() -> int:
	var gm = find_game_manager()
	if gm and "dollhair" in gm:
		return gm.dollhair
	if !get_tree().root.has_meta("shared_dollhair"):
		get_tree().root.set_meta("shared_dollhair", 50)
	return get_tree().root.get_meta("shared_dollhair")

func add_dollhair(amount : int) -> void:
	var gm = find_game_manager()
	if gm and "dollhair" in gm:
		gm.dollhair = max(0, gm.dollhair + amount)
	else:
		var cur = get_dollhair()
		get_tree().root.set_meta("shared_dollhair", max(0, cur + amount))
	update_ui()

func update_ui() -> void:
	if CashLabel:
		CashLabel.text = "DOLLHAIRS: $" + str(get_dollhair())
	if StreakLabel:
		StreakLabel.text = "STREAK: " + str(streak)

func refill_queue() -> void:
	queue = tickets.duplicate(true)
	queue.shuffle()

func load_next_ticket() -> void:
	if queue.is_empty():
		refill_queue()
	currentTicket = queue.pop_back()
	if TicketText:
		TicketText.text = currentTicket["msg"]
	if OptionABtn:
		OptionABtn.text = currentTicket["a"]
	if OptionBBtn:
		OptionBBtn.text = currentTicket["b"]

func submit_answer(choice : String) -> void:
	if currentTicket.is_empty():
		return
	
	if choice == currentTicket["correct"]:
		streak += 1
		var bonus := 5 if streak >= 3 else 0
		add_dollhair(15 + bonus)
		var msg : String = currentTicket["good"]
		if bonus > 0:
			msg += " (+$5 STREAK!)"
		set_status(msg, Color(0.35, 1.0, 0.45))
	else:
		streak = 0
		add_dollhair(-10)
		set_status(currentTicket["bad"], Color(1.0, 0.35, 0.35))
	
	load_next_ticket()

func set_status(msg : String, col : Color) -> void:
	if StatusLabel:
		StatusLabel.text = msg
		StatusLabel.add_theme_color_override("font_color", col)
