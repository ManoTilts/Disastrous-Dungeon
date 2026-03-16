## MonsterSpawner — placed on FLOOR anchors; periodically spawns a simple monster.
extends Node2D

@export var spawn_interval: float = 12.0
@export var monster_scene:  PackedScene       # set in editor or .tres

var _timer: float = 3.0   # first monster shortly after placement

func _process(delta: float) -> void:
	if monster_scene == null:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = spawn_interval
		_spawn_monster()

func _spawn_monster() -> void:
	var m := monster_scene.instantiate() as Node2D
	m.global_position = global_position + Vector2(0, -20)
	get_parent().add_child(m)
