extends CharacterBody2D

@export var health = 4.0
@export var speed = 175.0
@export var explosion_scene: PackedScene = preload("res://explosion.tscn")
@export var knockback_force: float = 240.0
@export var knockback_resistance: float = 0.25

const VISION_RANGE_SQ: float = 950.0 * 950.0
const PRIME_DIST_SQ: float = 145.0 * 145.0
const EXPLOSION_RADIUS: float = 150.0
const FUSE_DURATION: float = 2.2
const RAYCAST_INTERVAL: float = 0.12

enum State { WANDER_WAIT, WANDER_MOVE, CHASE, PRIMED }
var current_state = State.WANDER_WAIT
var wander_timer: float = 0.0
var wander_target: Vector2 = Vector2.ZERO
var raycast_timer: float = 0.0
var can_see_player: bool = false
var current_knockback: Vector2 = Vector2.ZERO
var fuse_timer: float = 0.0
var _blink_accum: float = 0.0
var _hit_tween: Tween = null

var player
var last_known_position: Vector2
var is_dead = false

@onready var ray_cast = $RayCast
@onready var sprite = $Sprite2D
@onready var base_max_health = health
@onready var base_speed = speed
@onready var point_light = get_node_or_null("PointLight2D")

signal died

func _ready():
	add_to_group("enemies")
	var multiplier = GameManager.get_difficulty_multiplier()
	health = base_max_health * multiplier
	speed = base_speed * multiplier
	last_known_position = global_position
	wander_timer = randf_range(0.8, 1.4)
	raycast_timer = randf_range(0.0, RAYCAST_INTERVAL)
	if sprite:
		sprite.modulate = Color(1.5, 0.55, 0.25, 1.0)
	if point_light:
		GameManager.register_aux_light(point_light, 26.0)

func _physics_process(delta):
	if is_dead: return
	if not player:
		player = get_tree().get_first_node_in_group("player")
		return

	if current_state == State.PRIMED:
		fuse_timer -= delta
		_blink_accum += delta
		if sprite:
			var fast_blink = int(_blink_accum * (8.0 + (1.0 - fuse_timer / FUSE_DURATION) * 18.0)) % 2 == 0
			sprite.modulate = Color(2.5, 0.3, 0.2, 1.0) if fast_blink else Color(1.5, 0.55, 0.25, 1.0)
		velocity = global_position.direction_to(player.global_position) * (speed * 0.28)
		current_knockback = current_knockback.lerp(Vector2.ZERO, 10.0 * delta)
		velocity += current_knockback
		move_and_slide()
		queue_redraw()
		if fuse_timer <= 0.0:
			_detonate()
		return

	raycast_timer -= delta
	if raycast_timer <= 0.0:
		raycast_timer = RAYCAST_INTERVAL
		if global_position.distance_squared_to(player.global_position) <= VISION_RANGE_SQ:
			ray_cast.target_position = to_local(player.global_position)
			ray_cast.force_raycast_update()
			can_see_player = false
			if ray_cast.is_colliding():
				var collider = ray_cast.get_collider()
				if collider and collider.is_in_group("player"):
					can_see_player = true
		else:
			can_see_player = false

	if can_see_player:
		current_state = State.CHASE
		last_known_position = player.global_position
		if global_position.distance_squared_to(player.global_position) <= PRIME_DIST_SQ:
			_start_fuse()
			return

	match current_state:
		State.CHASE:
			if can_see_player:
				look_at(player.global_position)
				velocity = global_position.direction_to(player.global_position) * speed
			else:
				look_at(last_known_position)
				velocity = global_position.direction_to(last_known_position) * speed
				if global_position.distance_squared_to(last_known_position) <= 400.0 or get_slide_collision_count() > 0:
					current_state = State.WANDER_WAIT
					wander_timer = randf_range(1.0, 2.0)
		State.WANDER_WAIT:
			velocity = Vector2.ZERO
			wander_timer -= delta
			if wander_timer <= 0:
				var a = randf() * TAU
				wander_target = global_position + Vector2(cos(a), sin(a)) * randf_range(50.0, 150.0)
				current_state = State.WANDER_MOVE
		State.WANDER_MOVE:
			look_at(wander_target)
			velocity = global_position.direction_to(wander_target) * (speed * 0.5)
			if global_position.distance_squared_to(wander_target) <= 100.0:
				current_state = State.WANDER_WAIT
				wander_timer = randf_range(1.0, 1.5)

	if current_knockback.length_squared() > 1.0:
		current_knockback = current_knockback.lerp(Vector2.ZERO, 10.0 * delta)
		velocity += current_knockback
	else:
		current_knockback = Vector2.ZERO

	if velocity != Vector2.ZERO:
		move_and_slide()
		if get_slide_collision_count() > 0 and current_state == State.WANDER_MOVE:
			current_state = State.WANDER_WAIT
			wander_timer = randf_range(1.0, 1.5)

func _start_fuse():
	if current_state == State.PRIMED: return
	current_state = State.PRIMED
	fuse_timer = FUSE_DURATION
	_blink_accum = 0.0
	queue_redraw()

func _draw():
	if current_state != State.PRIMED or is_dead:
		return
	var progress = clampf(1.0 - (fuse_timer / FUSE_DURATION), 0.0, 1.0)
	draw_arc(Vector2.ZERO, EXPLOSION_RADIUS, 0.0, TAU, 36, Color(1.0, 0.25, 0.15, 0.85), 3.0)
	draw_circle(Vector2.ZERO, EXPLOSION_RADIUS * progress, Color(1.0, 0.25, 0.1, 0.22 + progress * 0.25))

func _detonate():
	if is_dead: return
	is_dead = true
	var scene = get_tree().current_scene
	if scene:
		if explosion_scene:
			var exp_inst = explosion_scene.instantiate()
			exp_inst.global_position = global_position
			exp_inst.scale = Vector2(1.6, 1.6)
			scene.add_child(exp_inst)
			exp_inst.emitting = true
		var r_sq = EXPLOSION_RADIUS * EXPLOSION_RADIUS
		if player and is_instance_valid(player):
			var cam = player.get_node_or_null("CollisionShape2D/Camera2D")
			if cam and cam.has_method("apply_shake"):
				cam.apply_shake(10.0)
			if player.global_position.distance_squared_to(global_position) <= r_sq:
				if player.has_method("die"):
					player.die()
		# Тактичний урон сусіднім ворогам
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy == self or not is_instance_valid(enemy) or enemy.is_queued_for_deletion(): continue
			if enemy.global_position.distance_squared_to(global_position) <= r_sq:
				if enemy.has_method("take_damage"):
					enemy.take_damage(3.0, "bomber")
	queue_free()

func take_damage(amount, weapon_type = ""):
	if is_dead: return
	var res = GameManager.calc_weapon_damage("bomber", amount, weapon_type)
	var final_dmg = float(res["damage"])
	health -= final_dmg
	GameManager.spawn_damage_number(global_position, final_dmg, final_dmg >= 2.0, int(res["effectiveness"]))
	if health > 0:
		if sprite:
			if _hit_tween and _hit_tween.is_running():
				_hit_tween.kill()
			sprite.modulate = Color(2.5, 2.5, 2.5, 1.0)
			_hit_tween = create_tween()
			_hit_tween.tween_property(sprite, "modulate", Color(1.5, 0.55, 0.25, 1.0), 0.08)
		if player:
			var kb_dir = (global_position - player.global_position).normalized()
			current_knockback = kb_dir * (knockback_force * (1.0 - knockback_resistance))
	else:
		var was_primed = (current_state == State.PRIMED)
		is_dead = true
		emit_signal("died")
		if was_primed:
			GameManager.spawn_floating_text(global_position, "DEFUSED!", Color(0.4, 1.0, 0.5), 1.0)
			GameManager.unlock_achievement("bomb_squad", "Bomb Squad!")
		if explosion_scene and get_tree().current_scene:
			var exp_inst = explosion_scene.instantiate()
			exp_inst.global_position = global_position
			get_tree().current_scene.add_child(exp_inst)
			exp_inst.emitting = true
		var loot_scene = GameManager.get_random_loot()
		if loot_scene and get_tree().current_scene:
			var loot = loot_scene.instantiate()
			loot.global_position = global_position
			get_tree().current_scene.call_deferred("add_child", loot)
		queue_free()
