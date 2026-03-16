class_name Trap
extends Node2D

## Base class for all placeable traps.

@export var damage:   int   = 20
@export var cooldown: float = 2.0

var _can_trigger: bool = true

signal triggered(target: Node2D)

func _on_area_body_entered(body: Node2D) -> void:
	if not _can_trigger:
		return
	if not body.is_in_group("adventurer"):
		return
	_deal_damage(body)

func _deal_damage(target: Node2D) -> void:
	_can_trigger = false
	if target.has_method("take_damage"):
		target.take_damage(damage)
	emit_signal("triggered", target)
	get_tree().create_timer(cooldown).connect("timeout", _reset_trigger)

func _reset_trigger() -> void:
	_can_trigger = true
