extends Control

@onready var ach_1 = $VBoxContainer/Ach1
@onready var ach_2 = $VBoxContainer/Ach2
@onready var ach_3 = $VBoxContainer/Ach3

var _labels: Dictionary = {}
var _counter_label: Label = null

const ALL_ACHIEVEMENTS = [
	{ "key": "first_blood",     "title": "First Blood (1 Kill)",                   "gold": false },
	{ "key": "survivor",        "title": "Survivor (10+ Kills)",                   "gold": false },
	{ "key": "reaper",          "title": "Dungeon Reaper (50+ Kills)",             "gold": false },
	{ "key": "boss_killer",     "title": "Boss Killer (Defeat a Boss)",            "gold": false },
	{ "key": "overlord_slayer", "title": "Overlord Slayer (Lv.5+ Super-Boss)",     "gold": true  },
	{ "key": "deep_delver",     "title": "Deep Delver (Reach Level 5)",            "gold": true  },
	{ "key": "bomb_squad",      "title": "Bomb Squad (Defuse a Primed Bomber)",    "gold": false },
	{ "key": "alchemist",       "title": "Mad Alchemist (Kill with Launcher)",     "gold": false },
	{ "key": "iron_breaker",    "title": "Iron Breaker (Tank Kill w/ Launcher)",   "gold": false },
	{ "key": "phantom_dash",    "title": "Phantom Dash (Dash 10x in a Run)",       "gold": false },
	{ "key": "tactician",       "title": "Master Tactician (Exploit a Weakness)",  "gold": false },
	{ "key": "treasure_hunter", "title": "Treasure Hunter (Open 5 Chests)",        "gold": false }
]

func _ready():
	var font = load("res://text_style.ttf")
	var vbox = $VBoxContainer
	var insert_idx = ach_1.get_index()

	# Ховаємо 3 старі статичні лейбли — рендеримо всі 12 у 2-колонковому гріді
	ach_1.visible = false
	ach_2.visible = false
	ach_3.visible = false

	_counter_label = Label.new()
	_counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if font: _counter_label.add_theme_font_override("font", font)
	_counter_label.add_theme_font_size_override("font_size", 26)
	_counter_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	vbox.add_child(_counter_label)
	vbox.move_child(_counter_label, insert_idx)

	var panel = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var st = StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.07, 0.11, 0.86)
	st.border_color = Color(0.68, 0.54, 0.28, 0.85)
	st.set_border_width_all(2)
	st.set_corner_radius_all(0)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", st)
	vbox.add_child(panel)
	vbox.move_child(panel, insert_idx + 1)

	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 36)
	grid.add_theme_constant_override("v_separation", 10)
	panel.add_child(grid)

	for item in ALL_ACHIEVEMENTS:
		var lbl = Label.new()
		if font: lbl.add_theme_font_override("font", font)
		lbl.add_theme_font_size_override("font_size", 21)
		lbl.custom_minimum_size = Vector2(440, 0)
		grid.add_child(lbl)
		_labels[item["key"]] = lbl

	update_view()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://main_menu.tscn")

func update_view():
	var data = GameManager.get_achievements_data()
	var unlocked_count = 0
	var total_count = ALL_ACHIEVEMENTS.size()

	for item in ALL_ACHIEVEMENTS:
		var key = item["key"]
		var lbl: Label = _labels.get(key, null)
		if not lbl: continue
		if data.get(key, false):
			lbl.modulate = Color(1.0, 0.84, 0.32) if item["gold"] else Color(0.45, 1.0, 0.55)
			lbl.text = "★ %s" % item["title"]
			unlocked_count += 1
		else:
			lbl.modulate = Color(0.62, 0.62, 0.68)
			lbl.text = "○ %s" % item["title"]

	if _counter_label:
		_counter_label.text = "Progress: %d / %d Unlocked" % [unlocked_count, total_count]

func _on_reset_button_pressed():
	GameManager.reset_progress()
	update_view()

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://main_menu.tscn")
