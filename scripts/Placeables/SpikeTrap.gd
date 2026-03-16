## SpikeTrap — placed on FLOOR anchors.
extends Trap

func _ready() -> void:
	# Connect the Area2D child's body_entered signal
	var area := $Area2D as Area2D
	if area:
		area.connect("body_entered", _on_area_body_entered)
