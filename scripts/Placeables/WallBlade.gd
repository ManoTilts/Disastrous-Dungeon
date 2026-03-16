## WallBlade — placed on WALL_LEFT or WALL_RIGHT anchors.
extends Trap

func _ready() -> void:
	var area := $Area2D as Area2D
	if area:
		area.connect("body_entered", _on_area_body_entered)
