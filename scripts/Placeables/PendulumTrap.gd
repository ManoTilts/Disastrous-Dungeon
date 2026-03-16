## PendulumTrap — placed on CEILING anchors, swings down.
extends Trap

@export var swing_amplitude: float = 80.0
@export var swing_speed:     float = 2.0

var _time: float = 0.0

func _ready() -> void:
	var area := $Area2D as Area2D
	if area:
		area.connect("body_entered", _on_area_body_entered)

func _process(delta: float) -> void:
	_time += delta
	# Pendulum arc: move Area2D child horizontally
	var area := $Area2D as Area2D
	if area:
		area.position.x = sin(_time * swing_speed) * swing_amplitude
