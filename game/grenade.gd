extends Area2D

const EXPLOSION_RADIUS: float = 145.0
const SELF_DAMAGE_RADIUS: float = 125.0

var speed: float = 650.0
var direction: Vector2 = Vector2.ZERO
var damage: float = 3.0
var weapon_type: String = "grenade"
var _exploded: bool = false
var _explosion_scene: PackedScene = preload("res://explosion.tscn")
static var _shockwave_mat: CanvasItemMaterial = null
static var _shockwave_pts: PackedVector2Array = PackedVector2Array()

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var timer = get_tree().create_timer(0.95)
	await timer.timeout
	if is_inside_tree() and not _exploded:
		_explode()

func _process(delta):
	if _exploded: return
	position += direction * speed * delta
	rotation += 10.0 * delta

func _on_body_entered(_body):
	if not _exploded:
		_explode()

func _explode():
	if _exploded: return
	_exploded = true
	
	var scene = get_tree().current_scene
	if scene:
		# 1. Частки вибуху
		if _explosion_scene:
			var exp_inst = _explosion_scene.instantiate()
			exp_inst.global_position = global_position
			exp_inst.scale = Vector2(1.5, 1.5)
			scene.add_child(exp_inst)
			exp_inst.emitting = true
		
		# 2. Візуальне кільце ударної хвилі
		_spawn_shockwave(scene)
		
		# 3. AoE урон ворогам
		var r_sq = EXPLOSION_RADIUS * EXPLOSION_RADIUS
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(enemy) or enemy.is_queued_for_deletion(): continue
			if enemy.global_position.distance_squared_to(global_position) <= r_sq:
				if enemy.has_method("take_damage"):
					enemy.take_damage(damage, weapon_type)
					if ("health" in enemy and enemy.health <= 0) or enemy.is_queued_for_deletion():
						GameManager.unlock_achievement("alchemist", "Mad Alchemist!")
		
		# 4. Самоурон гравцю, якщо підірвався впритул
		var player = get_tree().get_first_node_in_group("player")
		if player and is_instance_valid(player):
			var cam = player.get_node_or_null("CollisionShape2D/Camera2D")
			if cam and cam.has_method("apply_shake"):
				cam.apply_shake(11.0)
			if player.global_position.distance_squared_to(global_position) <= SELF_DAMAGE_RADIUS * SELF_DAMAGE_RADIUS:
				if player.has_method("die"):
					player.die()
	
	queue_free()

func _spawn_shockwave(scene: Node):
	if _shockwave_mat == null:
		_shockwave_mat = CanvasItemMaterial.new()
		_shockwave_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_shockwave_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	if _shockwave_pts.is_empty():
		for i in range(28):
			var a = (TAU * i) / 28.0
			_shockwave_pts.append(Vector2(cos(a), sin(a)) * EXPLOSION_RADIUS)
	var ring = Node2D.new()
	ring.global_position = global_position
	ring.z_index = 25
	ring.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	ring.material = _shockwave_mat
	
	var poly = Polygon2D.new()
	poly.polygon = _shockwave_pts
	poly.color = Color(0.25, 1.0, 0.45, 0.45)
	ring.add_child(poly)
	ring.scale = Vector2(0.15, 0.15)
	scene.add_child(ring)
	
	var tween = ring.create_tween().set_parallel(true)
	tween.tween_property(ring, "scale", Vector2(1.05, 1.05), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(poly, "color:a", 0.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(ring.queue_free)
