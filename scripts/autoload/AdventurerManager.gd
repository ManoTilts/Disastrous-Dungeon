extends Node

## Manages adventurer wave spawning and lifecycle.

signal adventurer_died(adventurer: Node2D)
signal wave_started(wave_number: int)

@export var wave_interval:   float = 30.0  # seconds between waves
@export var adventurers_per_wave: int = 3

var _wave_number:  int   = 0
var _active:       Array = []   # Array[Node2D]
var _wave_timer:   float = 10.0  # first wave after 10s
var _entry_x:      float = 0.0   # world X where adventurers spawn
var _world_root:   Node2D = null

var adventurer_scene: PackedScene = null  # set by Main after scenes exist

func initialize(world_root: Node2D, entry_x: float) -> void:
	_world_root = world_root
	_entry_x    = entry_x

func _process(delta: float) -> void:
	if _world_root == null:
		return
	_wave_timer -= delta
	if _wave_timer <= 0.0:
		_wave_timer = wave_interval
		_spawn_wave()

func _spawn_wave() -> void:
	if adventurer_scene == null:
		return
	_wave_number += 1
	emit_signal("wave_started", _wave_number)

	for i in range(adventurers_per_wave):
		var adv := adventurer_scene.instantiate() as Node2D
		# Stagger spawn slightly
		adv.position = Vector2(_entry_x, -48.0 - i * 32.0)
		_world_root.add_child(adv)
		_active.append(adv)
		adv.connect("died", _on_adventurer_died.bind(adv))

func _on_adventurer_died(adv: Node2D) -> void:
	_active.erase(adv)
	emit_signal("adventurer_died", adv)

func get_active_adventurers() -> Array:
	return _active.duplicate()
