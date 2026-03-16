class_name AnchorPoint
extends Marker2D

enum Surface { CEILING, WALL_LEFT, WALL_RIGHT, FLOOR }

@export var surface: Surface
# 'facing' points INWARD — the direction a trap fires or monster walks
# ceiling anchor  → facing = Vector2(0, 1)
# floor anchor    → facing = Vector2(0, -1)
# left wall       → facing = Vector2(1, 0)
# right wall      → facing = Vector2(-1, 0)
@export var facing: Vector2 = Vector2(0, 1)
@export var snap_radius: float = 48.0

var occupied: bool = false
var _mounted: Node2D = null

func accepts(item: PlaceableItem) -> bool:
	return (not occupied) and (surface in item.valid_surfaces)

func mount(item: Node2D) -> void:
	assert(not occupied, "Tried to mount to an occupied anchor")
	occupied = true
	_mounted = item
	item.global_position = global_position
	item.rotation = facing.angle()
	# parent it to the room so it moves with it
	get_parent().add_child(item)

func unmount() -> void:
	if _mounted:
		_mounted.queue_free()
		_mounted = null
	occupied = false

func get_mounted() -> Node2D:
	return _mounted
