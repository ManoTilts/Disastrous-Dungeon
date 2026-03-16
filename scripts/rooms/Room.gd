class_name Room
extends Node2D

@export var grid_size: Vector2i  = Vector2i(3, 2)  # in cells
@export var room_name: String    = "Chamber"

var grid_origin:  Vector2i        # set by GridManager on placement
var is_excavated: bool = true     # set false for future dig-out rooms

@onready var _anchors: Array[AnchorPoint] = []

func _ready() -> void:
	_collect_anchors(self)
	# Hide anchors visually (Marker2Ds are editor-only helpers)
	# Actual AnchorPoint nodes remain active for logic

func _collect_anchors(node: Node) -> void:
	for child in node.get_children():
		if child is AnchorPoint:
			_anchors.append(child)
		_collect_anchors(child)

# ── Excavation ────────────────────────────────────────────────────────────────
func excavate() -> void:
	is_excavated = true
	# Enable any collision shapes, show visuals, etc.
	var body := find_child("StaticBody2D") as StaticBody2D
	if body:
		body.process_mode = Node.PROCESS_MODE_INHERIT

# ── Anchor queries ────────────────────────────────────────────────────────────
func get_anchors_for_surface(surface: AnchorPoint.Surface) -> Array[AnchorPoint]:
	return _anchors.filter(func(a): return a.surface == surface)

func get_free_anchors(surface: AnchorPoint.Surface) -> Array[AnchorPoint]:
	return _anchors.filter(func(a): return a.surface == surface and not a.occupied)

func get_nearest_free_anchor_at(world_pos: Vector2, item: PlaceableItem) -> AnchorPoint:
	if item == null:
		return null
	var candidates := _anchors.filter(func(a): return a.accepts(item))
	if candidates.is_empty():
		return null
	candidates.sort_custom(func(a, b):
		return a.global_position.distance_to(world_pos) < b.global_position.distance_to(world_pos)
	)
	var nearest: AnchorPoint = candidates[0]
	if nearest.global_position.distance_to(world_pos) > nearest.snap_radius:
		return null
	return nearest

# ── Utility ───────────────────────────────────────────────────────────────────
func get_rect() -> Rect2:
	var origin := GridManager.grid_to_world(grid_origin)
	var size   := Vector2(grid_size) * Vector2(GridManager.CELL_SIZE)
	return Rect2(origin, size)
