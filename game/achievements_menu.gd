extends Control

# Посилання на лейбли (щоб міняти їм колір)
@onready var ach_1 = $VBoxContainer/Ach1
@onready var ach_2 = $VBoxContainer/Ach2
@onready var ach_3 = $VBoxContainer/Ach3
var ach_4: Label = null

func _ready():
	ach_4 = Label.new()
	ach_4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var font = load("res://text_style.ttf")
	if font:
		ach_4.add_theme_font_override("font", font)
	ach_4.add_theme_font_size_override("font_size", 28)
	$VBoxContainer.add_child(ach_4)
	$VBoxContainer.move_child(ach_4, ach_3.get_index() + 1)
	update_view()

func update_view():
	# Отримуємо дані через нашу нову, безпечну функцію
	var data = GameManager.get_achievements_data()
	
	# Оновлюємо вигляд кожного лейбла
	# Якщо true (відкрито) - зелений колір, якщо false - сірий
	
	# 1. First Blood
	if data["first_blood"]:
		ach_1.modulate = Color.GREEN
		ach_1.text = "First Blood [UNLOCKED]"
	else:
		ach_1.modulate = Color.GRAY
		ach_1.text = "First Blood [LOCKED]"

	# 2. Survivor
	if data["survivor"]:
		ach_2.modulate = Color.GREEN
		ach_2.text = "Survivor (10+ Score) [UNLOCKED]"
	else:
		ach_2.modulate = Color.GRAY
		ach_2.text = "Survivor (10+ Score) [LOCKED]"

	# 3. Boss Killer
	if data.get("boss_killer", false):
		ach_3.modulate = Color.GREEN
		ach_3.text = "Boss Killer [UNLOCKED]"
	else:
		ach_3.modulate = Color.GRAY
		ach_3.text = "Boss Killer [LOCKED]"
		
	# 4. Overlord Slayer (1st Anniversary)
	if ach_4:
		if data.get("overlord_slayer", false):
			ach_4.modulate = Color(1.0, 0.82, 0.3)
			ach_4.text = "Overlord Slayer (Lv.5+ Boss) [UNLOCKED]"
		else:
			ach_4.modulate = Color.GRAY
			ach_4.text = "Overlord Slayer (Lv.5+ Boss) [LOCKED]"

func _on_reset_button_pressed():
	# Викликаємо скидання
	GameManager.reset_progress()
	# Оновлюємо вигляд (все стане сірим)
	update_view()

func _on_back_button_pressed():
	# Повертаємось в головне меню
	get_tree().change_scene_to_file("res://main_menu.tscn")
