extends Node

# ── Resource Types ─────────────────────────────────────────────────────────
enum ResourceType { ESSENCE, SCRAP, MEAT, BONES, SOULS, GOLD }

const RESOURCE_NAMES: Dictionary = {
	ResourceType.ESSENCE: "Essence",
	ResourceType.SCRAP:   "Scrap",
	ResourceType.MEAT:    "Meat",
	ResourceType.BONES:   "Bones",
	ResourceType.SOULS:   "Souls",
	ResourceType.GOLD:    "Gold",
}

var resources: Dictionary = {
	ResourceType.ESSENCE: 0,
	ResourceType.SCRAP:   50,
	ResourceType.MEAT:    0,
	ResourceType.BONES:   0,
	ResourceType.SOULS:   0,
	ResourceType.GOLD:    150,
}

# ── Build Mode ──────────────────────────────────────────────────────────────
var is_build_mode: bool = true
var selected_item: PlaceableItem = null  # item picked from HUD

# ── Signals ─────────────────────────────────────────────────────────────────
signal resource_changed(type: int, new_amount: int)
signal mode_changed(build_mode: bool)
signal item_selected(item: PlaceableItem)

# ── Resource API ─────────────────────────────────────────────────────────────
func get_resource(type: int) -> int:
	return resources.get(type, 0)

func add_resource(type: int, amount: int) -> void:
	resources[type] = resources.get(type, 0) + amount
	emit_signal("resource_changed", type, resources[type])

func spend_resource(type: int, amount: int) -> bool:
	if resources.get(type, 0) < amount:
		return false
	resources[type] -= amount
	emit_signal("resource_changed", type, resources[type])
	return true

# Legacy helpers (GOLD)
func add_gold(amount: int) -> void:
	add_resource(ResourceType.GOLD, amount)

func spend_gold(amount: int) -> bool:
	return spend_resource(ResourceType.GOLD, amount)

# ── Mode API ─────────────────────────────────────────────────────────────────
func set_build_mode(enabled: bool) -> void:
	is_build_mode = enabled
	emit_signal("mode_changed", enabled)

func select_item(item: PlaceableItem) -> void:
	selected_item = item
	emit_signal("item_selected", item)
