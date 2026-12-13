extends VBoxContainer
var GameMan : Node

@export var CashLabel : Label
@export var BetLabel : Label
@export var DealerLabel : Label
@export var DealerCards : Label
@export var PlayerLabel : Label
@export var PlayerCards : Label
@export var StatusLabel : Label

@export var BetDownBtn : Button
@export var DealBtn : Button
@export var BetUpBtn : Button
@export var AllInBtn : Button
@export var HitBtn : Button
@export var StandBtn : Button
@export var DoubleBtn : Button

var deck := []
var playerHand := []
var dealerHand := []
var currentBet := 20
var roundActive := false

func _ready() -> void:
	GameMan = get_tree().current_scene.find_child("GameManager", true, false)
	if !GameMan and has_node("/root/GameManager"):
		GameMan = get_node("/root/GameManager")
	if !get_tree().root.has_meta("shared_dollhair"):
		var startCash := 50
		if GameMan and "dollhair" in GameMan and GameMan.dollhair > 0:
			startCash = GameMan.dollhair
		get_tree().root.set_meta("shared_dollhair", startCash)
	
	BetDownBtn.pressed.connect(func(): change_bet(-10))
	BetUpBtn.pressed.connect(func(): change_bet(10))
	if AllInBtn:
		AllInBtn.pressed.connect(bet_all_in)
	DealBtn.pressed.connect(start_round)
	HitBtn.pressed.connect(hit_card)
	StandBtn.pressed.connect(stand_turn)
	if DoubleBtn:
		DoubleBtn.pressed.connect(double_down)
	
	visibility_changed.connect(on_visibility_changed)
	PlayerCards.text = "--"
	DealerCards.text = "--"
	set_buttons_state(false)
	update_cash_ui()

func on_visibility_changed() -> void:
	if visible:
		update_cash_ui()
		if !roundActive:
			set_status("Place your bet before the boss walks in!", Color.WHITE)
	else:
		if roundActive:
			roundActive = false
			playerHand.clear()
			dealerHand.clear()
			set_buttons_state(false)
			PlayerCards.text = "--"
			DealerCards.text = "--"
			PlayerLabel.text = "YOUR HAND: 0"
			DealerLabel.text = "DEALER: ?"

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
	else:
		print("No dollhairs")
	if !get_tree().root.has_meta("shared_dollhair"):
		get_tree().root.set_meta("shared_dollhair", 50)
	return get_tree().root.get_meta("shared_dollhair")

func add_dollhair(amount : int) -> void:
	var gm = find_game_manager()
	if gm and "dollhair" in gm:
		gm.dollhair += amount
		print(gm.dollhair)
	else:
		var cur = get_dollhair()
		get_tree().root.set_meta("shared_dollhair", cur + amount)
	update_cash_ui()

func update_cash_ui() -> void:
	var cash = get_dollhair()
	if !roundActive:
		if cash >= 10 and currentBet > cash:
			currentBet = cash
		elif cash < 10:
			currentBet = max(0, cash)
	CashLabel.text = "DOLLHAIRS: $" + str(cash)
	BetLabel.text = "BET: $" + str(currentBet)
	
func change_bet(delta : int) -> void:
	if roundActive:
		return
	var cash = get_dollhair()
	if cash < 10:
		currentBet = cash
	else:
		currentBet = clamp(currentBet + delta, 10, cash)
	update_cash_ui()

func bet_all_in() -> void:
	if roundActive:
		return
	var cash = get_dollhair()
	if cash > 0:
		currentBet = cash
		update_cash_ui()
		set_status("ALL IN ($" + str(currentBet) + ")! Hit DEAL!", Color.YELLOW)

func build_deck() -> void:
	deck.clear()
	var ranks = ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]
	var suits = ["♠", "♥", "♦", "♣"]
	for s in suits:
		for r in ranks:
			deck.append({"rank": r, "suit": s})
	deck.shuffle()

func hand_value(hand : Array) -> int:
	var total := 0
	var aces := 0
	for card in hand:
		var r = card["rank"]
		if r in ["J", "Q", "K"]:
			total += 10
		elif r == "A":
			total += 11
			aces += 1
		else:
			total += int(r)
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1
	return total

func format_hand(hand : Array, hideSecond : bool = false) -> String:
	var out := ""
	for i in range(hand.size()):
		if hideSecond and i == 1:
			out += "[ ? ] "
		else:
			out += "[" + hand[i]["rank"] + hand[i]["suit"] + "] "
	return out.strip_edges()

func set_status(msg : String, col : Color) -> void:
	StatusLabel.text = msg
	StatusLabel.add_theme_color_override("font_color", col)

func set_buttons_state(playing : bool) -> void:
	roundActive = playing
	DealBtn.disabled = playing
	BetDownBtn.disabled = playing
	BetUpBtn.disabled = playing
	if AllInBtn:
		AllInBtn.disabled = playing
	HitBtn.disabled = !playing
	StandBtn.disabled = !playing
	if DoubleBtn:
		var canDouble = playing and playerHand.size() == 2 and get_dollhair() >= currentBet and currentBet > 0
		DoubleBtn.disabled = !canDouble

func start_round() -> void:
	var cash = get_dollhair()
	if cash <= 0:
		set_status("BROKE ($0)! Earn dollhairs from tasks first!", Color(1.0, 0.35, 0.35))
		return
	if currentBet > cash:
		currentBet = cash
	if currentBet <= 0:
		currentBet = min(10, cash)
	
	roundActive = true
	add_dollhair(-currentBet)
	build_deck()
	playerHand = [deck.pop_back(), deck.pop_back()]
	dealerHand = [deck.pop_back(), deck.pop_back()]
	
	set_buttons_state(true)
	refresh_table(true)
	set_status("Hit, Stand, or Double Down!", Color.WHITE)
	
	if hand_value(playerHand) == 21:
		var bjPay = int(ceil(currentBet * 2.5))
		end_round("NATURAL BLACKJACK! +$" + str(bjPay - currentBet), bjPay, true)

func hit_card() -> void:
	if !roundActive:
		return
	playerHand.append(deck.pop_back())
	set_buttons_state(true)
	refresh_table(true)
	
	var pVal = hand_value(playerHand)
	if pVal > 21:
		end_round("BUST (" + str(pVal) + ")! Lost $" + str(currentBet), 0, false)
	elif pVal == 21:
		stand_turn()

func double_down() -> void:
	if !roundActive or playerHand.size() != 2:
		return
	if get_dollhair() < currentBet:
		return
	add_dollhair(-currentBet)
	currentBet *= 2
	update_cash_ui()
	
	playerHand.append(deck.pop_back())
	refresh_table(true)
	
	if hand_value(playerHand) > 21:
		end_round("DOUBLE BUST! Lost $" + str(currentBet), 0, false)
	else:
		stand_turn()

func stand_turn() -> void:
	if !roundActive:
		return
	while hand_value(dealerHand) < 17:
		dealerHand.append(deck.pop_back())
	
	var pVal = hand_value(playerHand)
	var dVal = hand_value(dealerHand)
	
	if dVal > 21:
		end_round("DEALER BUSTS (" + str(dVal) + ")! +$" + str(currentBet), currentBet * 2, true)
	elif pVal > dVal:
		end_round("YOU WIN (" + str(pVal) + " vs " + str(dVal) + ")! +$" + str(currentBet), currentBet * 2, true)
	elif pVal == dVal:
		end_round("PUSH (" + str(pVal) + ")! Bet returned.", currentBet, true)
	else:
		end_round("DEALER WINS (" + str(dVal) + " vs " + str(pVal) + ")! -$" + str(currentBet), 0, false)

func end_round(msg : String, payout : int, won : bool) -> void:
	set_buttons_state(false)
	refresh_table(false)
	if payout > 0:
		add_dollhair(payout)
	var col = Color(0.35, 1.0, 0.45) if won else Color(1.0, 0.35, 0.35)
	set_status(msg, col)

func refresh_table(hideDealer : bool) -> void:
	PlayerCards.text = format_hand(playerHand)
	PlayerLabel.text = "YOUR HAND: " + str(hand_value(playerHand))
	if hideDealer:
		DealerCards.text = format_hand(dealerHand, true)
		DealerLabel.text = "DEALER: ?"
	else:
		DealerCards.text = format_hand(dealerHand, false)
		DealerLabel.text = "DEALER: " + str(hand_value(dealerHand))
