extends Node

const CELL_SIZE    := Vector2i(96, 96)
const DUNGEON_WIDTH := 10  # cells per row

# _cells maps Vector2i(col, row) → Room node
var _cells:       Dictionary = {}
var _max_depth:   int = 0
var _world_root:  Node2D = null

signal dungeon_expanded(new_depth: int)
signal room_placed(room: Room, grid_pos: Vector2i)

# ── Init ─────────────────────────────────────────────────────────────────────
func initialize(world_root: Node2D) -> void:
	_world_root = world_root

# ── Coordinate helpers ────────────────────────────────────────────────────────
func world_to_grid(world_pos: Vector2) -> Vector2i:
	return Vector2i(
		floori(world_pos.x / CELL_SIZE.x),
		floori(world_pos.y / CELL_SIZE.y)
	)

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * CELL_SIZE.x, grid_pos.y * CELL_SIZE.y)

func cell_center(grid_pos: Vector2i) -> Vector2:
	return grid_to_world(grid_pos) + Vector2(CELL_SIZE) * 0.5

# ── Cell queries ──────────────────────────────────────────────────────────────
func is_cell_free(grid_pos: Vector2i) -> bool:
	return not _cells.has(grid_pos)

func get_room_at(grid_pos: Vector2i) -> Room:
	return _cells.get(grid_pos, null) as Room

func get_all_rooms() -> Array:
	var seen: Array = []
	for room in _cells.values():
		if room != null and not seen.has(room):
			seen.append(room)
	return seen

func get_floor_depth() -> int:
	return _max_depth

# ── Placement ─────────────────────────────────────────────────────────────────
func can_place(grid_pos: Vector2i, size: Vector2i) -> bool:
	for col in range(size.x):
		for row in range(size.y):
			if _cells.has(grid_pos + Vector2i(col, row)):
				return false
	return true

## Place a Room node at grid_pos. Returns true on success.
func place_room(room: Room, grid_pos: Vector2i) -> bool:
	var size := room.grid_size
	if not can_place(grid_pos, size):
		return false
	for col in range(size.x):
		for row in range(size.y):
			_cells[grid_pos + Vector2i(col, row)] = room
	room.position = grid_to_world(grid_pos)
	room.grid_origin = grid_pos
	if room.get_parent() == null:
		_world_root.add_child(room)
	# track depth
	var bottom_row := grid_pos.y + size.y - 1
	if bottom_row > _max_depth:
		_max_depth = bottom_row
	emit_signal("room_placed", room, grid_pos)
	return true

func remove_room(room: Room) -> void:
	var keys := _cells.keys().filter(func(k): return _cells[k] == room)
	for k in keys:
		_cells.erase(k)
	room.queue_free()

# ── Downward Expansion ────────────────────────────────────────────────────────
## Adds a new row marker at (_max_depth + 1) so the HUD / camera know how far
## the dungeon goes. Actual rooms are placed when the player digs a cell.
func expand_dungeon() -> void:
	_max_depth += 1
	emit_signal("dungeon_expanded", _max_depth)

## Dig out (excavate) a single cell. If no room covers it yet, spawn a 1×1 room.
func excavate_cell(grid_pos: Vector2i, room_scene: PackedScene) -> Room:
	if _cells.has(grid_pos):
		return _cells[grid_pos] as Room
	var room := room_scene.instantiate() as Room
	room.grid_size = Vector2i(1, 1)
	place_room(room, grid_pos)
	room.excavate()
	return room
