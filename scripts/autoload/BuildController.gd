extends Node

var _preview:      Node2D = null
var _last_anchor:  AnchorPoint = null

func _input(event: InputEvent) -> void:
	if not GameState.is_build_mode:
		return

	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			_cancel_preview()

	if event is InputEventMouseMotion:
		_update_preview(get_viewport().get_mouse_position())

	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				_try_place(get_viewport().get_mouse_position())
			MOUSE_BUTTON_RIGHT:
				_cancel_preview()

# ── Preview ghost ─────────────────────────────────────────────────────────────
func _update_preview(screen_pos: Vector2) -> void:
	var world_pos := _screen_to_world(screen_pos)
	var anchor    := _find_anchor(world_pos)

	if anchor != _last_anchor:
		_clear_preview()
		_last_anchor = anchor

	if not anchor or not GameState.selected_item:
		return

	if not _preview:
		_preview = GameState.selected_item.scene.instantiate()
		_preview.modulate.a = 0.5
		get_tree().current_scene.add_child(_preview)

	var valid := anchor.accepts(GameState.selected_item)
	_preview.global_position = anchor.global_position
	_preview.rotation        = anchor.facing.angle()
	_preview.modulate        = Color(0.4, 1.0, 0.4, 0.5) if valid else Color(1.0, 0.3, 0.3, 0.5)

# ── Placement ─────────────────────────────────────────────────────────────────
func _try_place(screen_pos: Vector2) -> void:
	if not GameState.selected_item:
		return
	var world_pos := _screen_to_world(screen_pos)
	var anchor    := _find_anchor(world_pos)
	if not anchor:
		return
	if not anchor.accepts(GameState.selected_item):
		return

	var item_data: PlaceableItem = GameState.selected_item
	if not GameState.spend_resource(item_data.cost_resource, item_data.cost):
		print("Not enough %s to place %s" % [
			GameState.RESOURCE_NAMES[item_data.cost_resource],
			item_data.display_name
		])
		return

	var item := item_data.scene.instantiate()
	anchor.mount(item)
	_clear_preview()

# ── Cancel / cleanup ──────────────────────────────────────────────────────────
func _cancel_preview() -> void:
	_clear_preview()
	GameState.select_item(null)

func _clear_preview() -> void:
	if _preview:
		_preview.queue_free()
		_preview = null
	_last_anchor = null

# ── Helpers ───────────────────────────────────────────────────────────────────
func _find_anchor(world_pos: Vector2) -> AnchorPoint:
	var grid_pos := GridManager.world_to_grid(world_pos)
	var room     := GridManager.get_room_at(grid_pos)
	if not room:
		return null
	return room.get_nearest_free_anchor_at(world_pos, GameState.selected_item)

func _screen_to_world(screen_pos: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * screen_pos
