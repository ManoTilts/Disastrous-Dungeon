class_name Adventurer
extends CharacterBody2D

# ── Adventurer Types ──────────────────────────────────────────────────────────
enum AdventurerType { SCOUT, WARRIOR, MAGE }

@export var adventurer_type: AdventurerType = AdventurerType.SCOUT
@export var move_speed: float = 80.0

# ── Stats ─────────────────────────────────────────────────────────────────────
var max_health: int
var health:     int
var loot:       Dictionary  # ResourceType → amount

# ── State Machine ──────────────────────────────────────────────────────────────
enum State { ENTERING, EXPLORING, FLEEING, DEAD }
var state: State = State.ENTERING

# ── Movement ──────────────────────────────────────────────────────────────────
var _direction: int = 1   # 1 = right, -1 = left
var _gravity:   float = 600.0

signal died

func _ready() -> void:
	add_to_group("adventurer")
	_setup_stats()

func _setup_stats() -> void:
	match adventurer_type:
		AdventurerType.SCOUT:
			max_health = 30
			loot = {
				GameState.ResourceType.ESSENCE: 5,
				GameState.ResourceType.SCRAP:   3,
			}
		AdventurerType.WARRIOR:
			max_health = 80
			loot = {
				GameState.ResourceType.SCRAP: 10,
				GameState.ResourceType.MEAT:  5,
				GameState.ResourceType.BONES: 3,
			}
		AdventurerType.MAGE:
			max_health = 50
			loot = {
				GameState.ResourceType.ESSENCE: 15,
				GameState.ResourceType.SOULS:   2,
			}
	health = max_health

func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return

	# Apply gravity
	if not is_on_floor():
		velocity.y += _gravity * delta
	else:
		velocity.y = 0.0

	match state:
		State.ENTERING, State.EXPLORING:
			_move_horizontally(delta)
		State.FLEEING:
			_flee(delta)

	move_and_slide()

func _move_horizontally(_delta: float) -> void:
	velocity.x = move_speed * _direction
	# Turn around at room edges (simple wall bounce)
	if is_on_wall():
		# Try to descend — if there's floor below, we're at an edge
		_direction *= -1
		# Attempt to step down (fall through gap to next floor)
		velocity.y = 50.0

func _flee(_delta: float) -> void:
	# Run back to the left (dungeon entrance)
	velocity.x = -move_speed * 2.0

# ── Damage & Death ────────────────────────────────────────────────────────────
func take_damage(amount: int) -> void:
	if state == State.DEAD:
		return
	health -= amount
	if health <= 0:
		_die()
	elif health < max_health * 0.3:
		state = State.FLEEING

func _die() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	ResourceManager.drop_resources(global_position, loot)
	emit_signal("died")
	queue_free()
