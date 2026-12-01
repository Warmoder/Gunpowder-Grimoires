extends Control

# Журнал / Бестіарій гри (Hero, Arsenal, Enemies, Bosses)
var _font: Font = null
var _tab_buttons: Array[Button] = []
var _content_box: VBoxContainer = null
var _current_tab: int = 0

const TAB_NAMES = ["Hero & Abilities", "Arsenal", "Enemies", "Bosses"]

func _ready():
	_font = load("res://text_style.ttf")
	_build_ui()
	_select_tab(0)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://main_menu.tscn")

func _build_ui():
	# Фон та затемнення як у головному меню
	var bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://main_menu_bg.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	var dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.04, 0.07, 0.78)
	add_child(dim)

	# Головний контейнер по центру
	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 90)
	margin.add_theme_constant_override("margin_right", 90)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_bottom", 32)
	add_child(margin)

	var root_vbox = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 14)
	margin.add_child(root_vbox)

	# Заголовок
	var title = Label.new()
	title.text = "GRIMOIRE JOURNAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font: title.add_theme_font_override("font", _font)
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.48))
	title.add_theme_constant_override("outline_size", 4)
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	root_vbox.add_child(title)

	var sub = Label.new()
	sub.text = "Field Guide to the Witch-Hunter, Arsenal & Dungeon Weaknesses"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font: sub.add_theme_font_override("font", _font)
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.78, 0.75, 0.7, 0.9))
	root_vbox.add_child(sub)

	# Панель вкладок
	var tabs_hbox = HBoxContainer.new()
	tabs_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs_hbox.add_theme_constant_override("separation", 14)
	root_vbox.add_child(tabs_hbox)

	for i in range(TAB_NAMES.size()):
		var btn = Button.new()
		btn.text = TAB_NAMES[i]
		btn.custom_minimum_size = Vector2(210, 44)
		if _font: btn.add_theme_font_override("font", _font)
		btn.add_theme_font_size_override("font_size", 24)
		var idx = i
		btn.pressed.connect(func(): _select_tab(idx))
		tabs_hbox.add_child(btn)
		_tab_buttons.append(btn)

	# Рамка для скрол-контенту
	var panel = PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = Color(0.08, 0.07, 0.11, 0.88)
	p_style.border_color = Color(0.68, 0.54, 0.28, 0.85)
	p_style.set_border_width_all(2)
	p_style.set_corner_radius_all(0)
	p_style.content_margin_left = 22
	p_style.content_margin_right = 22
	p_style.content_margin_top = 18
	p_style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", p_style)
	root_vbox.add_child(panel)

	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 14)
	scroll.add_child(_content_box)

	# Кнопка Back
	var footer = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_child(footer)

	var back_btn = Button.new()
	back_btn.text = "Back to Menu"
	back_btn.custom_minimum_size = Vector2(240, 48)
	if _font: back_btn.add_theme_font_override("font", _font)
	back_btn.add_theme_font_size_override("font_size", 30)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://main_menu.tscn"))
	footer.add_child(back_btn)

func _select_tab(idx: int):
	_current_tab = idx
	for i in range(_tab_buttons.size()):
		var b = _tab_buttons[i]
		if i == idx:
			b.modulate = Color(1.0, 0.9, 0.55)
		else:
			b.modulate = Color(0.75, 0.75, 0.8)

	for child in _content_box.get_children():
		child.queue_free()

	match idx:
		0: _populate_hero_tab()
		1: _populate_arsenal_tab()
		2: _populate_enemies_tab()
		3: _populate_bosses_tab()

func _add_card(icon_path: String, title_text: String, subtitle_text: String, desc_text: String, tags: Array = [], icon_tint: Color = Color.WHITE):
	var card = PanelContainer.new()
	var st = StyleBoxFlat.new()
	st.bg_color = Color(0.12, 0.11, 0.16, 0.92)
	st.border_color = Color(0.38, 0.34, 0.46, 0.75)
	st.set_border_width_all(2)
	st.set_corner_radius_all(0)
	st.content_margin_left = 16
	st.content_margin_right = 16
	st.content_margin_top = 12
	st.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", st)
	_content_box.add_child(card)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	card.add_child(hbox)

	# Іконка / спрайт
	if icon_path != "" and ResourceLoader.exists(icon_path):
		var icon_frame = PanelContainer.new()
		icon_frame.custom_minimum_size = Vector2(96, 96)
		icon_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var ist = StyleBoxFlat.new()
		ist.bg_color = Color(0.06, 0.06, 0.09, 0.95)
		ist.border_color = Color(0.55, 0.45, 0.25, 0.7)
		ist.set_border_width_all(2)
		ist.set_corner_radius_all(0)
		icon_frame.add_theme_stylebox_override("panel", ist)
		hbox.add_child(icon_frame)

		var tex = TextureRect.new()
		tex.texture = load(icon_path)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.custom_minimum_size = Vector2(86, 86)
		tex.modulate = icon_tint
		icon_frame.add_child(tex)

	# Текстовий блок
	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 4)
	hbox.add_child(vbox)

	var header_row = HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 12)
	vbox.add_child(header_row)

	var t_lbl = Label.new()
	t_lbl.text = title_text
	if _font: t_lbl.add_theme_font_override("font", _font)
	t_lbl.add_theme_font_size_override("font_size", 28)
	t_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.52))
	header_row.add_child(t_lbl)

	if subtitle_text != "":
		var s_lbl = Label.new()
		s_lbl.text = subtitle_text
		if _font: s_lbl.add_theme_font_override("font", _font)
		s_lbl.add_theme_font_size_override("font_size", 19)
		s_lbl.add_theme_color_override("font_color", Color(0.68, 0.78, 0.88))
		s_lbl.size_flags_vertical = Control.SIZE_SHRINK_END
		header_row.add_child(s_lbl)

	var d_lbl = Label.new()
	d_lbl.text = desc_text
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _font: d_lbl.add_theme_font_override("font", _font)
	d_lbl.add_theme_font_size_override("font_size", 20)
	d_lbl.add_theme_color_override("font_color", Color(0.9, 0.89, 0.86))
	vbox.add_child(d_lbl)

	if tags.size() > 0:
		var tag_row = HBoxContainer.new()
		tag_row.add_theme_constant_override("separation", 10)
		vbox.add_child(tag_row)
		for tag in tags:
			var pill = PanelContainer.new()
			var pst = StyleBoxFlat.new()
			pst.bg_color = tag["bg"]
			pst.border_color = tag["col"]
			pst.set_border_width_all(1)
			pst.set_corner_radius_all(2)
			pst.content_margin_left = 10
			pst.content_margin_right = 10
			pst.content_margin_top = 2
			pst.content_margin_bottom = 2
			pill.add_theme_stylebox_override("panel", pst)
			var pl = Label.new()
			pl.text = tag["text"]
			if _font: pl.add_theme_font_override("font", _font)
			pl.add_theme_font_size_override("font_size", 17)
			pl.add_theme_color_override("font_color", tag["col"])
			pill.add_child(pl)
			tag_row.add_child(pill)

func _weak_tag(txt: String) -> Dictionary:
	return { "text": "WEAK TO: " + txt, "col": Color(1.0, 0.82, 0.25), "bg": Color(0.24, 0.18, 0.04, 0.9) }

func _resist_tag(txt: String) -> Dictionary:
	return { "text": "RESISTS: " + txt, "col": Color(0.62, 0.78, 0.95), "bg": Color(0.09, 0.14, 0.22, 0.9) }

func _info_tag(txt: String, col: Color = Color(0.45, 0.95, 0.6)) -> Dictionary:
	return { "text": txt, "col": col, "bg": Color(0.08, 0.16, 0.12, 0.9) }

func _populate_hero_tab():
	_add_card("res://sprite.png", "The Witch-Hunter", "Protagonist  •  Base Speed: 400",
		"A lone inquisitor armed with black-powder firearms and forbidden grimoires. Descend through procedurally generated crypts, clear waves, defeat the Dungeon Warden, and survive the Arch-Grimoire Overlord every 5th level.",
		[_info_tag("HP & Buffs carry between levels"), _info_tag("Press R for Quick Restart", Color(0.85, 0.8, 1.0))])
	_add_card("res://speed_up_sprite.png", "Shadow Dash  [Space]", "Cooldown: 2.2s  •  Invulnerable: 0.18s",
		"Burst forward at extreme speed, leaving behind arcane afterimages and wind streaks. Grants brief invulnerability (i-frames) to slip past bullets, charging tanks, and Bomber blasts.",
		[_info_tag("Essential for dodging Overlord rings", Color(0.45, 0.88, 1.0))])
	_add_card("res://heal_sprite.png", "Arcane Heal  [E]", "Cooldown: 45s",
		"Channels restorative alchemy to recover +1 Heart instantly. Save it for boss rooms or emergency recoveries after a close call.",
		[_info_tag("+1 Heart Instant Recovery")])
	_add_card("res://random_button.png", "Forbidden Grimoire  [Q]", "Cooldown: 30s",
		"Unleashes a random arcane spell: temporary Speed Surge, Damage Overdrive, or an Arcane Shield that absorbs the next hit completely.",
		[_info_tag("Random Buff: Speed / Damage / Shield", Color(0.95, 0.6, 1.0))])

func _populate_arsenal_tab():
	_add_card("res://sprite.png", "1. Flintlock Pistol", "Damage: 2.0  •  Fire Rate: 0.50s  •  Precision",
		"Reliable sidearm with pinpoint accuracy and strong single-shot impact. Excellent for picking off volatile targets before they can detonate.",
		[_info_tag("STRONG VS: Alchemical Bomber (1.4x)"), _resist_tag("Tank & Overlord (0.65x)")])
	_add_card("res://sprite_shotgun.png", "2. Trench Shotgun", "Damage: 5 x 1.0 Pellets  •  Fire Rate: 0.80s  •  Spread",
		"Fires a 5-pellet cone that devastates swarms at close range. Less effective against nimble ranged foes or armored bosses.",
		[_info_tag("STRONG VS: Crypt Stalker (1.25x)"), _resist_tag("Shooter (0.75x) • Bosses (0.4x)")])
	_add_card("res://sprite_rifle.png", "3. Repeating Rifle", "Damage: 0.3 / shot  •  Fire Rate: 0.10s  •  Full-Auto",
		"High-cadence automatic firearm that shreds unarmored enemies and keeps constant pressure on bosses and distant marksmen.",
		[_info_tag("STRONG VS: Shooter (1.35x) • Bomber (1.35x) • Boss (1.25x)"), _resist_tag("Armored Tank (0.65x)")])
	_add_card("res://sprite_launcher.png", "4. Alchemical Launcher", "Damage: 3.0 AoE (145px)  •  Fire Rate: 1.40s  •  Self-Damage!",
		"Launches volatile emerald flasks that explode in a wide shockwave, shattering heavy armor and boss shields. Watch your distance — close blasts hurt you too!",
		[_info_tag("STRONG VS: Tank (1.5x) • Overlord (1.35x) • Boss (1.2x)"), _resist_tag("Alchemical Bomber (0.65x)")])

func _populate_enemies_tab():
	_add_card("res://enemy_sprite.png", "Crypt Stalker", "Melee Chaser  •  Fast",
		"Relentless dungeon denizen that rushes straight toward you in packs. Use Shotgun blasts or Dash to avoid getting cornered.",
		[_weak_tag("Shotgun (1.25x)"), _info_tag("No Resistances", Color(0.75, 0.75, 0.8))])
	_add_card("res://enemy_shooter_sprite.png", "Cultist Marksman", "Ranged  •  Keeps Distance",
		"Fires glowing red bolts from afar while strafing. Close the gap with Dash or suppress them with rapid Rifle fire.",
		[_weak_tag("Rifle (1.35x)"), _resist_tag("Shotgun (0.75x)")])
	_add_card("res://tank_enemy_sprite.png", "Ironclad Juggernaut", "Heavy Melee  •  High HP & Knockback Resist",
		"Encased in thick iron plating that shrugs off small-caliber bullets. Switch to the Alchemical Launcher to crack its armor open.",
		[_weak_tag("Alchemical Launcher (1.5x)"), _resist_tag("Pistol & Rifle (0.65x)")])
	_add_card("res://enemy_sprite.png", "Alchemical Bomber", "Volatile Rusher  •  2.2s Fuse",
		"Sprints in and ignites an expanding red blast ring when close. Kill it before the fuse finishes to DEFUSE it safely — or bait its blast into other enemies!",
		[_weak_tag("Pistol (1.4x) • Rifle (1.35x)"), _resist_tag("Alchemical Launcher (0.65x)")],
		Color(1.5, 0.55, 0.25, 1.0))

func _populate_bosses_tab():
	_add_card("res://boss_sprite.png", "Dungeon Warden", "Stage Boss  •  Appears Every Level",
		"Massive guardian wielding arcane-infused ordnance. Fires aimed bursts and rushes aggressively. Defeating it unlocks the exit portal and drops rare loot.",
		[_weak_tag("Rifle (1.25x) • Launcher (1.2x)"), _resist_tag("Shotgun (0.4x)")])
	_add_card("res://overlord_sprite.png", "Arch-Grimoire Overlord", "Super-Boss  •  Every 5th Level (Lv. 5, 10, 15...)",
		"Ancient triple-barreled colossus (1.6x HP). Fires 3-shot volleys, then ENRAGES at 50% HP — unleashing 5-shot spreads and 10-bullet arcane rings! Drops DOUBLE loot and unlocks the Overlord Slayer achievement.",
		[_weak_tag("Alchemical Launcher (1.35x)"), _resist_tag("Pistol (0.65x) • Shotgun (0.4x)")])
