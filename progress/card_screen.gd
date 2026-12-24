extends CanvasLayer

@onready var title: Label = $Dim/Box/Title
@onready var buttons = $Dim/Box/Options.get_children()

var actions = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	for i in buttons.size():
		buttons[i].pressed.connect(press.bind(i))
	show_start()

func show_start() -> void:
	var found = []
	for card in RunProgress.config.cards:
		if String(card.id) in SaveData.cards:
			found.append(card)
	if found.is_empty():
		return

	clear()
	title.text = "Alege cartea"
	if SaveData.died:
		title.text = "Ai murit. Alege cartea"
	for card in found:
		add_button(card.display_name, pick.bind(card))
	open()

func show_boss() -> void:
	var pool = []
	for card in RunProgress.config.cards:
		if not CardManager.owns(card):
			pool.append(card)
	if pool.is_empty():
		return

	clear()
	title.text = "Alege o carte"
	while actions.size() < 3 and pool.size() > 0:
		var card = random_card(pool)
		pool.erase(card)
		add_button(card.display_name, pick.bind(card))
	open()
	
func show_replace(new_card: CardData) -> void:
	clear()
	title.text = "Replace a book whit " + new_card.display_name + "?"
	for i in CardManager.MAX_SLOTS:
		var card = CardManager.get_card(i)
		add_button(card.data.display_name, replace.bind(i, new_card))
	add_button("no thanks" , close)
	
func pick(card: CardData) -> void:
	if CardManager.has_free_slot():
		CardManager.add_card(card)
		close()
	else:
		show_replace(card)
	
func replace(slot: int, card: CardData) -> void:
	CardManager.replace_card(slot, card)
	close()

func random_card(pool: Array) -> CardData:
	var total = 0.0
	for card in pool:
		total += card.weight

	var number = randf() * total
	for card in pool:
		number -= card.weight
		if number <= 0.0:
			return card

	return pool.back()

func add_button(text: String, action: Callable) -> void:
	if actions.size() >= buttons.size():
		return
	var button = buttons[actions.size()]
	button.text = text
	button.show()
	actions.append(action)

func press(i: int) -> void:
	actions[i].call()

func clear() -> void:
	actions.clear()
	for button in buttons:
		button.hide()

func open() -> void:
	show()
	get_tree().paused = true

func close() -> void:
	hide()
	get_tree().paused = false
