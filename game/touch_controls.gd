extends CanvasLayer

# Якщо ти хочеш протестувати кнопки на ПК, постав тут галочку в Інспекторі
@export var debug_show_on_pc: bool = false

func _ready():
	# Перевіряємо платформу
	var os = OS.get_name()
	
	# Якщо це не мобільний телефон і не ввімкнено дебаг-режим — ховаємо весь UI
	if not debug_show_on_pc and os != "Android" and os != "iOS":
		hide()
	else:
		show()
		_setup_dash_button()
		print("Мобільне керування активовано (OS: ", os, ")")

func _setup_dash_button():
	var right_ui = get_node_or_null("RightSideUI")
	if not right_ui or right_ui.has_node("DashButton"):
		return
	var btn = Button.new()
	btn.name = "DashButton"
	btn.text = "DASH"
	btn.position = Vector2(-190, -40)
	btn.custom_minimum_size = Vector2(96, 56)
	btn.focus_mode = Control.FOCUS_NONE
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.48, 0.72, 0.78)
	style.border_color = Color(0.45, 0.9, 1.0, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(24)
	btn.add_theme_stylebox_override("normal", style)
	var style_p = style.duplicate()
	style_p.bg_color = Color(0.25, 0.75, 0.95, 0.95)
	btn.add_theme_stylebox_override("pressed", style_p)
	btn.add_theme_font_size_override("font_size", 20)
	btn.button_down.connect(func(): Input.action_press("dash"))
	btn.button_up.connect(func(): Input.action_release("dash"))
	right_ui.add_child(btn)

# Можна додати візуальний фідбек при натисканні (опціонально)
# TouchScreenButton сам надсилає сигнали в Input Map, 
# тому тут більше коду писати не обов'язково.
