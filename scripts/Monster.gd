class_name Monster
extends CharacterBody2D

@export var health:    int   = 40
@export var damage:    int   = 15
@export var speed:     float = 60.0

var _target:  Node2D = null
var _gravity: float  = 600.0
var _dead:    bool   = false

func _ready() -> void:
	add_to_group("monster")

func _physics_process(delta: float) -> void:
	if _dead:
		return

	# Gravity
	if not is_on_floor():
		velocity.y += _gravity * delta
	else:
		velocity.y = 0.0

	# Seek nearest adventurer
	_target = _find_nearest_adventurer()
	if _target:
		var dir := sign(_target.global_position.x - global_position.x)
		velocity.x = dir * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)

	move_and_slide()

func _find_nearest_adventurer() -> Node2D:
	var advs := AdventurerManager.get_active_adventurers()
	var nearest: Node2D = null
	var min_dist: float = INF
	for adv in advs:
		var d := global_position.distance_to(adv.global_position)
		if d < min_dist:
			min_dist = d
			nearest  = adv
	return nearest

func take_damage(amount: int) -> void:
	if _dead:
		return
	health -= amount
	if health <= 0:
		_die()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("adventurer") and body.has_method("take_damage"):
		body.take_damage(damage)

func _die() -> void:
	_dead = true
	queue_free()
