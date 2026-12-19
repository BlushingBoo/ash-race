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
signal back_requested

var hud_root: Control
var hud: Label
var checkpoint_toast: Label
var _toast_timer := 0.0
var _toast_duration := 4.0
var menu_panel: PanelContainer
var lobby_box: VBoxContainer
var results_box: VBoxContainer
var status: Label
var body: Label
var code_edit: LineEdit
var ip_edit: LineEdit
var results: Label

func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS

	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)

	hud = Label.new()
	hud.position = Vector2(10, 44)
	hud.add_theme_font_size_override("font_size", 12)
	hud.add_theme_color_override("font_color", Color(0.95, 0.86, 0.7))
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.visible = false
	hud_root.add_child(hud)

	checkpoint_toast = Label.new()
	checkpoint_toast.position = Vector2(10, 90)
	if ResourceLoader.exists("res://Fonts/Beholden/Beholden-Bold.ttf"):
		checkpoint_toast.add_theme_font_override("font", load("res://Fonts/Beholden/Beholden-Bold.ttf"))
	checkpoint_toast.add_theme_font_size_override("font_size", 13)
	checkpoint_toast.add_theme_color_override("font_color", Color(0.90, 0.98, 0.96, 1.0))
	checkpoint_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	checkpoint_toast.visible = false
	hud_root.add_child(checkpoint_toast)

	menu_panel = PanelContainer.new()
	menu_panel.visible = false
	menu_panel.custom_minimum_size = Vector2(280, 240)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.03, 0.025, 0.96)
	style.set_content_margin_all(8)
	menu_panel.add_theme_stylebox_override("panel", style)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(280, 240)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_panel.add_child(scroll)

	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(stack)

	lobby_box = VBoxContainer.new()
	lobby_box.add_theme_constant_override("separation", 3)
	stack.add_child(lobby_box)
	lobby_box.add_child(_label("ASH RACE", 14))
	status = _label("", 11)
	lobby_box.add_child(status)
	body = _label("", 10)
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
	lobby_box.add_child(_button("Back", func(): back_requested.emit()))

	results_box = VBoxContainer.new()
	results_box.visible = false
	results_box.add_theme_constant_override("separation", 6)
	stack.add_child(results_box)
	results_box.add_child(_label("RACE RESULTS", 14))
	results = _label("", 11)
	results.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	results_box.add_child(results)
	results_box.add_child(_button("Back to menu", func(): close_results.emit()))

func show_menu(status_text: String, body_text: String) -> void:
	visible = true
	hud.visible = false
	menu_panel.visible = true
	lobby_box.visible = true
	results_box.visible = false
	status.text = status_text
	body.text = body_text
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func show_hud(text: String) -> void:
	visible = true
	menu_panel.visible = false
	hud.visible = true
	hud.text = text
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_results(text: String) -> void:
	visible = true
	hud.visible = false
	menu_panel.visible = true
	lobby_box.visible = false
	results_box.visible = true
	results.text = text
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(delta: float) -> void:
	if _toast_timer <= 0.0:
		return
	_toast_timer -= delta
	if _toast_timer <= 0.0:
		_toast_timer = 0.0
		checkpoint_toast.visible = false
		return
	var elapsed := _toast_duration - _toast_timer
	var alpha := 1.0
	if elapsed < 0.25:
		alpha = clampf(elapsed / 0.25, 0.0, 1.0)
	elif _toast_timer < 0.9:
		alpha = clampf(_toast_timer / 0.9, 0.0, 1.0)
	checkpoint_toast.modulate = Color(1.0, 1.0, 1.0, alpha)

func show_checkpoint_message(text: String) -> void:
	visible = true
	checkpoint_toast.text = text
	checkpoint_toast.modulate = Color(1.0, 1.0, 1.0, 0.0)
	checkpoint_toast.visible = true
	_toast_timer = _toast_duration

func hide_all() -> void:
	menu_panel.visible = false
	hud.visible = false
	checkpoint_toast.visible = false
	_toast_timer = 0.0
	visible = false

func menu_open() -> bool:
	return menu_panel.visible

func attach_menu(host: Node) -> void:
	if menu_panel.get_parent() != host:
		if menu_panel.get_parent():
			menu_panel.get_parent().remove_child(menu_panel)
		host.add_child(menu_panel)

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
	button.pressed.connect(callback)
	return button
