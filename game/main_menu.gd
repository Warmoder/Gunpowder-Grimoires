extends Control

func _ready():
	# Коли запускається меню, кажемо: "Грай музику меню"
	MusicManager.play_menu_music()
	_setup_anniversary_and_version_ui()

func _setup_anniversary_and_version_ui():
	var font = load("res://text_style.ttf")
	# 1. Золотий ювілейний бейдж прямо під логотипом
	var vbox = get_node_or_null("VBoxContainer")
	if vbox and not vbox.has_node("AnniversaryBadge"):
		var badge_panel = PanelContainer.new()
		badge_panel.name = "AnniversaryBadge"
		badge_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var st = StyleBoxFlat.new()
		st.bg_color = Color(0.16, 0.11, 0.04, 0.85)
		st.border_color = Color(0.95, 0.74, 0.3, 0.95)
		st.set_border_width_all(2)
		st.set_corner_radius_all(2)
		st.content_margin_left = 18.0
		st.content_margin_right = 18.0
		st.content_margin_top = 4.0
		st.content_margin_bottom = 4.0
		badge_panel.add_theme_stylebox_override("panel", st)
		
		var badge_lbl = Label.new()
		badge_lbl.text = "★ 1st Anniversary Edition • 2025–2026 ★"
		if font:
			badge_lbl.add_theme_font_override("font", font)
		badge_lbl.add_theme_font_size_override("font_size", 20)
		badge_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		badge_panel.add_child(badge_lbl)
		vbox.add_child(badge_panel)
		vbox.move_child(badge_panel, 1)
	
	# 1.5 Кнопка Journal (Бестіарій та довідник) у головному меню
	if vbox and not vbox.has_node("JournalButton"):
		var journal_btn = Button.new()
		journal_btn.name = "JournalButton"
		journal_btn.text = "Journal"
		journal_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if font:
			journal_btn.add_theme_font_override("font", font)
		journal_btn.add_theme_font_size_override("font_size", 36)
		journal_btn.pressed.connect(_on_journal_button_pressed)
		vbox.add_child(journal_btn)
		var ach_btn = vbox.get_node_or_null("AchievementsButton")
		if ach_btn:
			vbox.move_child(journal_btn, ach_btn.get_index())
	
	# 2. Версія гри в лівому нижньому куті
	if not has_node("VersionLabel"):
		var ver_lbl = Label.new()
		ver_lbl.name = "VersionLabel"
		var ver = ProjectSettings.get_setting("application/config/version", "Release 5.0")
		ver_lbl.text = "%s  •  Godot %s" % [ver, Engine.get_version_info().string]
		ver_lbl.anchors_preset = Control.PRESET_BOTTOM_LEFT
		ver_lbl.anchor_top = 1.0
		ver_lbl.anchor_bottom = 1.0
		ver_lbl.offset_left = 18.0
		ver_lbl.offset_top = -38.0
		ver_lbl.offset_right = 460.0
		ver_lbl.offset_bottom = -12.0
		if font:
			ver_lbl.add_theme_font_override("font", font)
		ver_lbl.add_theme_font_size_override("font_size", 18)
		ver_lbl.add_theme_color_override("font_color", Color(0.85, 0.82, 0.72, 0.85))
		ver_lbl.add_theme_constant_override("outline_size", 2)
		ver_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		add_child(ver_lbl)

# Ця функція завантажить нашу ігрову сцену
func _on_start_button_pressed():
	# Тепер ми переходимо на екран вибору складності
	get_tree().change_scene_to_file("res://difficulty_select.tscn")

# Ця функція закриє гру
func _on_quit_button_pressed():
	get_tree().quit()

func _on_achievements_button_pressed():
	get_tree().change_scene_to_file("res://achievements_menu.tscn")

func _on_settings_button_pressed():
	get_tree().change_scene_to_file("res://settings_menu.tscn")

func _on_journal_button_pressed():
	get_tree().change_scene_to_file("res://journal_menu.tscn")

func _on_credits_button_pressed():
	get_tree().change_scene_to_file("res://credits_menu.tscn")
