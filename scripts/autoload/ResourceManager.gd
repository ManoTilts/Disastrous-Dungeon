extends Node

## Handles resource drops (floating pickups) and collection.

@export var collect_delay: float = 2.0  # seconds before auto-collect

var _pickup_scene: PackedScene = null  # optional visual pickup; can be null

func _ready() -> void:
	pass

## Drop resources at world position. drops = { ResourceType → amount }
func drop_resources(world_pos: Vector2, drops: Dictionary) -> void:
	for type in drops:
		var amount: int = drops[type]
		if amount <= 0:
			continue
		# Immediately collect with a small delay (no visual yet)
		var t := get_tree().create_timer(collect_delay)
		t.connect("timeout", _collect.bind(type, amount))

func _collect(type: int, amount: int) -> void:
	GameState.add_resource(type, amount)

## Direct (instant) collection, e.g. from essence aura of the dungeon core.
func collect_resource(type: int, amount: int) -> void:
	GameState.add_resource(type, amount)
