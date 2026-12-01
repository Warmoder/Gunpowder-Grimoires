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
	var btn = TouchScreenButton.new()
	btn.name = "DashButton"
	btn.position = Vector2(-462, -266)
	btn.scale = Vector2(0.1, 0.1)
	btn.texture_normal = load("res://dash_button.png")
	btn.texture_pressed = load("res://dash_button_pressed.png")
	btn.action = "dash"
	right_ui.add_child(btn)

# Можна додати візуальний фідбек при натисканні (опціонально)
# TouchScreenButton сам надсилає сигнали в Input Map, 
# тому тут більше коду писати не обов'язково.
