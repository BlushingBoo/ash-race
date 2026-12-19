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
var lobby_box: VBoxContainer
var results_box: VBoxContainer
var status: Label
var body: Label
var code_edit: LineEdit
var ip_edit: LineEdit
var results: Label
var hud: Label

func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.015, 0.012, 0.94)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 18
	panel.offset_top = 18
	panel.offset_right = -18
	panel.offset_bottom = -18
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.04, 0.035, 0.98)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)

	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(stack)

	lobby_box = VBoxContainer.new()
	lobby_box.add_theme_constant_override("separation", 4)
	stack.add_child(lobby_box)

	lobby_box.add_child(_label("ASH RACE", 16))
	status = _label("", 11)
	lobby_box.add_child(status)
	body = _label("", 11)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lobby_box.add_child(body)

	code_edit = LineEdit.new()
	code_edit.placeholder_text = "Lobby code"
	code_edit.max_length = 5
	lobby_box.add_child(code_edit)

	ip_edit = LineEdit.new()
	ip_edit.placeholder_text = "Host IP for direct join"
	lobby_box.add_child(ip_edit)

	lobby_box.add_child(_button("Host Steam lobby", func(): host_steam.emit(_difficulty_from_ui())))
	lobby_box.add_child(_button("Join Steam lobby", func(): join_steam.emit(code_edit.text.strip_edges().to_upper())))
	lobby_box.add_child(_button("Host direct lobby", func(): host_direct.emit()))
	lobby_box.add_child(_button("Join direct lobby", func(): join_direct.emit(ip_edit.text.strip_edges())))
	lobby_box.add_child(_button("Practice this difficulty", func(): practice.emit(_difficulty_from_ui())))
	lobby_box.add_child(_button("Change difficulty", func(): cycle_difficulty.emit()))
	lobby_box.add_child(_button("Reroll seed", func(): reroll.emit()))
	lobby_box.add_child(_button("Start race", func(): start_race.emit()))
	lobby_box.add_child(_button("Leave", func(): leave_lobby.emit()))

	results_box = VBoxContainer.new()
	results_box.visible = false
	results_box.add_theme_constant_override("separation", 8)
	stack.add_child(results_box)
	results_box.add_child(_label("RACE RESULTS", 16))
	results = _label("", 12)
	results.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	results_box.add_child(results)
	results_box.add_child(_button("Back to menu", func(): close_results.emit()))

	hud = _label("", 12)
	hud.position = Vector2(8, 8)
	hud.visible = false
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud)

	visible = false

func show_menu(status_text: String, body_text: String) -> void:
	visible = true
	panel.visible = true
	lobby_box.visible = true
	results_box.visible = false
	hud.visible = false
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	status.text = status_text
	body.text = body_text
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
	lobby_box.visible = false
	results_box.visible = true
	hud.visible = false
	results.text = text
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func hide_all() -> void:
	visible = false

func menu_open() -> bool:
	return visible and panel.visible

func _difficulty_from_ui() -> int:
	return int(get_meta("difficulty", 1))

func set_difficulty(difficulty: int) -> void:
	set_meta("difficulty", difficulty)

func _label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(0.93, 0.86, 0.74))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 22)
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.pressed.connect(callback)
	return button
