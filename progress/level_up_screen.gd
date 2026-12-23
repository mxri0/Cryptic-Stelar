extends CanvasLayer

@onready var buttons := $Dim/Box/Options.get_children()

var pending : = 0
var options: Array[LevelOption] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	get_tree().paused = false
	RunProgress.leveled_up.connect(_on_level_up)
	for i in buttons.size():
		buttons[i].pressed.connect(_choose.bind(i))

func _on_level_up(_level: int) -> void:
	pending += 1
	if not visible:
		_show_options()
			
			
			
func _show_options() -> void:
	var level = RunProgress.level - pending + 1
	options = UpgradePool.roll(RunProgress.config.option_count, level)
	if options.is_empty():
		_close()
		return
	for i in buttons.size():
		var b: Button = buttons[i]
		b.visible = i < options.size()
		if b.visible:
			b.text = options[i].title + "\n" + options[i].text
	show()
	get_tree().paused = true
			
			
func  _choose(i: int) -> void:
	if i >= options.size():
		return	
	options[i].apply.call()
	pending -= 1
	if pending > 0:
		_show_options()
	else:
		_close()	
		
func _close() -> void:
	pending = 0
	hide()
	get_tree().paused = false	
	
func _input(event: InputEvent) -> void:
	if not visible:
		return
	for i in options.size():
		if event.is_action_pressed("power_%d" % (i + 1)):
			_choose(i)
			get_viewport().set_input_as_handled()
			return				
				
