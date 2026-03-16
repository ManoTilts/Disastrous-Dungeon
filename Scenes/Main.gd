extends Node2D

## Main scene bootstrap.
## Required children in the scene:
##   - Node2D  named  "World"    (rooms get parented here)
##   - Camera2D named "Camera2D" (for scrolling)
## The HUD CanvasLayer is created in code if not already present.

func _ready() -> void:
	# 1. Give GridManager its world root
	GridManager.initialize($World)

	# 2. Give AdventurerManager the world and entry point
	AdventurerManager.initialize($World, GridManager.CELL_SIZE.x * 1.0)

	# 3. Create HUD in code (no HUD.tscn needed)
	_setup_hud()

	# 4. Place a starting room if the scene exists
	_place_starting_room()

# ── HUD Setup ─────────────────────────────────────────────────────────────────
func _setup_hud() -> void:
	# Check if a HUD CanvasLayer already exists (e.g. added in editor)
	if has_node("HUD"):
		return
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(load("res://scripts/HUD.gd"))
	add_child(hud)

# ── Starting room ─────────────────────────────────────────────────────────────
func _place_starting_room() -> void:
	if ResourceLoader.exists("res://Scenes/Room.tscn"):
		var room := load("res://Scenes/Room.tscn").instantiate() as Room
		GridManager.place_room(room, Vector2i(0, 0))

# ── Camera scrolling ──────────────────────────────────────────────────────────
func _unhandled_input(event: InputEvent) -> void:
	var cam := $Camera2D as Camera2D
	if not cam:
		return
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_DOWN:
				cam.position.y += 64.0
			MOUSE_BUTTON_WHEEL_UP:
				cam.position.y = max(0.0, cam.position.y - 64.0)
