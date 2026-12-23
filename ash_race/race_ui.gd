extends CanvasLayer

signal host_steam(difficulty: int)
signal join_steam(code: String)
signal host_direct
signal join_direct(address: String)
signal practice(difficulty: int)
signal reroll
signal seed_changed(seed_text: String)
signal difficulty_selected(difficulty: int)
signal length_selected(length_id: int)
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
signal challenge_preset_selected(kind: String)
signal challenge_tab_selected(kind: String)
signal challenge_period_step(delta: int)
signal challenge_scope_selected(scope: String)
signal challenge_refresh
signal challenge_quick_start(kind: String)
signal challenge_closed
signal pb_upload_confirmed
signal pb_upload_declined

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
var scorecard_timer: TabularTimerControl
var scorecard_teams: Label
var scorecard_rows_box: VBoxContainer
var scorecard_footer: Label

var progress_graph: Control

var rank_badge: HBoxContainer
var rank_num_label: Label
var rank_suf_label: Label
var rank_total_label: Label
var _last_displayed_rank: int = -1
var _rank_pop_timer: float = 0.0
const RANK_POP_DURATION := 0.26

var depth_hud: VBoxContainer
var depth_current_label: Label
var depth_checkpoint_label: Label

var top_right_hud: VBoxContainer
var timer_label: TabularTimerControl
var lives_deaths_label: Label

var menu_panel: PanelContainer
var lobby_box: Control
var results_box: Control
var status: Label
var body: Label
var code_edit: LineEdit
var ip_edit: LineEdit
var seed_edit: LineEdit
var reroll_button: Button
var difficulty_buttons: Dictionary = {}
var length_buttons: Dictionary = {}
var challenge_preset_buttons: Dictionary = {}
var challenge_panel: PanelContainer
var challenge_tab_buttons: Dictionary = {}
var challenge_prev_button: Button
var challenge_next_button: Button
var challenge_scope_buttons: Dictionary = {}
var challenge_meta_label: Label
var challenge_status_label: Label
var challenge_rows_box: VBoxContainer
var challenge_start_button: Button
var _active_challenge_tab: String = "daily"
var pb_prompt_overlay: ColorRect
var pb_prompt_title: Label
var pb_prompt_body: Label
var pb_upload_button: Button
var pb_decline_button: Button
var mode_button: Button
var lives_slider: HSlider
var lives_value_label: Label
var rules_hint_label: Label
var leaderboard_warning_label: Label
var role_button: Button
var team_row: HBoxContainer
var team_button: Button
var steam_host_button: Button
var steam_join_button: Button
var direct_host_button: Button
var direct_join_button: Button
var invite_button: Button
var leave_lobby_button: Button
var nav_hint_label: Label
var back_nav_button: Button
var start_nav_button: Button
var results_title: Label
var results: Label
var results_spectate_button: Button
var results_return_lobby_button: Button
var results_close_button: Button

var _bold_font: Font = null
var _main_theme: Theme = null
var _is_in_lobby: bool = false
var _can_start_lobby: bool = false

static func format_time(seconds: float) -> String:
	var s := maxf(seconds, 0.0)
	var total_cs := int(floor(s * 100.0 + 0.5))
	var cs := total_cs % 100
	var total_s := total_cs / 100
	var sec := total_s % 60
	var mins := (total_s / 60) % 60
	var hrs := total_s / 3600
	return "%02d:%02d:%02d.%02d" % [hrs, mins, sec, cs]

static func ordinal_suffix(rank: int) -> String:
	if rank <= 0:
		return ""
	var mod100 := rank % 100
	if mod100 >= 11 and mod100 <= 13:
		return "th"
	match rank % 10:
		1:
			return "st"
		2:
			return "nd"
		3:
			return "rd"
		_:
			return "th"

static func ordinal(rank: int) -> String:
	if rank <= 0:
		return "-"
	return "%d%s" % [rank, ordinal_suffix(rank)]

func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists("res://Fonts/Beholden/Beholden-Bold.ttf"):
		_bold_font = load("res://Fonts/Beholden/Beholden-Bold.ttf")
	if ResourceLoader.exists("res://ui/main_theme.tres"):
		_main_theme = load("res://ui/main_theme.tres")

	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)

	hud = Label.new()
	hud.position = Vector2(194, 8)
	hud.add_theme_font_size_override("font_size", 10)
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

	# Spectate controls hint bar along bottom center (compact so every hint fits comfortably at 640x360).
	spectator_hint = PanelContainer.new()
	spectator_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	spectator_hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	spectator_hint.offset_left = -220
	spectator_hint.offset_top = -30
	spectator_hint.offset_right = 220
	spectator_hint.offset_bottom = -8
	spectator_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh_style := StyleBoxFlat.new()
	sh_style.bg_color = Color(0.04, 0.03, 0.025, 0.76)
	sh_style.set_corner_radius_all(3)
	sh_style.content_margin_left = 8
	sh_style.content_margin_right = 8
	sh_style.content_margin_top = 3
	sh_style.content_margin_bottom = 3
	spectator_hint.add_theme_stylebox_override("panel", sh_style)
	spectator_hint.visible = false
	spectator_hint_label = Label.new()
	spectator_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spectator_hint_label.add_theme_font_size_override("font_size", 10)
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

	var sc_hdr_row := HBoxContainer.new()
	sc_hdr_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sc_hdr_row.add_theme_constant_override("separation", 4)
	sc_hdr_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc_vbox.add_child(sc_hdr_row)

	scorecard_title = _label("ASH RACE SCORECARD", 13)
	scorecard_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _bold_font:
		scorecard_title.add_theme_font_override("font", _bold_font)
	sc_hdr_row.add_child(scorecard_title)

	scorecard_timer = TabularTimerControl.new()
	scorecard_timer.name = "ScorecardTimer"
	scorecard_timer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scorecard_timer.setup(
		_bold_font if _bold_font else ThemeDB.fallback_font,
		13,
		Color(0.95, 0.86, 0.7, 1.0),
		Color(0.0, 0.0, 0.0, 0.0),
		0,
		Color(0.0, 0.0, 0.0, 0.8),
		Vector2(1.0, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT
	)
	scorecard_timer.text = "00:00:00.00"
	scorecard_timer.visible = false
	sc_hdr_row.add_child(scorecard_timer)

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

	# Minimal right-side vertical descent progress track (toggled with M).
	progress_graph = ProgressGraphControl.new()
	progress_graph.name = "ProgressGraph"
	progress_graph.anchor_left = 1.0
	progress_graph.anchor_right = 1.0
	progress_graph.anchor_top = 0.21
	progress_graph.anchor_bottom = 0.79
	progress_graph.offset_left = -34
	progress_graph.offset_top = 0
	progress_graph.offset_right = -6
	progress_graph.offset_bottom = 0
	progress_graph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_graph.visible = false
	hud_root.add_child(progress_graph)

	# Mario Kart-style prominent personal placement badge in the bottom-right corner.
	rank_badge = HBoxContainer.new()
	rank_badge.name = "RankBadge"
	rank_badge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	rank_badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	rank_badge.grow_vertical = Control.GROW_DIRECTION_BEGIN
	rank_badge.offset_left = -56
	rank_badge.offset_top = -56
	rank_badge.offset_right = -12
	rank_badge.offset_bottom = -6
	rank_badge.alignment = BoxContainer.ALIGNMENT_END
	rank_badge.add_theme_constant_override("separation", 1)
	rank_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rank_badge.visible = false

	rank_num_label = Label.new()
	rank_num_label.text = "1"
	if _bold_font:
		rank_num_label.add_theme_font_override("font", _bold_font)
	rank_num_label.add_theme_font_size_override("font_size", 42)
	rank_num_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.24, 1.0))
	rank_num_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.015, 0.96))
	rank_num_label.add_theme_constant_override("outline_size", 6)
	rank_num_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
	rank_num_label.add_theme_constant_override("shadow_offset_x", 2)
	rank_num_label.add_theme_constant_override("shadow_offset_y", 2)
	rank_num_label.size_flags_vertical = Control.SIZE_SHRINK_END
	rank_num_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rank_badge.add_child(rank_num_label)

	var rank_side := VBoxContainer.new()
	rank_side.alignment = BoxContainer.ALIGNMENT_CENTER
	rank_side.add_theme_constant_override("separation", -2)
	rank_side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rank_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rank_badge.add_child(rank_side)

	rank_suf_label = Label.new()
	rank_suf_label.text = "st"
	if _bold_font:
		rank_suf_label.add_theme_font_override("font", _bold_font)
	rank_suf_label.add_theme_font_size_override("font_size", 17)
	rank_suf_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.24, 1.0))
	rank_suf_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.015, 0.96))
	rank_suf_label.add_theme_constant_override("outline_size", 4)
	rank_suf_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	rank_suf_label.add_theme_constant_override("shadow_offset_x", 1)
	rank_suf_label.add_theme_constant_override("shadow_offset_y", 2)
	rank_suf_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rank_side.add_child(rank_suf_label)

	rank_total_label = Label.new()
	rank_total_label.text = "/1"
	if _bold_font:
		rank_total_label.add_theme_font_override("font", _bold_font)
	rank_total_label.add_theme_font_size_override("font_size", 11)
	rank_total_label.add_theme_color_override("font_color", Color(0.76, 0.72, 0.66, 0.92))
	rank_total_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.015, 0.92))
	rank_total_label.add_theme_constant_override("outline_size", 3)
	rank_total_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rank_side.add_child(rank_total_label)

	hud_root.add_child(rank_badge)

	# Bottom-left climber depth (yellow) and checkpoint depth (blue), matching Tab scorecard colors.
	depth_hud = VBoxContainer.new()
	depth_hud.name = "DepthHud"
	depth_hud.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	depth_hud.grow_horizontal = Control.GROW_DIRECTION_END
	depth_hud.grow_vertical = Control.GROW_DIRECTION_BEGIN
	depth_hud.offset_left = 10
	depth_hud.offset_top = -46
	depth_hud.offset_right = 150
	depth_hud.offset_bottom = -8
	depth_hud.alignment = BoxContainer.ALIGNMENT_END
	depth_hud.add_theme_constant_override("separation", -2)
	depth_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depth_hud.visible = false

	depth_current_label = Label.new()
	depth_current_label.text = "0m"
	if _bold_font:
		depth_current_label.add_theme_font_override("font", _bold_font)
	depth_current_label.add_theme_font_size_override("font_size", 21)
	depth_current_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.62, 1.0))
	depth_current_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.015, 0.96))
	depth_current_label.add_theme_constant_override("outline_size", 4)
	depth_current_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	depth_current_label.add_theme_constant_override("shadow_offset_x", 1)
	depth_current_label.add_theme_constant_override("shadow_offset_y", 2)
	depth_current_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depth_hud.add_child(depth_current_label)

	depth_checkpoint_label = Label.new()
	depth_checkpoint_label.text = "0m"
	if _bold_font:
		depth_checkpoint_label.add_theme_font_override("font", _bold_font)
	depth_checkpoint_label.add_theme_font_size_override("font_size", 13)
	depth_checkpoint_label.add_theme_color_override("font_color", Color(0.60, 0.88, 0.96, 1.0))
	depth_checkpoint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.04, 0.96))
	depth_checkpoint_label.add_theme_constant_override("outline_size", 3)
	depth_checkpoint_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.82))
	depth_checkpoint_label.add_theme_constant_override("shadow_offset_x", 1)
	depth_checkpoint_label.add_theme_constant_override("shadow_offset_y", 1)
	depth_checkpoint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depth_hud.add_child(depth_checkpoint_label)

	hud_root.add_child(depth_hud)

	# Top-right climber timer and lives (or deaths when lives are unlimited).
	top_right_hud = VBoxContainer.new()
	top_right_hud.name = "TopRightHud"
	top_right_hud.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right_hud.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	top_right_hud.grow_vertical = Control.GROW_DIRECTION_END
	top_right_hud.offset_left = -160
	top_right_hud.offset_top = 8
	top_right_hud.offset_right = -10
	top_right_hud.offset_bottom = 48
	top_right_hud.alignment = BoxContainer.ALIGNMENT_BEGIN
	top_right_hud.add_theme_constant_override("separation", 0)
	top_right_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right_hud.visible = false

	timer_label = TabularTimerControl.new()
	timer_label.name = "TimerLabel"
	timer_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_label.setup(
		_bold_font if _bold_font else ThemeDB.fallback_font,
		15,
		Color(0.96, 0.92, 0.84, 1.0),
		Color(0.03, 0.02, 0.015, 0.96),
		3,
		Color(0.0, 0.0, 0.0, 0.85),
		Vector2(1.0, 1.0)
	)
	timer_label.text = "00:00:00.00"
	top_right_hud.add_child(timer_label)

	lives_deaths_label = Label.new()
	lives_deaths_label.text = "DEATHS 0"
	lives_deaths_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if _bold_font:
		lives_deaths_label.add_theme_font_override("font", _bold_font)
	lives_deaths_label.add_theme_font_size_override("font_size", 12)
	lives_deaths_label.add_theme_color_override("font_color", Color(0.86, 0.80, 0.74, 1.0))
	lives_deaths_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.015, 0.96))
	lives_deaths_label.add_theme_constant_override("outline_size", 3)
	lives_deaths_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.82))
	lives_deaths_label.add_theme_constant_override("shadow_offset_x", 1)
	lives_deaths_label.add_theme_constant_override("shadow_offset_y", 1)
	lives_deaths_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right_hud.add_child(lives_deaths_label)

	hud_root.add_child(top_right_hud)

	# Lobby / Results menu panel (full-screen native Sandbox-style black screen in menu, compact overlay for in-race results).
	menu_panel = PanelContainer.new()
	menu_panel.visible = false
	menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	if _main_theme:
		menu_panel.theme = _main_theme
	var menu_bg_style := StyleBoxFlat.new()
	menu_bg_style.bg_color = Color(0.0, 0.0, 0.0, 1.0)
	menu_bg_style.set_content_margin_all(0)
	menu_panel.add_theme_stylebox_override("panel", menu_bg_style)

	var root_stack := Control.new()
	root_stack.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_panel.add_child(root_stack)

	# --- Full-screen Sandbox-style Ash Race Setup Screen ---
	var lobby_margin := MarginContainer.new()
	lobby_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	lobby_margin.add_theme_constant_override("margin_left", 24)
	lobby_margin.add_theme_constant_override("margin_top", 16)
	lobby_margin.add_theme_constant_override("margin_right", 24)
	lobby_margin.add_theme_constant_override("margin_bottom", 14)
	root_stack.add_child(lobby_margin)
	lobby_box = lobby_margin

	var lobby_root := VBoxContainer.new()
	lobby_root.add_theme_constant_override("separation", 8)
	lobby_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lobby_margin.add_child(lobby_root)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lobby_root.add_child(columns)

	# LEFT COLUMN: ASH RACE difficulty selector + RULES (Mode, Lives, Set Seed)
	var left_col := VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 6)
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 0.92
	columns.add_child(left_col)

	var title_lbl := _menu_label("ASH RACE", 20, Color(1.0, 0.0, 0.0, 1.0))
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	left_col.add_child(title_lbl)

	var pick_row := HBoxContainer.new()
	pick_row.add_theme_constant_override("separation", 14)
	pick_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_child(pick_row)

	var climb_col := VBoxContainer.new()
	climb_col.add_theme_constant_override("separation", 1)
	climb_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pick_row.add_child(climb_col)
	climb_col.add_child(_menu_label("DIFFICULTY", 12, Color(0.78, 0.74, 0.68, 1.0)))

	var length_col := VBoxContainer.new()
	length_col.add_theme_constant_override("separation", 1)
	length_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pick_row.add_child(length_col)
	length_col.add_child(_menu_label("LENGTH", 12, Color(0.78, 0.74, 0.68, 1.0)))

	var run_defs := [
		{"id": 1, "climb": "ASH", "length": "2500m"},
		{"id": 2, "climb": "NIGHTMARE", "length": "4000m"},
		{"id": 0, "climb": "CINDER", "length": "6000m"},
	]
	difficulty_buttons.clear()
	length_buttons.clear()
	for rdef in run_defs:
		var rid: int = int(rdef["id"])
		var climb_btn := _menu_button(String(rdef["climb"]), 13, func(): difficulty_selected.emit(rid), HORIZONTAL_ALIGNMENT_LEFT)
		climb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		climb_col.add_child(climb_btn)
		difficulty_buttons[rid] = climb_btn
		var length_btn := _menu_button(String(rdef["length"]), 13, func(): length_selected.emit(rid), HORIZONTAL_ALIGNMENT_LEFT)
		length_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		length_col.add_child(length_btn)
		length_buttons[rid] = length_btn

	var left_spacer := Control.new()
	left_spacer.custom_minimum_size = Vector2(0, 6)
	left_col.add_child(left_spacer)

	var rules_hdr := _menu_label("RULES", 17, Color(1.0, 1.0, 1.0, 1.0))
	left_col.add_child(rules_hdr)

	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 8)
	var mode_lbl := _menu_label("Mode", 12, Color(0.92, 0.92, 0.92, 1.0))
	mode_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_button = _menu_button("FREE-FOR-ALL", 12, func(): toggle_team_mode.emit(), HORIZONTAL_ALIGNMENT_RIGHT)
	mode_row.add_child(mode_lbl)
	mode_row.add_child(mode_button)
	left_col.add_child(mode_row)

	var lives_row := HBoxContainer.new()
	lives_row.add_theme_constant_override("separation", 8)
	var lives_lbl := _menu_label("Lives", 12, Color(0.92, 0.92, 0.92, 1.0))
	lives_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lives_value_label = _menu_label("Unlimited", 12, Color(1.0, 1.0, 1.0, 1.0))
	lives_value_label.custom_minimum_size = Vector2(62, 0)
	lives_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lives_slider = HSlider.new()
	lives_slider.min_value = 0
	lives_slider.max_value = 99
	lives_slider.step = 1
	lives_slider.rounded = true
	lives_slider.value = 0
	lives_slider.custom_minimum_size = Vector2(82, 18)
	lives_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lives_slider.value_changed.connect(func(v: float):
		var iv := clampi(int(round(v)), 0, 99)
		lives_value_label.text = "Unlimited" if iv <= 0 else str(iv)
		lives_changed.emit(iv)
	)
	lives_row.add_child(lives_lbl)
	lives_row.add_child(lives_value_label)
	lives_row.add_child(lives_slider)
	left_col.add_child(lives_row)

	var seed_row := HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 6)
	var seed_lbl := _menu_label("Seed", 12, Color(0.92, 0.92, 0.92, 1.0))
	seed_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_edit = _menu_line_edit("Random", 92, 10)
	seed_edit.text_changed.connect(func(t: String): seed_changed.emit(t))
	reroll_button = _menu_button("REROLL", 12, func(): reroll.emit(), HORIZONTAL_ALIGNMENT_RIGHT)
	seed_row.add_child(seed_lbl)
	seed_row.add_child(seed_edit)
	seed_row.add_child(reroll_button)
	left_col.add_child(seed_row)

	var challenge_row := HBoxContainer.new()
	challenge_row.add_theme_constant_override("separation", 6)
	var ch_lbl := _menu_label("Climb of", 12, Color(0.92, 0.92, 0.92, 1.0))
	ch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	challenge_row.add_child(ch_lbl)
	challenge_preset_buttons.clear()
	for cdef in [
		{"kind": "daily", "label": "DAY"},
		{"kind": "weekly", "label": "WEEK"},
		{"kind": "monthly", "label": "MONTH"},
	]:
		var ckind: String = String(cdef["kind"])
		var cbtn := _menu_button(String(cdef["label"]), 11, func(): challenge_preset_selected.emit(ckind), HORIZONTAL_ALIGNMENT_CENTER)
		challenge_row.add_child(cbtn)
		challenge_preset_buttons[ckind] = cbtn
	left_col.add_child(challenge_row)

	rules_hint_label = _menu_label("Leave seed blank to randomize on start.", 10, Color(0.62, 0.60, 0.58, 1.0))
	rules_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_col.add_child(rules_hint_label)

	leaderboard_warning_label = _menu_label("Note: Team Rush races cannot submit times to Steam leaderboards.", 10, Color(1.0, 0.68, 0.32, 1.0))
	leaderboard_warning_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	leaderboard_warning_label.visible = false
	left_col.add_child(leaderboard_warning_label)

	# RIGHT COLUMN: MULTIPLAYER (Role/Team, Steam, Direct, compact Lobby Roster)
	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 6)
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 1.08
	columns.add_child(right_col)

	var mp_hdr := _menu_label("MULTIPLAYER", 18, Color(1.0, 1.0, 1.0, 1.0))
	right_col.add_child(mp_hdr)

	var profile_row := HBoxContainer.new()
	profile_row.add_theme_constant_override("separation", 12)
	var role_lbl := _menu_label("Role", 12, Color(0.92, 0.92, 0.92, 1.0))
	role_button = _menu_button("CLIMBER", 12, func(): toggle_role.emit(), HORIZONTAL_ALIGNMENT_LEFT)
	profile_row.add_child(role_lbl)
	profile_row.add_child(role_button)

	team_row = HBoxContainer.new()
	team_row.add_theme_constant_override("separation", 6)
	var team_lbl := _menu_label("Team", 12, Color(0.92, 0.92, 0.92, 1.0))
	team_button = _menu_button("EMBER", 12, func(): toggle_team.emit(), HORIZONTAL_ALIGNMENT_LEFT)
	team_row.add_child(team_lbl)
	team_row.add_child(team_button)
	team_row.visible = false
	profile_row.add_child(team_row)
	right_col.add_child(profile_row)

	var steam_row := HBoxContainer.new()
	steam_row.add_theme_constant_override("separation", 6)
	var steam_lbl := _menu_label("Steam", 12, Color(0.92, 0.92, 0.92, 1.0))
	steam_lbl.custom_minimum_size = Vector2(44, 0)
	code_edit = _menu_line_edit("CODE", 56, 5)
	steam_join_button = _menu_button("JOIN", 12, func(): join_steam.emit(code_edit.text.strip_edges().to_upper()))
	steam_host_button = _menu_button("HOST", 12, func(): host_steam.emit(_difficulty_from_ui()))
	invite_button = _menu_button("INVITE", 12, func(): invite_steam_friends.emit())
	invite_button.visible = false
	steam_row.add_child(steam_lbl)
	steam_row.add_child(code_edit)
	steam_row.add_child(steam_join_button)
	steam_row.add_child(steam_host_button)
	steam_row.add_child(invite_button)
	right_col.add_child(steam_row)

	var direct_row := HBoxContainer.new()
	direct_row.add_theme_constant_override("separation", 6)
	var direct_lbl := _menu_label("Direct", 12, Color(0.92, 0.92, 0.92, 1.0))
	direct_lbl.custom_minimum_size = Vector2(44, 0)
	ip_edit = _menu_line_edit("Host IP", 112, 48)
	direct_join_button = _menu_button("JOIN", 12, func(): join_direct.emit(ip_edit.text.strip_edges()))
	direct_host_button = _menu_button("HOST", 12, func(): host_direct.emit())
	direct_row.add_child(direct_lbl)
	direct_row.add_child(ip_edit)
	direct_row.add_child(direct_join_button)
	direct_row.add_child(direct_host_button)
	right_col.add_child(direct_row)

	var roster_panel := PanelContainer.new()
	roster_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var roster_style := StyleBoxFlat.new()
	roster_style.bg_color = Color(0.04, 0.04, 0.04, 1.0)
	roster_style.border_color = Color(0.28, 0.28, 0.28, 0.9)
	roster_style.set_border_width_all(1)
	roster_style.set_content_margin_all(8)
	roster_panel.add_theme_stylebox_override("panel", roster_style)
	right_col.add_child(roster_panel)

	var roster_vbox := VBoxContainer.new()
	roster_vbox.add_theme_constant_override("separation", 4)
	roster_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	roster_panel.add_child(roster_vbox)

	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 6)
	status = _menu_label("", 11, Color(1.0, 0.35, 0.35, 1.0))
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	leave_lobby_button = _menu_button("LEAVE", 11, func(): disconnect_lobby.emit(), HORIZONTAL_ALIGNMENT_RIGHT)
	leave_lobby_button.visible = false
	status_row.add_child(status)
	status_row.add_child(leave_lobby_button)
	roster_vbox.add_child(status_row)

	var roster_scroll := ScrollContainer.new()
	roster_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	roster_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	roster_vbox.add_child(roster_scroll)

	body = _menu_label("", 10, Color(0.84, 0.82, 0.78, 1.0))
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	roster_scroll.add_child(body)

	# BOTTOM NAV BAR: BACK (left) and START / START RACE (right), matching native Sandbox menu
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 12)
	back_nav_button = _menu_button("BACK", 16, func(): back_requested.emit(), HORIZONTAL_ALIGNMENT_LEFT)
	nav_hint_label = _menu_label("SOLO PRACTICE", 10, Color(0.54, 0.52, 0.50, 1.0))
	nav_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	start_nav_button = _menu_button("START", 16, func(): _on_start_nav_pressed(), HORIZONTAL_ALIGNMENT_RIGHT)
	nav.add_child(back_nav_button)
	nav.add_child(nav_hint_label)
	nav.add_child(start_nav_button)
	lobby_root.add_child(nav)

	# --- Compact In-Race Results Overlay ---
	var results_margin := MarginContainer.new()
	results_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	results_margin.add_theme_constant_override("margin_left", 16)
	results_margin.add_theme_constant_override("margin_top", 14)
	results_margin.add_theme_constant_override("margin_right", 16)
	results_margin.add_theme_constant_override("margin_bottom", 14)
	results_margin.visible = false
	root_stack.add_child(results_margin)
	results_box = results_margin

	var results_vbox := VBoxContainer.new()
	results_vbox.add_theme_constant_override("separation", 8)
	results_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	results_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	results_margin.add_child(results_vbox)

	results_title = _menu_label("RACE RESULTS", 18, Color(1.0, 0.0, 0.0, 1.0))
	results_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	results_vbox.add_child(results_title)

	var results_scroll := ScrollContainer.new()
	results_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	results_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	results_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	results_vbox.add_child(results_scroll)

	results = _menu_label("", 11, Color(0.92, 0.90, 0.86, 1.0))
	results.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	results.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	results_scroll.add_child(results)

	var results_nav := HBoxContainer.new()
	results_nav.add_theme_constant_override("separation", 14)
	results_nav.alignment = BoxContainer.ALIGNMENT_CENTER
	results_spectate_button = _menu_button("SPECTATE", 13, func(): spectate_requested.emit())
	results_nav.add_child(results_spectate_button)
	results_return_lobby_button = _menu_button("LOBBY", 13, func(): return_to_lobby.emit())
	results_return_lobby_button.visible = false
	results_nav.add_child(results_return_lobby_button)
	results_close_button = _menu_button("BACK TO MENU", 13, func(): close_results.emit())
	results_nav.add_child(results_close_button)
	results_vbox.add_child(results_nav)

	# Dedicated Climb of the Day / Week / Month & Steam Leaderboards panel.
	challenge_panel = PanelContainer.new()
	challenge_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	challenge_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var ch_bg := StyleBoxFlat.new()
	ch_bg.bg_color = Color(0.0, 0.0, 0.0, 1.0)
	ch_bg.set_content_margin_all(0)
	challenge_panel.add_theme_stylebox_override("panel", ch_bg)
	challenge_panel.visible = false
	hud_root.add_child(challenge_panel)

	var ch_margin := MarginContainer.new()
	ch_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	ch_margin.add_theme_constant_override("margin_left", 24)
	ch_margin.add_theme_constant_override("margin_right", 24)
	ch_margin.add_theme_constant_override("margin_top", 14)
	ch_margin.add_theme_constant_override("margin_bottom", 14)
	challenge_panel.add_child(ch_margin)

	var ch_outer := VBoxContainer.new()
	ch_outer.add_theme_constant_override("separation", 6)
	ch_margin.add_child(ch_outer)

	var ch_title := _menu_label("CLIMB OF THE DAY / WEEK / MONTH", 18, Color(1.0, 0.0, 0.0, 1.0))
	ch_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ch_outer.add_child(ch_title)

	var ch_tabs := HBoxContainer.new()
	ch_tabs.add_theme_constant_override("separation", 10)
	ch_outer.add_child(ch_tabs)
	challenge_tab_buttons.clear()
	for tdef in [
		{"kind": "daily", "label": "DAY  •  2500m Ash"},
		{"kind": "weekly", "label": "WEEK  •  4000m Nightmare"},
		{"kind": "monthly", "label": "MONTH  •  6000m Cinder"},
	]:
		var tkind: String = String(tdef["kind"])
		var tbtn := _menu_button(String(tdef["label"]), 12, func(): challenge_tab_selected.emit(tkind), HORIZONTAL_ALIGNMENT_CENTER)
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ch_tabs.add_child(tbtn)
		challenge_tab_buttons[tkind] = tbtn

	var ch_meta_row := HBoxContainer.new()
	ch_meta_row.add_theme_constant_override("separation", 6)
	ch_outer.add_child(ch_meta_row)

	challenge_prev_button = _menu_button("<", 12, func(): challenge_period_step.emit(-1), HORIZONTAL_ALIGNMENT_CENTER)
	ch_meta_row.add_child(challenge_prev_button)

	challenge_meta_label = _menu_label("", 10, Color(0.86, 0.80, 0.72, 1.0))
	challenge_meta_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_meta_row.add_child(challenge_meta_label)

	challenge_next_button = _menu_button(">", 12, func(): challenge_period_step.emit(1), HORIZONTAL_ALIGNMENT_CENTER)
	ch_meta_row.add_child(challenge_next_button)

	challenge_scope_buttons.clear()
	for sdef in [
		{"scope": "global", "label": "GLOBAL"},
		{"scope": "friends", "label": "FRIENDS"},
		{"scope": "around", "label": "AROUND ME"},
	]:
		var sk: String = String(sdef["scope"])
		var sbtn := _menu_button(String(sdef["label"]), 11, func(): challenge_scope_selected.emit(sk), HORIZONTAL_ALIGNMENT_CENTER)
		ch_meta_row.add_child(sbtn)
		challenge_scope_buttons[sk] = sbtn
	var ch_refresh_btn := _menu_button("REFRESH", 11, func(): challenge_refresh.emit(), HORIZONTAL_ALIGNMENT_RIGHT)
	ch_meta_row.add_child(ch_refresh_btn)

	var ch_board_frame := PanelContainer.new()
	ch_board_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ch_frame_style := StyleBoxFlat.new()
	ch_frame_style.bg_color = Color(0.03, 0.03, 0.03, 1.0)
	ch_frame_style.border_color = Color(0.35, 0.35, 0.35, 0.8)
	ch_frame_style.set_border_width_all(1)
	ch_frame_style.set_content_margin_all(8)
	ch_board_frame.add_theme_stylebox_override("panel", ch_frame_style)
	ch_outer.add_child(ch_board_frame)

	var ch_scroll := ScrollContainer.new()
	ch_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ch_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_board_frame.add_child(ch_scroll)

	challenge_rows_box = VBoxContainer.new()
	challenge_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	challenge_rows_box.add_theme_constant_override("separation", 3)
	ch_scroll.add_child(challenge_rows_box)

	challenge_status_label = _menu_label("", 11, Color(0.76, 0.72, 0.66, 1.0))
	ch_outer.add_child(challenge_status_label)

	var ch_nav := HBoxContainer.new()
	ch_nav.add_theme_constant_override("separation", 12)
	ch_outer.add_child(ch_nav)
	var ch_back_btn := _menu_button("BACK", 16, func(): challenge_closed.emit(), HORIZONTAL_ALIGNMENT_LEFT)
	ch_nav.add_child(ch_back_btn)
	var ch_nav_spacer := Control.new()
	ch_nav_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_nav.add_child(ch_nav_spacer)
	challenge_start_button = _menu_button("QUICK START", 16, func(): challenge_quick_start.emit(_active_challenge_tab), HORIZONTAL_ALIGNMENT_RIGHT)
	ch_nav.add_child(challenge_start_button)
	# Explicit vertical focus links across the non-focusable leaderboard table so controller D-pad/stick flows cleanly.
	var first_scope_btn: Button = challenge_scope_buttons.get("global", null)
	for tbtn in challenge_tab_buttons.values():
		if tbtn is Button and challenge_prev_button != null:
			tbtn.focus_neighbor_bottom = tbtn.get_path_to(challenge_prev_button)
	challenge_prev_button.focus_neighbor_bottom = challenge_prev_button.get_path_to(ch_back_btn)
	challenge_next_button.focus_neighbor_bottom = challenge_next_button.get_path_to(ch_back_btn)
	for sbtn in challenge_scope_buttons.values():
		if sbtn is Button:
			sbtn.focus_neighbor_bottom = sbtn.get_path_to(challenge_start_button)
	ch_refresh_btn.focus_neighbor_bottom = ch_refresh_btn.get_path_to(challenge_start_button)
	ch_back_btn.focus_neighbor_right = ch_back_btn.get_path_to(challenge_start_button)
	challenge_start_button.focus_neighbor_left = challenge_start_button.get_path_to(ch_back_btn)
	ch_back_btn.focus_neighbor_top = ch_back_btn.get_path_to(challenge_prev_button)
	if first_scope_btn != null:
		challenge_start_button.focus_neighbor_top = challenge_start_button.get_path_to(first_scope_btn)

	# Modal PB Upload Confirmation Prompt (over results screen).
	pb_prompt_overlay = ColorRect.new()
	pb_prompt_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	pb_prompt_overlay.color = Color(0.0, 0.0, 0.0, 0.65)
	pb_prompt_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	pb_prompt_overlay.z_index = 100
	pb_prompt_overlay.visible = false
	hud_root.add_child(pb_prompt_overlay)

	var pb_panel := PanelContainer.new()
	pb_panel.set_anchors_preset(Control.PRESET_CENTER)
	pb_panel.offset_left = -205
	pb_panel.offset_top = -82
	pb_panel.offset_right = 205
	pb_panel.offset_bottom = 82
	var pb_sb := StyleBoxFlat.new()
	pb_sb.bg_color = Color(0.03, 0.03, 0.03, 0.97)
	pb_sb.border_color = Color(0.92, 0.72, 0.34, 0.95)
	pb_sb.set_border_width_all(2)
	pb_sb.set_content_margin_all(12)
	pb_panel.add_theme_stylebox_override("panel", pb_sb)
	pb_prompt_overlay.add_child(pb_panel)

	var pb_vb := VBoxContainer.new()
	pb_vb.add_theme_constant_override("separation", 8)
	pb_panel.add_child(pb_vb)

	pb_prompt_title = _menu_label("NEW PERSONAL BEST!", 15, Color(1.0, 0.88, 0.42, 1.0))
	pb_prompt_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pb_vb.add_child(pb_prompt_title)

	pb_prompt_body = _menu_label("", 11, Color(0.92, 0.88, 0.82, 1.0))
	pb_prompt_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pb_prompt_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pb_prompt_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pb_vb.add_child(pb_prompt_body)

	var pb_btns := HBoxContainer.new()
	pb_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	pb_btns.add_theme_constant_override("separation", 22)
	pb_vb.add_child(pb_btns)

	pb_upload_button = _menu_button("UPLOAD", 13, func(): pb_upload_confirmed.emit(), HORIZONTAL_ALIGNMENT_CENTER)
	pb_decline_button = _menu_button("DECLINE", 13, func(): pb_upload_declined.emit(), HORIZONTAL_ALIGNMENT_CENTER)
	pb_btns.add_child(pb_upload_button)
	pb_btns.add_child(pb_decline_button)
	pb_upload_button.focus_neighbor_left = pb_upload_button.get_path_to(pb_decline_button)
	pb_upload_button.focus_neighbor_right = pb_upload_button.get_path_to(pb_decline_button)
	pb_upload_button.focus_neighbor_top = pb_upload_button.get_path_to(pb_upload_button)
	pb_upload_button.focus_neighbor_bottom = pb_upload_button.get_path_to(pb_upload_button)
	pb_decline_button.focus_neighbor_left = pb_decline_button.get_path_to(pb_upload_button)
	pb_decline_button.focus_neighbor_right = pb_decline_button.get_path_to(pb_upload_button)
	pb_decline_button.focus_neighbor_top = pb_decline_button.get_path_to(pb_decline_button)
	pb_decline_button.focus_neighbor_bottom = pb_decline_button.get_path_to(pb_decline_button)

func _on_start_nav_pressed() -> void:
	if _is_in_lobby:
		start_race.emit()
	else:
		practice.emit(_difficulty_from_ui())

func set_seed_display(seed_text: String, editable: bool = true) -> void:
	if seed_edit == null:
		return
	seed_edit.editable = editable
	if not seed_edit.has_focus() and seed_edit.text != seed_text:
		seed_edit.text = seed_text
	if reroll_button:
		reroll_button.disabled = not editable

func get_seed_text() -> String:
	return seed_edit.text if seed_edit != null else ""

func update_lobby_controls(game_mode: int, difficulty_id: int, role: String, team: int, lives: int = 0, can_edit_rules: bool = true, can_invite_steam: bool = false, is_in_lobby: bool = false, has_custom_seed: bool = false, synced_seed: int = 0, length_id: int = -1, active_challenge: String = "") -> void:
	set_difficulty(difficulty_id)
	if length_id < 0:
		length_id = difficulty_id
	set_length(length_id)
	_is_in_lobby = is_in_lobby
	_can_start_lobby = is_in_lobby and can_edit_rules
	_paint_choice_buttons(difficulty_buttons, difficulty_id, can_edit_rules)
	_paint_choice_buttons(length_buttons, length_id, can_edit_rules)
	_paint_str_choice_buttons(challenge_preset_buttons, active_challenge, can_edit_rules)

	if mode_button:
		match game_mode:
			1:
				mode_button.text = "TEAMS"
			2:
				mode_button.text = "TEAM RUSH"
			_:
				mode_button.text = "FREE-FOR-ALL"
		mode_button.disabled = not can_edit_rules

	if lives_slider and lives_value_label:
		var clamped := clampi(lives, 0, 99)
		if int(round(lives_slider.value)) != clamped:
			lives_slider.set_value_no_signal(float(clamped))
		lives_slider.editable = can_edit_rules
		lives_value_label.text = "Unlimited" if clamped <= 0 else str(clamped)

	if seed_edit:
		seed_edit.editable = can_edit_rules
		if not can_edit_rules:
			seed_edit.text = str(synced_seed) if synced_seed > 0 else ""
		elif is_in_lobby and not has_custom_seed and not seed_edit.has_focus() and seed_edit.text.strip_edges() == "":
			seed_edit.placeholder_text = str(synced_seed) if synced_seed > 0 else "Random"
		else:
			seed_edit.placeholder_text = "Random"
	if reroll_button:
		reroll_button.disabled = not can_edit_rules

	if rules_hint_label:
		if game_mode == 2:
			rules_hint_label.text = "Team Rush: first team to the bottom wins. Shared checkpoints & lives."
		elif has_custom_seed:
			rules_hint_label.text = "Fixed seed active. Clear or click REROLL to change."
		else:
			rules_hint_label.text = "Leave seed blank to randomize on start."
	if leaderboard_warning_label:
		leaderboard_warning_label.visible = (game_mode == 2)

	if role_button:
		role_button.text = "SPECTATOR" if role == "spectator" else "CLIMBER"
	if team_row and team_button:
		team_row.visible = (game_mode != 0) and role != "spectator"
		team_button.text = "ASH" if team == 1 else "EMBER"
		team_button.add_theme_color_override("font_color", Color(0.55, 0.80, 1.0, 1.0) if team == 1 else Color(1.0, 0.56, 0.34, 1.0))
	if invite_button:
		invite_button.visible = can_invite_steam
	if leave_lobby_button:
		leave_lobby_button.visible = is_in_lobby
	if nav_hint_label:
		if not is_in_lobby:
			nav_hint_label.text = "SOLO RUN"
		elif can_edit_rules:
			nav_hint_label.text = "LOBBY HOST"
		else:
			nav_hint_label.text = "WAITING FOR HOST"
	if start_nav_button:
		start_nav_button.text = "START RACE" if is_in_lobby else "START"
		start_nav_button.disabled = is_in_lobby and not can_edit_rules

func show_menu(status_text: String, body_text: String) -> void:
	visible = true
	if challenge_panel:
		challenge_panel.visible = false
	hud.visible = false
	scorecard_panel.visible = false
	spectator_hint.visible = false
	if progress_graph:
		progress_graph.visible = false
	if rank_badge:
		rank_badge.visible = false
	if depth_hud:
		depth_hud.visible = false
	if top_right_hud:
		top_right_hud.visible = false
	var bg_full := StyleBoxFlat.new()
	bg_full.bg_color = Color(0.0, 0.0, 0.0, 1.0)
	bg_full.set_content_margin_all(0)
	menu_panel.add_theme_stylebox_override("panel", bg_full)
	menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_panel.offset_left = 0
	menu_panel.offset_top = 0
	menu_panel.offset_right = 0
	menu_panel.offset_bottom = 0
	menu_panel.visible = true
	lobby_box.visible = true
	results_box.visible = false
	status.text = status_text
	body.text = body_text
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func show_hud(text: String, show_text: bool = true) -> void:
	visible = true
	menu_panel.visible = false
	hud.visible = show_text
	hud.text = text
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_hud_visible(show_text: bool) -> void:
	hud.visible = show_text

func set_rank_badge(show: bool, rank: int = 0, total: int = 0, is_out: bool = false) -> void:
	if rank_badge == null:
		return
	var should_show := show and rank > 0 and not menu_panel.visible
	rank_badge.visible = should_show
	if not should_show:
		if not show:
			_last_displayed_rank = -1
		return
	rank_num_label.text = str(rank)
	rank_suf_label.text = ordinal_suffix(rank)
	rank_total_label.text = "/%d" % maxi(rank, total)
	var col: Color
	if is_out:
		col = Color(0.76, 0.44, 0.42, 0.94)
	elif rank == 1:
		col = Color(1.0, 0.84, 0.24, 1.0)
	elif rank == 2:
		col = Color(0.86, 0.91, 0.97, 1.0)
	elif rank == 3:
		col = Color(0.90, 0.56, 0.26, 1.0)
	else:
		col = Color(0.84, 0.80, 0.74, 1.0)
	rank_num_label.add_theme_color_override("font_color", col)
	rank_suf_label.add_theme_color_override("font_color", col)
	if _last_displayed_rank > 0 and _last_displayed_rank != rank:
		_rank_pop_timer = RANK_POP_DURATION
	_last_displayed_rank = rank

func set_climber_hud(show: bool, current_depth: float = 0.0, checkpoint_depth: float = 0.0, elapsed_time: float = 0.0, lives_limit: int = 0, used_deaths: int = 0, is_team_lives: bool = false) -> void:
	var should_show := show and not menu_panel.visible
	if depth_hud:
		depth_hud.visible = should_show
	if top_right_hud:
		top_right_hud.visible = should_show
	if not should_show:
		return
	if depth_current_label:
		depth_current_label.text = "%dm" % int(maxf(0.0, current_depth))
	if depth_checkpoint_label:
		depth_checkpoint_label.text = "%dm" % int(maxf(0.0, checkpoint_depth))
	if timer_label:
		timer_label.text = format_time(elapsed_time)
	if lives_deaths_label:
		if lives_limit > 0:
			var remaining := maxi(0, lives_limit - used_deaths)
			var prefix := "TEAM LIVES" if is_team_lives else "LIVES"
			lives_deaths_label.text = "%s %d/%d" % [prefix, remaining, lives_limit]
			var lcol: Color
			if remaining <= 0:
				lcol = Color(1.0, 0.38, 0.34, 1.0)
			elif remaining == 1:
				lcol = Color(1.0, 0.58, 0.34, 1.0)
			else:
				lcol = Color(0.96, 0.88, 0.72, 1.0)
			lives_deaths_label.add_theme_color_override("font_color", lcol)
		else:
			lives_deaths_label.text = "DEATHS %d" % maxi(0, used_deaths)
			lives_deaths_label.add_theme_color_override("font_color", Color(0.86, 0.80, 0.74, 1.0))

func show_results(text: String, heading: String = "RACE RESULTS", in_lobby: bool = false) -> void:
	visible = true
	hud.visible = false
	scorecard_panel.visible = false
	if progress_graph:
		progress_graph.visible = false
	if rank_badge:
		rank_badge.visible = false
	if depth_hud:
		depth_hud.visible = false
	if top_right_hud:
		top_right_hud.visible = false
	var bg_res := StyleBoxFlat.new()
	bg_res.bg_color = Color(0.02, 0.02, 0.02, 0.94)
	bg_res.border_color = Color(0.58, 0.0, 0.0, 0.9)
	bg_res.set_border_width_all(1)
	bg_res.set_content_margin_all(0)
	menu_panel.add_theme_stylebox_override("panel", bg_res)
	menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	menu_panel.offset_left = -210
	menu_panel.offset_top = -135
	menu_panel.offset_right = 210
	menu_panel.offset_bottom = 135
	menu_panel.visible = true
	lobby_box.visible = false
	results_box.visible = true
	if results_title:
		results_title.text = heading
	if results_spectate_button:
		results_spectate_button.visible = true
		results_spectate_button.disabled = false
	if results_return_lobby_button:
		results_return_lobby_button.visible = in_lobby
	if results_close_button:
		results_close_button.text = "LEAVE LOBBY" if in_lobby else "BACK TO MENU"
	if results_spectate_button and results_close_button:
		if in_lobby and results_return_lobby_button:
			results_spectate_button.focus_neighbor_left = results_spectate_button.get_path_to(results_close_button)
			results_spectate_button.focus_neighbor_right = results_spectate_button.get_path_to(results_return_lobby_button)
			results_return_lobby_button.focus_neighbor_left = results_return_lobby_button.get_path_to(results_spectate_button)
			results_return_lobby_button.focus_neighbor_right = results_return_lobby_button.get_path_to(results_close_button)
			results_close_button.focus_neighbor_left = results_close_button.get_path_to(results_return_lobby_button)
			results_close_button.focus_neighbor_right = results_close_button.get_path_to(results_spectate_button)
			results_return_lobby_button.focus_neighbor_top = results_return_lobby_button.get_path_to(results_return_lobby_button)
			results_return_lobby_button.focus_neighbor_bottom = results_return_lobby_button.get_path_to(results_return_lobby_button)
		else:
			results_spectate_button.focus_neighbor_left = results_spectate_button.get_path_to(results_close_button)
			results_spectate_button.focus_neighbor_right = results_spectate_button.get_path_to(results_close_button)
			results_close_button.focus_neighbor_left = results_close_button.get_path_to(results_spectate_button)
			results_close_button.focus_neighbor_right = results_close_button.get_path_to(results_spectate_button)
		results_spectate_button.focus_neighbor_top = results_spectate_button.get_path_to(results_spectate_button)
		results_spectate_button.focus_neighbor_bottom = results_spectate_button.get_path_to(results_spectate_button)
		results_close_button.focus_neighbor_top = results_close_button.get_path_to(results_close_button)
		results_close_button.focus_neighbor_bottom = results_close_button.get_path_to(results_close_button)
	results.text = text
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not pb_prompt_open():
		call_deferred("focus_results_default")

func set_spectator_hint(show: bool, text: String = "") -> void:
	spectator_hint.visible = show
	if show:
		spectator_hint_label.text = text

func set_progress_graph(show: bool, total_depth: float = 2500.0, checkpoint_depths: Array = [], entries: Array = [], is_team_mode: bool = false, local_cp_depth: float = -1.0, local_spectator_depth: float = -1.0) -> void:
	if progress_graph == null:
		return
	progress_graph.visible = show
	if not show:
		return
	progress_graph.update_data(total_depth, checkpoint_depths, entries, is_team_mode, local_cp_depth, local_spectator_depth)

func set_scorecard(show: bool, title_text: String = "", team_text: String = "", rows: Array = [], footer_text: String = "", timer_text: String = "") -> void:
	scorecard_panel.visible = show
	if not show:
		return
	scorecard_title.text = title_text
	if scorecard_timer:
		scorecard_timer.visible = timer_text != ""
		if timer_text != "":
			scorecard_timer.text = timer_text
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
		var h_dot_spacer := Control.new()
		h_dot_spacer.custom_minimum_size = Vector2(12, 12)
		h_dot_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr.add_child(h_dot_spacer)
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
			var dot := ColorDotControl.new()
			dot.custom_minimum_size = Vector2(12, 12)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.setup(row.get("dot_color", col), bool(row.get("local", false)))
			h.add_child(dot)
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

	if _rank_pop_timer > 0.0 and rank_badge:
		_rank_pop_timer = maxf(0.0, _rank_pop_timer - delta)
		var t := _rank_pop_timer / RANK_POP_DURATION
		var s := 1.0 + 0.28 * (t * t)
		rank_badge.pivot_offset = rank_badge.size * 0.5
		rank_badge.scale = Vector2(s, s)
	elif rank_badge and rank_badge.scale != Vector2.ONE:
		rank_badge.scale = Vector2.ONE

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
	if challenge_panel:
		challenge_panel.visible = false
	if pb_prompt_overlay:
		pb_prompt_overlay.visible = false
	hud.visible = false
	scorecard_panel.visible = false
	spectator_hint.visible = false
	if progress_graph:
		progress_graph.visible = false
	if rank_badge:
		rank_badge.visible = false
		rank_badge.scale = Vector2.ONE
	if depth_hud:
		depth_hud.visible = false
	if top_right_hud:
		top_right_hud.visible = false
	_last_displayed_rank = -1
	_rank_pop_timer = 0.0
	toast_label.visible = false
	finish_banner.visible = false
	_toast_timer = 0.0
	_finish_banner_timer = 0.0
	visible = false

func menu_open() -> bool:
	return menu_panel.visible or (challenge_panel != null and challenge_panel.visible)

func challenge_menu_open() -> bool:
	return challenge_panel != null and challenge_panel.visible

func pb_prompt_open() -> bool:
	return pb_prompt_overlay != null and pb_prompt_overlay.visible

func show_pb_upload_prompt(title_text: String, body_text: String) -> void:
	if pb_prompt_overlay == null:
		return
	visible = true
	if pb_prompt_title:
		pb_prompt_title.text = title_text
	if pb_prompt_body:
		pb_prompt_body.text = body_text
	if pb_prompt_overlay.get_parent() == hud_root:
		hud_root.move_child(pb_prompt_overlay, hud_root.get_child_count() - 1)
	pb_prompt_overlay.visible = true
	hud_root.mouse_filter = Control.MOUSE_FILTER_STOP
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if pb_upload_button:
		pb_upload_button.call_deferred("grab_focus")

func hide_pb_upload_prompt() -> void:
	if pb_prompt_overlay:
		pb_prompt_overlay.visible = false
	if not menu_open():
		hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_challenge_menu() -> void:
	visible = true
	menu_panel.visible = false
	hud.visible = false
	scorecard_panel.visible = false
	spectator_hint.visible = false
	if progress_graph:
		progress_graph.visible = false
	if rank_badge:
		rank_badge.visible = false
	if depth_hud:
		depth_hud.visible = false
	if top_right_hud:
		top_right_hud.visible = false
	if challenge_panel:
		challenge_panel.visible = true
	hud_root.mouse_filter = Control.MOUSE_FILTER_STOP
	call_deferred("focus_challenge_default")

func focus_lobby_default() -> void:
	if not menu_panel.visible or not lobby_box.visible:
		return
	var cur_diff := _difficulty_from_ui()
	var diff_btn: Button = difficulty_buttons.get(cur_diff, null)
	if diff_btn != null and diff_btn.visible and not diff_btn.disabled:
		diff_btn.grab_focus()
		return
	if role_button != null and role_button.visible and not role_button.disabled:
		role_button.grab_focus()
		return
	if back_nav_button != null and back_nav_button.visible:
		back_nav_button.grab_focus()

func focus_challenge_default() -> void:
	if not challenge_menu_open():
		return
	var tab_btn: Button = challenge_tab_buttons.get(_active_challenge_tab, null)
	if tab_btn != null and tab_btn.visible and not tab_btn.disabled:
		tab_btn.grab_focus()
		return
	if challenge_start_button != null and challenge_start_button.visible:
		challenge_start_button.grab_focus()

func focus_results_default() -> void:
	if not menu_panel.visible or not results_box.visible:
		return
	if results_return_lobby_button != null and results_return_lobby_button.visible:
		results_return_lobby_button.grab_focus()
	elif results_close_button != null and results_close_button.visible:
		results_close_button.grab_focus()
	elif results_spectate_button != null and results_spectate_button.visible:
		results_spectate_button.grab_focus()

func ensure_menu_focus() -> void:
	if challenge_menu_open():
		focus_challenge_default()
	elif menu_panel.visible and results_box.visible:
		focus_results_default()
	elif menu_panel.visible and lobby_box.visible:
		focus_lobby_default()

func update_challenge_menu(kind: String, scope: String, meta_text: String, status_text: String, entries: Array, can_next: bool = false, is_archived: bool = false) -> void:
	_active_challenge_tab = kind
	_paint_str_choice_buttons(challenge_tab_buttons, kind, true)
	_paint_str_choice_buttons(challenge_scope_buttons, scope, true)
	if challenge_next_button:
		challenge_next_button.disabled = not can_next
	if challenge_start_button:
		challenge_start_button.text = "PRACTICE SEED" if is_archived else "QUICK START"
	if challenge_meta_label:
		challenge_meta_label.text = meta_text
	if challenge_status_label:
		challenge_status_label.text = status_text
	if challenge_rows_box == null:
		return
	for c in challenge_rows_box.get_children():
		c.queue_free()
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	var h_col := Color(0.68, 0.64, 0.58)
	var h_rank := _label("#", 11)
	h_rank.custom_minimum_size = Vector2(44, 0)
	h_rank.add_theme_color_override("font_color", h_col)
	var h_name := _label("Climber", 11)
	h_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_name.add_theme_color_override("font_color", h_col)
	var h_time := _label("Time", 11)
	h_time.custom_minimum_size = Vector2(110, 0)
	h_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h_time.add_theme_color_override("font_color", h_col)
	hdr.add_child(h_rank)
	hdr.add_child(h_name)
	hdr.add_child(h_time)
	challenge_rows_box.add_child(hdr)
	if entries.is_empty():
		var empty_lbl := _label(status_text if status_text != "" else "No entries.", 11)
		empty_lbl.add_theme_color_override("font_color", Color(0.75, 0.72, 0.68))
		challenge_rows_box.add_child(empty_lbl)
		return
	for entry in entries:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var is_loc := bool(entry.get("local", false))
		var rcol := Color(1.0, 0.92, 0.48) if is_loc else Color(0.92, 0.88, 0.82)
		var r_lbl := _label("#%d" % int(entry.get("rank", 0)), 11)
		r_lbl.custom_minimum_size = Vector2(44, 0)
		r_lbl.add_theme_color_override("font_color", rcol)
		var n_lbl := _label(String(entry.get("name", "Climber")), 11)
		n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_lbl.add_theme_color_override("font_color", rcol)
		var t_ctrl := TabularTimerControl.new()
		t_ctrl.custom_minimum_size = Vector2(110, 16)
		t_ctrl.setup(
			_bold_font if _bold_font else ThemeDB.fallback_font,
			11,
			rcol,
			Color(0.0, 0.0, 0.0, 0.0),
			0,
			Color(0.0, 0.0, 0.0, 0.75),
			Vector2(1.0, 1.0),
			HORIZONTAL_ALIGNMENT_RIGHT
		)
		t_ctrl.text = format_time(float(int(entry.get("score_ms", 0))) / 1000.0)
		row.add_child(r_lbl)
		row.add_child(n_lbl)
		row.add_child(t_ctrl)
		challenge_rows_box.add_child(row)

func _paint_str_choice_buttons(buttons: Dictionary, selected_key: String, can_edit: bool) -> void:
	var sel_bg := StyleBoxFlat.new()
	sel_bg.bg_color = Color(0.58, 0.0, 0.0, 1.0)
	sel_bg.set_content_margin_all(2)
	sel_bg.content_margin_left = 4
	sel_bg.content_margin_right = 4
	var sel_focus_bg := sel_bg.duplicate()
	sel_focus_bg.border_color = Color(1.0, 0.92, 0.65, 1.0)
	sel_focus_bg.set_border_width_all(1)
	var empty_bg := StyleBoxEmpty.new()
	var focus_bg := StyleBoxFlat.new()
	focus_bg.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	focus_bg.border_color = Color(0.95, 0.25, 0.20, 0.95)
	focus_bg.set_border_width_all(1)
	focus_bg.set_content_margin_all(1)
	focus_bg.content_margin_left = 3
	focus_bg.content_margin_right = 3
	for raw_key in buttons.keys():
		var btn: Button = buttons[raw_key]
		var selected: bool = (selected_key != "" and String(raw_key) == selected_key)
		btn.disabled = not can_edit
		if selected:
			btn.add_theme_stylebox_override("normal", sel_bg)
			btn.add_theme_stylebox_override("hover", sel_bg)
			btn.add_theme_stylebox_override("pressed", sel_bg)
			btn.add_theme_stylebox_override("focus", sel_focus_bg)
			btn.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.0, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_focus_color", Color(1.0, 0.95, 0.80, 1.0))
			btn.add_theme_color_override("font_disabled_color", Color(0.0, 0.0, 0.0, 1.0))
		else:
			btn.add_theme_stylebox_override("normal", empty_bg)
			btn.add_theme_stylebox_override("hover", empty_bg)
			btn.add_theme_stylebox_override("pressed", empty_bg)
			btn.add_theme_stylebox_override("focus", focus_bg)
			btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.95, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_focus_color", Color(0.95, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.45, 0.45, 1.0))

func attach_menu(host: Node) -> void:
	if menu_panel.get_parent() != host:
		if menu_panel.get_parent():
			menu_panel.get_parent().remove_child(menu_panel)
		host.add_child(menu_panel)

func _difficulty_from_ui() -> int:
	return int(get_meta("difficulty", 1))

func set_difficulty(difficulty: int) -> void:
	set_meta("difficulty", difficulty)

func set_length(length_id: int) -> void:
	set_meta("length", length_id)

func _paint_choice_buttons(buttons: Dictionary, selected_id: int, can_edit: bool) -> void:
	var sel_bg := StyleBoxFlat.new()
	sel_bg.bg_color = Color(0.58, 0.0, 0.0, 1.0)
	sel_bg.set_content_margin_all(2)
	sel_bg.content_margin_left = 4
	sel_bg.content_margin_right = 4
	var sel_focus_bg := sel_bg.duplicate()
	sel_focus_bg.border_color = Color(1.0, 0.92, 0.65, 1.0)
	sel_focus_bg.set_border_width_all(1)
	var empty_bg := StyleBoxEmpty.new()
	var focus_bg := StyleBoxFlat.new()
	focus_bg.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	focus_bg.border_color = Color(0.95, 0.25, 0.20, 0.95)
	focus_bg.set_border_width_all(1)
	focus_bg.set_content_margin_all(1)
	focus_bg.content_margin_left = 3
	focus_bg.content_margin_right = 3
	for raw_id in buttons.keys():
		var btn: Button = buttons[raw_id]
		var selected: bool = int(raw_id) == selected_id
		btn.disabled = not can_edit
		if selected:
			btn.add_theme_stylebox_override("normal", sel_bg)
			btn.add_theme_stylebox_override("hover", sel_bg)
			btn.add_theme_stylebox_override("pressed", sel_bg)
			btn.add_theme_stylebox_override("focus", sel_focus_bg)
			btn.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.0, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_focus_color", Color(1.0, 0.95, 0.80, 1.0))
			btn.add_theme_color_override("font_disabled_color", Color(0.0, 0.0, 0.0, 1.0))
		else:
			btn.add_theme_stylebox_override("normal", empty_bg)
			btn.add_theme_stylebox_override("hover", empty_bg)
			btn.add_theme_stylebox_override("pressed", empty_bg)
			btn.add_theme_stylebox_override("focus", focus_bg)
			btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.95, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_focus_color", Color(0.95, 0.0, 0.0, 1.0))
			btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.45, 0.45, 1.0))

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

func _menu_label(text: String, size: int, color: Color = Color(1.0, 1.0, 1.0, 1.0)) -> Label:
	var label := Label.new()
	label.text = text
	if _bold_font:
		label.add_theme_font_override("font", _bold_font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _menu_button(text: String, size: int, callback: Callable, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = align
	button.focus_mode = Control.FOCUS_ALL
	if _main_theme:
		button.theme = _main_theme
	if _bold_font:
		button.add_theme_font_override("font", _bold_font)
	button.add_theme_font_size_override("font_size", size)
	var empty_sb := StyleBoxEmpty.new()
	empty_sb.content_margin_left = 3
	empty_sb.content_margin_right = 3
	empty_sb.content_margin_top = 1
	empty_sb.content_margin_bottom = 1
	var focus_sb := StyleBoxFlat.new()
	focus_sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	focus_sb.border_color = Color(0.95, 0.25, 0.20, 0.95)
	focus_sb.set_border_width_all(1)
	focus_sb.content_margin_left = 2
	focus_sb.content_margin_right = 2
	focus_sb.content_margin_top = 0
	focus_sb.content_margin_bottom = 0
	button.add_theme_stylebox_override("normal", empty_sb)
	button.add_theme_stylebox_override("hover", empty_sb)
	button.add_theme_stylebox_override("pressed", empty_sb)
	button.add_theme_stylebox_override("focus", focus_sb)
	button.add_theme_stylebox_override("disabled", empty_sb)
	button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	button.add_theme_color_override("font_hover_color", Color(0.95, 0.0, 0.0, 1.0))
	button.add_theme_color_override("font_focus_color", Color(0.95, 0.0, 0.0, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.85, 0.0, 0.0, 1.0))
	button.add_theme_color_override("font_disabled_color", Color(0.42, 0.42, 0.42, 1.0))
	button.pressed.connect(callback)
	return button

func _menu_line_edit(placeholder: String, min_width: float, max_len: int = 32) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.max_length = max_len
	edit.custom_minimum_size = Vector2(min_width, 20)
	if _bold_font:
		edit.add_theme_font_override("font", _bold_font)
	edit.add_theme_font_size_override("font_size", 11)
	edit.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	edit.add_theme_color_override("font_uneditable_color", Color(0.75, 0.72, 0.68, 1.0))
	edit.add_theme_color_override("font_placeholder_color", Color(0.46, 0.44, 0.42, 1.0))
	edit.add_theme_color_override("caret_color", Color(1.0, 0.0, 0.0, 1.0))
	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color(0.06, 0.06, 0.06, 1.0)
	normal_sb.border_color = Color(0.38, 0.38, 0.38, 1.0)
	normal_sb.set_border_width_all(1)
	normal_sb.content_margin_left = 4
	normal_sb.content_margin_right = 4
	normal_sb.content_margin_top = 1
	normal_sb.content_margin_bottom = 1
	var focus_sb := normal_sb.duplicate()
	focus_sb.border_color = Color(0.92, 0.0, 0.0, 1.0)
	edit.add_theme_stylebox_override("normal", normal_sb)
	edit.add_theme_stylebox_override("focus", focus_sb)
	edit.add_theme_stylebox_override("read_only", normal_sb)
	return edit


class TabularTimerControl extends Control:
	var _font: Font = null
	var _font_size: int = 15
	var _color: Color = Color(0.96, 0.92, 0.84, 1.0)
	var _outline_color: Color = Color(0.03, 0.02, 0.015, 0.96)
	var _outline_size: int = 3
	var _shadow_color: Color = Color(0.0, 0.0, 0.0, 0.85)
	var _shadow_offset: Vector2 = Vector2(1.0, 1.0)
	var _digit_w: float = 9.0
	var _colon_w: float = 5.0
	var _dot_w: float = 6.0
	var _ascent: float = 12.0
	var _height: float = 16.0
	var _align: int = HORIZONTAL_ALIGNMENT_RIGHT
	var _char_widths: Dictionary = {}

	var text: String = "00:00:00.00":
		set(value):
			if text == value:
				return
			text = value
			queue_redraw()

	func setup(p_font: Font, p_font_size: int, p_color: Color, p_outline_color: Color, p_outline_size: int, p_shadow_color: Color, p_shadow_offset: Vector2, p_align: int = HORIZONTAL_ALIGNMENT_RIGHT) -> void:
		_font = p_font
		_font_size = p_font_size
		_color = p_color
		_outline_color = p_outline_color
		_outline_size = p_outline_size
		_shadow_color = p_shadow_color
		_shadow_offset = p_shadow_offset
		_align = p_align
		_char_widths.clear()
		if _font == null:
			return
		var max_dw := 0.0
		for i in 10:
			var ch := str(i)
			var w := _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x
			_char_widths[ch] = w
			max_dw = maxf(max_dw, w)
		_digit_w = ceilf(max_dw)
		var cw_colon := _font.get_string_size(":", HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x
		var cw_dot := _font.get_string_size(".", HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x
		_char_widths[":"] = cw_colon
		_char_widths["."] = cw_dot
		_colon_w = ceilf(cw_colon)
		_dot_w = ceilf(cw_dot)
		_ascent = _font.get_ascent(_font_size)
		_height = ceilf(_font.get_height(_font_size))
		custom_minimum_size = Vector2(_digit_w * 8.0 + _colon_w * 2.0 + _dot_w + 4.0, _height)
		queue_redraw()

	func _slot_width(ch: String) -> float:
		if ch == ":":
			return _colon_w
		if ch == ".":
			return _dot_w
		if ch >= "0" and ch <= "9":
			return _digit_w
		if _font == null:
			return _digit_w
		return ceilf(_font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x)

	func _draw() -> void:
		if _font == null or text.is_empty():
			return
		var total_w := 0.0
		for i in text.length():
			total_w += _slot_width(text.substr(i, 1))
		var x := 0.0 if _align == HORIZONTAL_ALIGNMENT_LEFT else floorf(size.x - total_w)
		var y := floorf((size.y - _height) * 0.5 + _ascent)
		for i in text.length():
			var ch := text.substr(i, 1)
			var sw := _slot_width(ch)
			var cw: float = float(_char_widths.get(ch, _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x))
			var cx := floorf(x + (sw - cw) * 0.5)
			if _shadow_color.a > 0.0:
				draw_string(_font, Vector2(cx + _shadow_offset.x, y + _shadow_offset.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size, _shadow_color)
			if _outline_size > 0 and _outline_color.a > 0.0:
				draw_string_outline(_font, Vector2(cx, y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size, _outline_size, _outline_color)
			draw_string(_font, Vector2(cx, y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size, _color)
			x += sw


class ColorDotControl extends Control:
	var _color: Color = Color.WHITE
	var _is_local: bool = false

	func setup(col: Color, is_local: bool = false) -> void:
		_color = col
		_is_local = is_local
		queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		var r := 4.0 if _is_local else 3.6
		draw_circle(center, r + 1.0, Color(0.02, 0.02, 0.02, 0.90))
		draw_circle(center, r, _color)
		if _is_local:
			draw_arc(center, r + 1.0, 0.0, TAU, 16, Color(1.0, 0.96, 0.80, 0.95), 1.1, true)


class ProgressGraphControl extends Control:
	const TEAM_RING_COLORS := [Color(1.0, 0.44, 0.18, 1.0), Color(0.38, 0.78, 1.0, 1.0)]
	const MEDAL_RING_COLORS := [
		Color(1.0, 0.82, 0.18, 1.0),  # 1st - Gold
		Color(0.84, 0.88, 0.94, 1.0), # 2nd - Silver
		Color(0.82, 0.48, 0.22, 1.0), # 3rd - Bronze
	]
	const CHECKPOINT_ARROW_COLOR := Color(0.45, 0.92, 0.88, 0.96)
	const LOCAL_ARROW_COLOR := Color(0.96, 0.95, 0.92, 0.96)
	const SPECTATOR_DOT_COLOR := Color(0.92, 0.95, 1.0, 0.98)

	var _total_depth: float = 2500.0
	var _checkpoint_depths: Array = []
	var _entries: Array = []
	var _team_mode: bool = false
	var _local_cp_depth: float = -1.0
	var _local_spectator_depth: float = -1.0

	func update_data(total_depth: float, checkpoint_depths: Array, entries: Array, is_team_mode: bool, local_cp_depth: float = -1.0, local_spectator_depth: float = -1.0) -> void:
		_total_depth = maxf(1.0, total_depth)
		_checkpoint_depths = checkpoint_depths
		_entries = entries
		_team_mode = is_team_mode
		_local_cp_depth = local_cp_depth
		_local_spectator_depth = local_spectator_depth
		queue_redraw()

	func _ring_color_for_entry(e: Dictionary) -> Color:
		if _team_mode:
			return TEAM_RING_COLORS[int(e.get("team", 0)) % 2]
		var place := int(e.get("place", 0))
		if place >= 1 and place <= 3:
			return MEDAL_RING_COLORS[place - 1]
		return Color(0.0, 0.0, 0.0, 0.0)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w <= 6.0 or h <= 20.0:
			return

		var track_x := w * 0.5
		var track_top := 6.0
		var track_bottom := h - 6.0
		var track_h := maxf(16.0, track_bottom - track_top)

		# Subtle dark rail shadow + thin spine track (no enclosing panel box or text labels).
		draw_rect(Rect2(track_x - 2.0, track_top, 4.0, track_h), Color(0.0, 0.0, 0.0, 0.45), true)
		draw_rect(Rect2(track_x - 1.0, track_top, 2.0, track_h), Color(0.32, 0.28, 0.24, 0.80), true)

		# Leader descent fill along spine.
		var max_ratio := 0.0
		for e in _entries:
			var d := _total_depth if bool(e.get("finished", false)) else float(e.get("depth", 0.0))
			max_ratio = maxf(max_ratio, clampf(d / _total_depth, 0.0, 1.0))
		if max_ratio > 0.001:
			draw_rect(Rect2(track_x - 1.0, track_top, 2.0, track_h * max_ratio), Color(0.84, 0.64, 0.36, 0.58), true)

		# Checkpoint ticks along spine.
		for raw_cp in _checkpoint_depths:
			var cp_r := clampf(float(raw_cp) / _total_depth, 0.0, 1.0)
			var cy := track_top + cp_r * track_h
			draw_line(Vector2(track_x - 3.0, cy), Vector2(track_x + 3.0, cy), Color(0.45, 0.86, 0.82, 0.62), 1.0, true)

		# Compact top start cap and gold bottom finish cap.
		draw_line(Vector2(track_x - 4.0, track_top), Vector2(track_x + 4.0, track_top), Color(0.76, 0.72, 0.66, 0.80), 1.5, true)
		draw_line(Vector2(track_x - 5.0, track_bottom), Vector2(track_x + 5.0, track_bottom), Color(0.98, 0.78, 0.34, 0.95), 2.0, true)

		# Local player's active respawn checkpoint indicator (checkpoint-colored arrow on left side).
		if _local_cp_depth >= 0.0:
			var lcp_ratio := clampf(_local_cp_depth / _total_depth, 0.0, 1.0)
			var lcp_y := track_top + lcp_ratio * track_h
			draw_line(Vector2(track_x - 4.0, lcp_y), Vector2(track_x + 4.0, lcp_y), CHECKPOINT_ARROW_COLOR, 1.6, true)
			var cp_tip := Vector2(track_x - 6.0, lcp_y)
			draw_polygon(
				PackedVector2Array([cp_tip + Vector2(1.0, 0.0), cp_tip + Vector2(-5.0, -3.6), cp_tip + Vector2(-5.0, 3.6)]),
				PackedColorArray([Color(0.02, 0.04, 0.04, 0.85)])
			)
			draw_polygon(
				PackedVector2Array([cp_tip, cp_tip + Vector2(-4.0, -2.6), cp_tip + Vector2(-4.0, 2.6)]),
				PackedColorArray([CHECKPOINT_ARROW_COLOR])
			)

		var has_local_spec := _local_spectator_depth >= 0.0

		# Draw rival dots first, then local player dot on top so you're always easy to spot.
		if not _entries.is_empty():
			for pass_local in [false, true]:
				for e in _entries:
					var is_loc := bool(e.get("local", false))
					if is_loc != pass_local:
						continue
					var is_fin := bool(e.get("finished", false))
					var is_out := bool(e.get("conceded", false)) or bool(e.get("forfeited", false))
					var d := _total_depth if is_fin else float(e.get("depth", 0.0))
					var ratio := clampf(d / _total_depth, 0.0, 1.0)
					var center := Vector2(track_x, track_top + ratio * track_h)
					var base_col: Color = e.get("color", Color(0.92, 0.86, 0.74))

					if is_out:
						var mcol := Color(0.68, 0.56, 0.54, 0.85)
						draw_line(center + Vector2(-2.5, -2.5), center + Vector2(2.5, 2.5), mcol, 1.3, true)
						draw_line(center + Vector2(-2.5, 2.5), center + Vector2(2.5, -2.5), mcol, 1.3, true)
						continue

					var radius := 3.6 if pass_local else 3.3
					var ring_col := _ring_color_for_entry(e)
					if ring_col.a > 0.0:
						draw_circle(center, radius + 2.0, Color(0.02, 0.02, 0.02, 0.92))
						draw_circle(center, radius + 1.1, ring_col)
						draw_circle(center, radius - 0.1, base_col)
					else:
						draw_circle(center, radius + 1.0, Color(0.02, 0.02, 0.02, 0.92))
						draw_circle(center, radius, base_col)

					if pass_local and not has_local_spec:
						var tip := Vector2(track_x + 6.0, center.y)
						draw_polygon(
							PackedVector2Array([tip + Vector2(-1.0, 0.0), tip + Vector2(5.0, -3.6), tip + Vector2(5.0, 3.6)]),
							PackedColorArray([Color(0.02, 0.02, 0.02, 0.85)])
						)
						draw_polygon(
							PackedVector2Array([tip, tip + Vector2(4.0, -2.6), tip + Vector2(4.0, 2.6)]),
							PackedColorArray([LOCAL_ARROW_COLOR])
						)

		# Local-only spectator position dot on the track (never broadcast to other players or spectators).
		if has_local_spec:
			var s_ratio := clampf(_local_spectator_depth / _total_depth, 0.0, 1.0)
			var s_center := Vector2(track_x, track_top + s_ratio * track_h)
			draw_circle(s_center, 4.6, Color(0.02, 0.02, 0.02, 0.92))
			draw_circle(s_center, 3.5, SPECTATOR_DOT_COLOR)
			draw_circle(s_center, 1.6, Color(0.16, 0.20, 0.28, 0.95))
			var s_tip := Vector2(track_x + 6.0, s_center.y)
			draw_polygon(
				PackedVector2Array([s_tip + Vector2(-1.0, 0.0), s_tip + Vector2(5.0, -3.6), s_tip + Vector2(5.0, 3.6)]),
				PackedColorArray([Color(0.02, 0.02, 0.02, 0.85)])
			)
			draw_polygon(
				PackedVector2Array([s_tip, s_tip + Vector2(4.0, -2.6), s_tip + Vector2(4.0, 2.6)]),
				PackedColorArray([LOCAL_ARROW_COLOR])
			)
