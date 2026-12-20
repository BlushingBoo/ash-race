extends CanvasLayer

signal host_steam(difficulty: int)
signal join_steam(code: String)
signal host_direct
signal join_direct(address: String)
signal practice(difficulty: int)
signal reroll
signal cycle_difficulty
signal toggle_team_mode
signal lives_changed(lives: int)
signal toggle_role
signal toggle_team
signal start_race
signal invite_steam_friends
signal disconnect_lobby
signal leave_lobby
signal return_to_lobby
signal spectate_requested
signal close_results
signal back_requested

var hud_root: Control
var hud: Label

var toast_label: Label
var _toast_timer := 0.0
var _toast_duration := 4.0

var finish_banner: PanelContainer
var finish_banner_label: Label
var _finish_banner_timer := 0.0
var _finish_banner_duration := 5.5

var spectator_hint: PanelContainer
var spectator_hint_label: Label

var scorecard_panel: PanelContainer
var scorecard_title: Label
var scorecard_teams: Label
var scorecard_rows_box: VBoxContainer
var scorecard_footer: Label

var progress_graph: Control

var menu_panel: PanelContainer
var lobby_box: VBoxContainer
var results_box: VBoxContainer
var status: Label
var body: Label
var code_edit: LineEdit
var ip_edit: LineEdit
var mode_button: Button
var lives_spin: SpinBox
var role_button: Button
var team_button: Button
var invite_button: Button
var leave_lobby_button: Button
var results_title: Label
var results: Label
var results_return_lobby_button: Button
var results_close_button: Button

var _bold_font: Font = null

static func format_time(seconds: float) -> String:
	var s := maxf(seconds, 0.0)
	var total_cs := int(floor(s * 100.0 + 0.5))
	var cs := total_cs % 100
	var total_s := total_cs / 100
	var sec := total_s % 60
	var mins := (total_s / 60) % 60
	var hrs := total_s / 3600
	return "%02d:%02d:%02d.%02d" % [hrs, mins, sec, cs]

static func ordinal(rank: int) -> String:
	if rank <= 0:
		return "-"
	var mod100 := rank % 100
	if mod100 >= 11 and mod100 <= 13:
		return "%dth" % rank
	match rank % 10:
		1:
			return "%dst" % rank
		2:
			return "%dnd" % rank
		3:
			return "%drd" % rank
		_:
			return "%dth" % rank

func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists("res://Fonts/Beholden/Beholden-Bold.ttf"):
		_bold_font = load("res://Fonts/Beholden/Beholden-Bold.ttf")

	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)

	hud = Label.new()
	hud.position = Vector2(10, 44)
	hud.add_theme_font_size_override("font_size", 12)
	hud.add_theme_color_override("font_color", Color(0.95, 0.86, 0.7))
	hud.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	hud.add_theme_constant_override("shadow_offset_x", 1)
	hud.add_theme_constant_override("shadow_offset_y", 1)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.visible = false
	hud_root.add_child(hud)

	# Top-center finisher announcement banner.
	finish_banner = PanelContainer.new()
	finish_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	finish_banner.offset_left = -220
	finish_banner.offset_top = 12
	finish_banner.offset_right = 220
	finish_banner.offset_bottom = 44
	finish_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fb_style := StyleBoxFlat.new()
	fb_style.bg_color = Color(0.06, 0.04, 0.025, 0.84)
	fb_style.border_color = Color(0.92, 0.72, 0.34, 0.78)
	fb_style.set_border_width_all(1)
	fb_style.set_corner_radius_all(3)
	fb_style.set_content_margin_all(6)
	finish_banner.add_theme_stylebox_override("panel", fb_style)
	finish_banner.visible = false
	finish_banner_label = Label.new()
	finish_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _bold_font:
		finish_banner_label.add_theme_font_override("font", _bold_font)
	finish_banner_label.add_theme_font_size_override("font_size", 13)
	finish_banner_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	finish_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	finish_banner.add_child(finish_banner_label)
	hud_root.add_child(finish_banner)

	# Unified centered notification toast for both checkpoint triggers AND ember health pickups.
	toast_label = Label.new()
	toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_label.offset_left = -260
	toast_label.offset_top = 56
	toast_label.offset_right = 260
	toast_label.offset_bottom = 86
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _bold_font:
		toast_label.add_theme_font_override("font", _bold_font)
	toast_label.add_theme_font_size_override("font_size", 14)
	toast_label.add_theme_color_override("font_color", Color(0.90, 0.98, 0.96, 1.0))
	toast_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	toast_label.add_theme_constant_override("shadow_offset_x", 1)
	toast_label.add_theme_constant_override("shadow_offset_y", 1)
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_label.visible = false
	hud_root.add_child(toast_label)

	# Spectate controls hint bar along bottom center.
	spectator_hint = PanelContainer.new()
	spectator_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	spectator_hint.offset_left = -310
	spectator_hint.offset_top = -36
	spectator_hint.offset_right = 310
	spectator_hint.offset_bottom = -10
	spectator_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh_style := StyleBoxFlat.new()
	sh_style.bg_color = Color(0.04, 0.03, 0.025, 0.72)
	sh_style.set_corner_radius_all(3)
	sh_style.set_content_margin_all(4)
	spectator_hint.add_theme_stylebox_override("panel", sh_style)
	spectator_hint.visible = false
	spectator_hint_label = Label.new()
	spectator_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spectator_hint_label.add_theme_font_size_override("font_size", 11)
	spectator_hint_label.add_theme_color_override("font_color", Color(0.92, 0.86, 0.76))
	spectator_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spectator_hint.add_child(spectator_hint_label)
	hud_root.add_child(spectator_hint)

	# Hold-Tab semi-transparent centered scorecard overlay.
	scorecard_panel = PanelContainer.new()
	scorecard_panel.set_anchors_preset(Control.PRESET_CENTER)
	scorecard_panel.offset_left = -280
	scorecard_panel.offset_top = -150
	scorecard_panel.offset_right = 280
	scorecard_panel.offset_bottom = 150
	scorecard_panel.custom_minimum_size = Vector2(560, 0)
	scorecard_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sc_style := StyleBoxFlat.new()
	sc_style.bg_color = Color(0.035, 0.028, 0.022, 0.80)
	sc_style.border_color = Color(0.78, 0.58, 0.32, 0.60)
	sc_style.set_border_width_all(1)
	sc_style.set_corner_radius_all(4)
	sc_style.set_content_margin_all(10)
	scorecard_panel.add_theme_stylebox_override("panel", sc_style)
	scorecard_panel.visible = false

	var sc_vbox := VBoxContainer.new()
	sc_vbox.add_theme_constant_override("separation", 4)
	sc_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scorecard_panel.add_child(sc_vbox)

	scorecard_title = _label("ASH RACE SCORECARD", 13)
	scorecard_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _bold_font:
		scorecard_title.add_theme_font_override("font", _bold_font)
	sc_vbox.add_child(scorecard_title)

	scorecard_teams = _label("", 12)
	scorecard_teams.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scorecard_teams.visible = false
	sc_vbox.add_child(scorecard_teams)

	var sep1 := HSeparator.new()
	sep1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc_vbox.add_child(sep1)

	scorecard_rows_box = VBoxContainer.new()
	scorecard_rows_box.add_theme_constant_override("separation", 2)
	scorecard_rows_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc_vbox.add_child(scorecard_rows_box)

	var sep2 := HSeparator.new()
	sep2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc_vbox.add_child(sep2)

	scorecard_footer = _label("Spectators: 0", 11)
	scorecard_footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scorecard_footer.add_theme_color_override("font_color", Color(0.76, 0.74, 0.70))
	sc_vbox.add_child(scorecard_footer)
	hud_root.add_child(scorecard_panel)

	# Right-side vertical descent progress graph (toggled with M).
	progress_graph = ProgressGraphControl.new()
	progress_graph.name = "ProgressGraph"
	progress_graph.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	progress_graph.offset_left = -142
	progress_graph.offset_top = -190
	progress_graph.offset_right = -12
	progress_graph.offset_bottom = 190
	progress_graph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_graph.setup(_bold_font)
	progress_graph.visible = false
	hud_root.add_child(progress_graph)

	# Lobby / Results menu panel.
	menu_panel = PanelContainer.new()
	menu_panel.visible = false
	menu_panel.custom_minimum_size = Vector2(310, 320)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.03, 0.025, 0.96)
	style.border_color = Color(0.65, 0.48, 0.28, 0.55)
	style.set_border_width_all(1)
	style.set_content_margin_all(8)
	menu_panel.add_theme_stylebox_override("panel", style)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(310, 320)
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
	mode_button = _button("Mode: Free-For-All", func(): toggle_team_mode.emit())
	lobby_box.add_child(mode_button)

	var lives_row := HBoxContainer.new()
	lives_row.add_theme_constant_override("separation", 6)
	var lives_lbl := _label("Lives (0 = unlimited):", 11)
	lives_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lives_spin = SpinBox.new()
	lives_spin.min_value = 0
	lives_spin.max_value = 99
	lives_spin.step = 1
	lives_spin.rounded = true
	lives_spin.value = 0
	lives_spin.custom_minimum_size = Vector2(72, 0)
	lives_spin.value_changed.connect(func(v: float): lives_changed.emit(clampi(int(round(v)), 0, 99)))
	lives_row.add_child(lives_lbl)
	lives_row.add_child(lives_spin)
	lobby_box.add_child(lives_row)

	role_button = _button("Role: Climber", func(): toggle_role.emit())
	lobby_box.add_child(role_button)
	team_button = _button("Team: Ember", func(): toggle_team.emit())
	team_button.visible = false
	lobby_box.add_child(team_button)
	lobby_box.add_child(_button("Reroll seed", func(): reroll.emit()))
	lobby_box.add_child(_button("Start race", func(): start_race.emit()))
	invite_button = _button("Invite Steam friends", func(): invite_steam_friends.emit())
	invite_button.visible = false
	lobby_box.add_child(invite_button)
	leave_lobby_button = _button("Leave lobby", func(): disconnect_lobby.emit())
	leave_lobby_button.visible = false
	lobby_box.add_child(leave_lobby_button)
	lobby_box.add_child(_button("Back", func(): back_requested.emit()))

	results_box = VBoxContainer.new()
	results_box.visible = false
	results_box.add_theme_constant_override("separation", 6)
	stack.add_child(results_box)
	results_title = _label("RACE RESULTS", 14)
	results_box.add_child(results_title)
	results = _label("", 11)
	results.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	results_box.add_child(results)
	results_box.add_child(_button("Spectate", func(): spectate_requested.emit()))
	results_return_lobby_button = _button("Return to lobby", func(): return_to_lobby.emit())
	results_return_lobby_button.visible = false
	results_box.add_child(results_return_lobby_button)
	results_close_button = _button("Back to menu", func(): close_results.emit())
	results_box.add_child(results_close_button)

func update_lobby_controls(is_team_mode: bool, role: String, team: int, lives: int = 0, can_edit_rules: bool = true, can_invite_steam: bool = false, is_in_lobby: bool = false) -> void:
	if mode_button:
		mode_button.text = "Mode: Teams" if is_team_mode else "Mode: Free-For-All"
	if lives_spin:
		var clamped := clampi(lives, 0, 99)
		if int(round(lives_spin.value)) != clamped:
			lives_spin.set_value_no_signal(float(clamped))
		lives_spin.editable = can_edit_rules
	if role_button:
		role_button.text = "Role: Spectator" if role == "spectator" else "Role: Climber"
	if team_button:
		team_button.visible = is_team_mode and role != "spectator"
		team_button.text = "Team: Ash" if team == 1 else "Team: Ember"
	if invite_button:
		invite_button.visible = can_invite_steam
	if leave_lobby_button:
		leave_lobby_button.visible = is_in_lobby

func show_menu(status_text: String, body_text: String) -> void:
	visible = true
	hud.visible = false
	scorecard_panel.visible = false
	spectator_hint.visible = false
	if progress_graph:
		progress_graph.visible = false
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

func show_results(text: String, heading: String = "RACE RESULTS", in_lobby: bool = false) -> void:
	visible = true
	hud.visible = false
	scorecard_panel.visible = false
	if progress_graph:
		progress_graph.visible = false
	menu_panel.visible = true
	lobby_box.visible = false
	results_box.visible = true
	if results_title:
		results_title.text = heading
	if results_return_lobby_button:
		results_return_lobby_button.visible = in_lobby
	if results_close_button:
		results_close_button.text = "Leave lobby" if in_lobby else "Back to menu"
	results.text = text
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func set_spectator_hint(show: bool, text: String = "") -> void:
	spectator_hint.visible = show
	if show:
		spectator_hint_label.text = text

func set_progress_graph(show: bool, total_depth: float = 2500.0, checkpoint_depths: Array = [], entries: Array = [], is_team_mode: bool = false) -> void:
	if progress_graph == null:
		return
	progress_graph.visible = show
	if not show:
		return
	progress_graph.update_data(total_depth, checkpoint_depths, entries, is_team_mode)

func set_scorecard(show: bool, title_text: String = "", team_text: String = "", rows: Array = [], footer_text: String = "") -> void:
	scorecard_panel.visible = show
	if not show:
		return
	scorecard_title.text = title_text
	if team_text != "":
		scorecard_teams.visible = true
		scorecard_teams.text = team_text
	else:
		scorecard_teams.visible = false
	for c in scorecard_rows_box.get_children():
		c.queue_free()
	if rows.is_empty():
		scorecard_rows_box.add_child(_label("No active climbers", 11))
	else:
		var has_pts := false
		for row in rows:
			if String(row.get("points", "")) != "":
				has_pts = true
				break
		var hdr := HBoxContainer.new()
		hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr.add_theme_constant_override("separation", 10)
		var hdr_col := Color(0.68, 0.64, 0.58)
		var h_player := _label("  Player", 10)
		h_player.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h_player.add_theme_color_override("font_color", hdr_col)
		var h_cp := _label("Checkpoint", 10)
		h_cp.custom_minimum_size = Vector2(88, 0)
		h_cp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h_cp.add_theme_color_override("font_color", hdr_col)
		var h_prog := _label("Depth", 10)
		h_prog.custom_minimum_size = Vector2(148, 0)
		h_prog.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h_prog.add_theme_color_override("font_color", hdr_col)
		hdr.add_child(h_player)
		hdr.add_child(h_cp)
		hdr.add_child(h_prog)
		if has_pts:
			var h_pts := _label("Pts", 10)
			h_pts.custom_minimum_size = Vector2(54, 0)
			h_pts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			h_pts.add_theme_color_override("font_color", hdr_col)
			hdr.add_child(h_pts)
		scorecard_rows_box.add_child(hdr)

		for row in rows:
			var h := HBoxContainer.new()
			h.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_theme_constant_override("separation", 10)
			var col: Color = row.get("color", Color(0.93, 0.86, 0.74))
			var left := _label(String(row.get("left", "")), 11)
			left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			left.add_theme_color_override("font_color", col)
			var cp := _label(String(row.get("checkpoint", "0m")), 11)
			cp.custom_minimum_size = Vector2(88, 0)
			cp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			cp.add_theme_color_override("font_color", row.get("checkpoint_color", Color(0.76, 0.88, 0.88)))
			var right := _label(String(row.get("right", "")), 11)
			right.custom_minimum_size = Vector2(148, 0)
			right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			right.add_theme_color_override("font_color", col)
			h.add_child(left)
			h.add_child(cp)
			h.add_child(right)
			if has_pts:
				var pts := _label(String(row.get("points", "")), 11)
				pts.custom_minimum_size = Vector2(54, 0)
				pts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				pts.add_theme_color_override("font_color", col)
				h.add_child(pts)
			scorecard_rows_box.add_child(h)
	scorecard_footer.text = footer_text

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_timer = 0.0
			toast_label.visible = false
		else:
			var elapsed := _toast_duration - _toast_timer
			var alpha := 1.0
			if elapsed < 0.22:
				alpha = clampf(elapsed / 0.22, 0.0, 1.0)
			elif _toast_timer < 0.85:
				alpha = clampf(_toast_timer / 0.85, 0.0, 1.0)
			toast_label.modulate = Color(1.0, 1.0, 1.0, alpha)

	if _finish_banner_timer > 0.0:
		_finish_banner_timer -= delta
		if _finish_banner_timer <= 0.0:
			_finish_banner_timer = 0.0
			finish_banner.visible = false
		else:
			var elapsed := _finish_banner_duration - _finish_banner_timer
			var alpha := 1.0
			if elapsed < 0.25:
				alpha = clampf(elapsed / 0.25, 0.0, 1.0)
			elif _finish_banner_timer < 1.0:
				alpha = clampf(_finish_banner_timer / 1.0, 0.0, 1.0)
			finish_banner.modulate = Color(1.0, 1.0, 1.0, alpha)

func show_toast(text: String, color: Color = Color(0.90, 0.98, 0.96, 1.0)) -> void:
	visible = true
	toast_label.text = text
	toast_label.add_theme_color_override("font_color", color)
	toast_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	toast_label.visible = true
	_toast_timer = _toast_duration

func show_checkpoint_message(text: String) -> void:
	show_toast(text, Color(0.90, 0.98, 0.96, 1.0))

func show_finish_announcement(text: String, color: Color = Color(1.0, 0.88, 0.55, 1.0)) -> void:
	visible = true
	finish_banner_label.text = text
	finish_banner_label.add_theme_color_override("font_color", color)
	finish_banner.modulate = Color(1.0, 1.0, 1.0, 1.0)
	finish_banner.visible = true
	_finish_banner_timer = _finish_banner_duration

func hide_all() -> void:
	menu_panel.visible = false
	hud.visible = false
	scorecard_panel.visible = false
	spectator_hint.visible = false
	if progress_graph:
		progress_graph.visible = false
	toast_label.visible = false
	finish_banner.visible = false
	_toast_timer = 0.0
	_finish_banner_timer = 0.0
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


class ProgressGraphControl extends Control:
	const TEAM_RING_COLORS := [Color(1.0, 0.56, 0.34, 0.95), Color(0.55, 0.80, 1.0, 0.95)]

	var _font: Font = null
	var _bg_style: StyleBoxFlat = null
	var _total_depth: float = 2500.0
	var _checkpoint_depths: Array = []
	var _entries: Array = []
	var _team_mode: bool = false

	func setup(bold_font: Font) -> void:
		_font = bold_font if bold_font != null else ThemeDB.fallback_font
		_bg_style = StyleBoxFlat.new()
		_bg_style.bg_color = Color(0.03, 0.025, 0.02, 0.52)
		_bg_style.border_color = Color(0.68, 0.50, 0.30, 0.30)
		_bg_style.set_border_width_all(1)
		_bg_style.set_corner_radius_all(4)

	func update_data(total_depth: float, checkpoint_depths: Array, entries: Array, is_team_mode: bool) -> void:
		_total_depth = maxf(1.0, total_depth)
		_checkpoint_depths = checkpoint_depths
		_entries = entries
		_team_mode = is_team_mode
		queue_redraw()

	func _draw() -> void:
		var f: Font = _font if _font != null else ThemeDB.fallback_font
		var w := size.x
		var h := size.y
		if w <= 10.0 or h <= 40.0:
			return

		if _bg_style != null:
			draw_style_box(_bg_style, Rect2(Vector2.ZERO, size))

		var track_x := w - 18.0
		var track_top := 24.0
		var track_bottom := h - 30.0
		var track_h := maxf(20.0, track_bottom - track_top)

		# Top / bottom captions.
		_draw_text_shadow(f, Vector2(6.0, 15.0), "START", HORIZONTAL_ALIGNMENT_LEFT, w - 24.0, 9, Color(0.76, 0.72, 0.66, 0.85))
		_draw_text_shadow(f, Vector2(6.0, track_bottom + 14.0), "FINISH %dm" % int(round(_total_depth)), HORIZONTAL_ALIGNMENT_LEFT, w - 12.0, 9, Color(0.96, 0.80, 0.44, 0.90))
		_draw_text_shadow(f, Vector2(0.0, h - 5.0), "M toggle", HORIZONTAL_ALIGNMENT_CENTER, w, 9, Color(0.62, 0.58, 0.52, 0.65))

		# Spine rail background.
		draw_rect(Rect2(track_x - 1.5, track_top, 3.0, track_h), Color(0.22, 0.19, 0.16, 0.85), true)

		# Leader progress fill along spine.
		var max_ratio := 0.0
		for e in _entries:
			var d := _total_depth if bool(e.get("finished", false)) else float(e.get("depth", 0.0))
			max_ratio = maxf(max_ratio, clampf(d / _total_depth, 0.0, 1.0))
		if max_ratio > 0.001:
			draw_rect(Rect2(track_x - 1.5, track_top, 3.0, track_h * max_ratio), Color(0.78, 0.58, 0.32, 0.42), true)

		# Checkpoint tick marks along spine.
		for raw_cp in _checkpoint_depths:
			var cp_r := clampf(float(raw_cp) / _total_depth, 0.0, 1.0)
			var cy := track_top + cp_r * track_h
			draw_line(Vector2(track_x - 5.0, cy), Vector2(track_x + 5.0, cy), Color(0.45, 0.86, 0.82, 0.55), 1.5, true)

		# Start & finish end caps.
		draw_line(Vector2(track_x - 6.0, track_top), Vector2(track_x + 6.0, track_top), Color(0.74, 0.70, 0.64, 0.75), 1.5, true)
		draw_line(Vector2(track_x - 7.0, track_bottom), Vector2(track_x + 7.0, track_bottom), Color(0.98, 0.78, 0.34, 0.95), 2.5, true)

		if _entries.is_empty():
			return

		# Build sortable marker list with exact spine Y positions.
		var items: Array = []
		for e in _entries:
			var is_fin := bool(e.get("finished", false))
			var is_out := bool(e.get("conceded", false)) or bool(e.get("forfeited", false))
			var d := _total_depth if is_fin else float(e.get("depth", 0.0))
			var ratio := clampf(d / _total_depth, 0.0, 1.0)
			var dot_y := track_top + ratio * track_h
			var raw_name := String(e.get("name", "Climber"))
			if raw_name.length() > 10:
				raw_name = raw_name.substr(0, 8) + "..."
			var prefix := ""
			if is_fin:
				prefix = "#%d " % int(e.get("place", 1))
			elif bool(e.get("local", false)):
				prefix = "> "
			items.append({
				"entry": e,
				"dot_y": dot_y,
				"label_y": dot_y,
				"label": prefix + raw_name,
				"is_fin": is_fin,
				"is_out": is_out,
				"local": bool(e.get("local", false)),
			})

		items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if absf(float(a["dot_y"]) - float(b["dot_y"])) > 0.25:
				return float(a["dot_y"]) < float(b["dot_y"])
			return int(a["entry"].get("place", 99)) < int(b["entry"].get("place", 99))
		)

		# De-overlap label Y positions cleanly so clustered players remain legible.
		var n := items.size()
		var min_gap := minf(13.0, track_h / maxf(1.0, float(n)))
		for i in range(1, n):
			if float(items[i]["label_y"]) < float(items[i - 1]["label_y"]) + min_gap:
				items[i]["label_y"] = float(items[i - 1]["label_y"]) + min_gap
		if float(items[n - 1]["label_y"]) > track_bottom:
			items[n - 1]["label_y"] = track_bottom
			for i in range(n - 2, -1, -1):
				if float(items[i]["label_y"]) > float(items[i + 1]["label_y"]) - min_gap:
					items[i]["label_y"] = float(items[i + 1]["label_y"]) - min_gap
		for i in range(n):
			items[i]["label_y"] = clampf(float(items[i]["label_y"]), track_top + 2.0, track_bottom)

		# Draw labels and leader lines first, then markers (local player on top).
		var label_width := track_x - 16.0
		for item in items:
			var e: Dictionary = item["entry"]
			var dot_y := float(item["dot_y"])
			var lbl_y := float(item["label_y"])
			var is_loc := bool(item["local"])
			var is_out := bool(item["is_out"])
			var is_fin := bool(item["is_fin"])
			var base_col: Color = e.get("color", Color(0.92, 0.86, 0.74))
			var team_idx := int(e.get("team", 0)) % 2
			var text_col: Color
			if is_out:
				text_col = Color(0.62, 0.58, 0.55, 0.78)
			elif is_loc:
				text_col = Color(1.0, 0.95, 0.72, 1.0)
			elif _team_mode:
				text_col = TEAM_RING_COLORS[team_idx]
			else:
				text_col = base_col.lerp(Color.WHITE, 0.25)
			if is_fin and not is_loc:
				text_col = Color(0.76, 0.98, 0.78, 0.95)

			if absf(lbl_y - dot_y) > 2.5:
				var line_col := Color(text_col.r, text_col.g, text_col.b, 0.35)
				draw_line(Vector2(track_x - 10.0, lbl_y), Vector2(track_x - 5.0, dot_y), line_col, 1.0, true)

			var fsize := 10 if is_loc else 9
			_draw_text_shadow(f, Vector2(4.0, lbl_y + 3.5), String(item["label"]), HORIZONTAL_ALIGNMENT_RIGHT, label_width, fsize, text_col)

		# Draw rival markers, then local player marker on top.
		for pass_local in [false, true]:
			for item in items:
				if bool(item["local"]) != pass_local:
					continue
				var e: Dictionary = item["entry"]
				var dot_y := float(item["dot_y"])
				var center := Vector2(track_x, dot_y)
				var base_col: Color = e.get("color", Color(0.92, 0.86, 0.74))
				var team_idx := int(e.get("team", 0)) % 2
				var is_out := bool(item["is_out"])
				var is_fin := bool(item["is_fin"])

				if is_out:
					var mcol := Color(0.68, 0.56, 0.54, 0.85)
					draw_line(center + Vector2(-3.2, -3.2), center + Vector2(3.2, 3.2), mcol, 1.6, true)
					draw_line(center + Vector2(-3.2, 3.2), center + Vector2(3.2, -3.2), mcol, 1.6, true)
					continue

				var radius := 5.2 if pass_local else 4.2
				draw_circle(center, radius + 1.2, Color(0.02, 0.02, 0.02, 0.90))
				draw_circle(center, radius, base_col)
				if pass_local:
					draw_arc(center, radius + 1.2, 0.0, TAU, 16, Color(1.0, 0.96, 0.80, 0.95), 1.4, true)
					# Small pointer chevron on the right of the spine so local player stands out instantly.
					var tip := Vector2(track_x + 7.0, dot_y)
					draw_polygon(PackedVector2Array([tip, tip + Vector2(4.5, -3.0), tip + Vector2(4.5, 3.0)]), PackedColorArray([Color(1.0, 0.95, 0.72, 0.95)]))
				elif is_fin:
					draw_arc(center, radius + 1.1, 0.0, TAU, 16, Color(0.98, 0.84, 0.36, 0.95), 1.3, true)
				elif _team_mode:
					draw_arc(center, radius + 1.1, 0.0, TAU, 16, TEAM_RING_COLORS[team_idx], 1.3, true)

	func _draw_text_shadow(f: Font, pos: Vector2, text: String, align: HorizontalAlignment, width: float, font_size: int, color: Color) -> void:
		draw_string(f, pos + Vector2(1.0, 1.0), text, align, width, font_size, Color(0.0, 0.0, 0.0, 0.85 * color.a))
		draw_string(f, pos, text, align, width, font_size, color)
