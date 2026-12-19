extends CanvasLayer

signal host_steam(difficulty: int)
signal join_steam(code: String)
signal host_direct
signal join_direct(address: String)
signal practice(difficulty: int)
signal reroll
signal cycle_difficulty
signal start_race
signal leave_lobby
signal close_results

var root: Control
var panel: PanelContainer
var status: Label
var body: Label
var code_edit: LineEdit
var ip_edit: LineEdit
var results: Label
var close_button: Button
var hud: Label

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 12
	panel.offset_top = 12
	panel.offset_right = -12
	panel.offset_bottom = -12
	root.add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	scroll.add_child(box)

	box.add_child(_label("ASH RACE", 16))
	status = _label("", 11)
	box.add_child(status)
	body = _label("", 11)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(body)

	code_edit = LineEdit.new()
	code_edit.placeholder_text = "Lobby code"
	code_edit.max_length = 5
	box.add_child(code_edit)

	ip_edit = LineEdit.new()
	ip_edit.placeholder_text = "Host IP for direct join"
	box.add_child(ip_edit)

	box.add_child(_button("Host Steam lobby", func(): host_steam.emit(_difficulty_from_ui())))
	box.add_child(_button("Join Steam lobby", func(): join_steam.emit(code_edit.text.strip_edges().to_upper())))
	box.add_child(_button("Host direct lobby", func(): host_direct.emit()))
	box.add_child(_button("Join direct lobby", func(): join_direct.emit(ip_edit.text.strip_edges())))
	box.add_child(_button("Practice this difficulty", func(): practice.emit(_difficulty_from_ui())))
	box.add_child(_button("Change difficulty", func(): cycle_difficulty.emit()))
	box.add_child(_button("Reroll seed", func(): reroll.emit()))
	box.add_child(_button("Start race", func(): start_race.emit()))
	box.add_child(_button("Leave", func(): leave_lobby.emit()))

	results = _label("", 12)
	results.visible = false
	results.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(results)

	close_button = _button("Close results", func(): close_results.emit())
	close_button.visible = false
	box.add_child(close_button)

	hud = _label("", 12)
	hud.position = Vector2(8, 8)
	hud.visible = false
	root.add_child(hud)

	visible = false

func show_menu(status_text: String, body_text: String) -> void:
	visible = true
	panel.visible = true
	hud.visible = false
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	status.text = status_text
	body.text = body_text
	results.visible = false
	close_button.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func show_hud(text: String) -> void:
	visible = true
	panel.visible = false
	hud.visible = true
	hud.text = text
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_results(text: String) -> void:
	visible = true
	panel.visible = true
	hud.visible = false
	results.visible = true
	results.text = text
	close_button.visible = true
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func hide_all() -> void:
	visible = false

func _difficulty_from_ui() -> int:
	return int(get_meta("difficulty", 1))

func set_difficulty(difficulty: int) -> void:
	set_meta("difficulty", difficulty)

func _label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(0.93, 0.86, 0.74))
	return label

func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(callback)
	return button
