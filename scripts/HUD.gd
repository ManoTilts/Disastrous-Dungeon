extends CanvasLayer

## HUD — fully self-building prototype UI.
## Attach this script to a bare CanvasLayer node in Main.tscn.
## No children needed; everything is created in _ready().

# ── Resource display emoji/short names (no icon texture needed) ───────────────
const RES_ICON: Dictionary = {
	GameState.ResourceType.ESSENCE: "✨ Essence",
	GameState.ResourceType.SCRAP:   "⚙ Scrap",
	GameState.ResourceType.MEAT:    "🥩 Meat",
	GameState.ResourceType.BONES:   "🦴 Bones",
	GameState.ResourceType.SOULS:   "💀 Souls",
	GameState.ResourceType.GOLD:    "💰 Gold",
}

# Paths to PlaceableItem .tres files (populated automatically below)
const ITEM_PATHS: Array[String] = [
	"res://Scenes/SpikeTrap.tres",
	"res://Scenes/PendulumTrap.tres",
	"res://Scenes/WallBlade.tres",
	"res://Scenes/GoblinSpawner.tres",
]

# Friendly names shown on buttons (matches order of ITEM_PATHS)
const ITEM_LABELS: Array[String] = [
	"Spike Trap\n(Floor, 30 Scrap)",
	"Pendulum Trap\n(Ceiling, 50 Scrap)",
	"Wall Blade\n(Wall, 40 Scrap)",
	"Goblin Spawner\n(Floor, 60 Meat)",
]

# ── Internal refs ─────────────────────────────────────────────────────────────
var _res_labels:     Dictionary = {}   # ResourceType → Label
var _build_btn:      Button
var _wave_label:     Label
var _selected_label: Label
var _item_buttons:   Array[Button] = []
var _loaded_items:   Array         = []   # PlaceableItem resources

# ── Colours ───────────────────────────────────────────────────────────────────
const C_BG       := Color(0.08, 0.06, 0.12, 0.92)
const C_PANEL    := Color(0.12, 0.09, 0.18, 0.95)
const C_ACCENT   := Color(0.55, 0.25, 0.85, 1.0)
const C_TEXT     := Color(0.92, 0.88, 1.00, 1.0)
const C_DIM      := Color(0.55, 0.50, 0.65, 1.0)
const C_BUILD_ON := Color(0.30, 0.80, 0.40, 1.0)
const C_BUILD_OFF:= Color(0.70, 0.35, 0.20, 1.0)
const C_ITEM_SEL := Color(0.55, 0.25, 0.85, 1.0)
const C_ITEM_NRM := Color(0.18, 0.13, 0.26, 1.0)

func _ready() -> void:
	_load_items()
	_build_ui()
	_connect_signals()

# ── Load PlaceableItems ────────────────────────────────────────────────────────
func _load_items() -> void:
	for path in ITEM_PATHS:
		if ResourceLoader.exists(path):
			_loaded_items.append(load(path))
		else:
			_loaded_items.append(null)

# ── Build the full UI tree in code ────────────────────────────────────────────
func _build_ui() -> void:
	# ── TOP BAR: resources ────────────────────────────────────────────────────
	var top := _panel(
		Rect2(0, 0, 0, 48),
		C_BG,
		anchor_right = 1.0
	)
	top.name = "TopBar"
	add_child(top)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 24)
	hbox.position = Vector2(12, 0)
	top.add_child(hbox)

	for type in RES_ICON:
		var lbl := _label("%s: 0" % RES_ICON[type], 13)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.custom_minimum_size = Vector2(120, 48)
		hbox.add_child(lbl)
		_res_labels[type] = lbl

	# ── RIGHT PANEL: item selector ────────────────────────────────────────────
	var right := _panel(
		Rect2(0, 48, 180, 0),
		C_PANEL,
		anchor_right  = 1.0,
		anchor_bottom = 1.0,
		offset_left   = -180.0
	)
	right.name = "ItemPanel"
	add_child(right)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 6)
	vbox.position = Vector2(8, 8)
	right.add_child(vbox)

	var panel_title := _label("── BUILD ──", 12, C_ACCENT)
	panel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_title.custom_minimum_size = Vector2(164, 24)
	vbox.add_child(panel_title)

	for i in range(ITEM_LABELS.size()):
		var btn := Button.new()
		btn.text = ITEM_LABELS[i]
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(164, 56)
		_style_button(btn, C_ITEM_NRM)
		vbox.add_child(btn)
		_item_buttons.append(btn)

		var item_res = _loaded_items[i] if i < _loaded_items.size() else null
		btn.pressed.connect(_on_item_pressed.bind(i, item_res, btn))

	# Spacer
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	_selected_label = _label("Selected: None", 11, C_DIM)
	_selected_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selected_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_selected_label.custom_minimum_size = Vector2(164, 36)
	vbox.add_child(_selected_label)

	# ── BOTTOM BAR: mode toggle + expand + wave counter ───────────────────────
	var bot := _panel(
		Rect2(0, 0, 0, 52),
		C_BG,
		anchor_right  = 1.0,
		anchor_top    = 1.0,
		anchor_bottom = 1.0,
		offset_top    = -52.0
	)
	bot.name = "BottomBar"
	add_child(bot)

	var bhbox := HBoxContainer.new()
	bhbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bhbox.add_theme_constant_override("separation", 12)
	bhbox.position = Vector2(10, 8)
	bot.add_child(bhbox)

	_build_btn = Button.new()
	_build_btn.text = "🏗 Build Mode"
	_build_btn.custom_minimum_size = Vector2(160, 36)
	_style_button(_build_btn, C_BUILD_ON)
	_build_btn.pressed.connect(_on_build_mode_pressed)
	bhbox.add_child(_build_btn)

	var expand_btn := Button.new()
	expand_btn.text = "⬇ Expand Dungeon"
	expand_btn.custom_minimum_size = Vector2(180, 36)
	_style_button(expand_btn, Color(0.20, 0.15, 0.30))
	expand_btn.pressed.connect(_on_expand_dungeon_pressed)
	bhbox.add_child(expand_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "✖ Cancel (RMB / Esc)"
	cancel_btn.custom_minimum_size = Vector2(180, 36)
	_style_button(cancel_btn, Color(0.25, 0.10, 0.10))
	cancel_btn.pressed.connect(func(): GameState.select_item(null); _clear_item_selection())
	bhbox.add_child(cancel_btn)

	_wave_label = _label("Wave: 0  |  Adventurers: 0", 13, C_DIM)
	_wave_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wave_label.horizontal_alignment  = HORIZONTAL_ALIGNMENT_RIGHT
	_wave_label.vertical_alignment    = VERTICAL_ALIGNMENT_CENTER
	bhbox.add_child(_wave_label)

# ── Signal connections ────────────────────────────────────────────────────────
func _connect_signals() -> void:
	GameState.connect("resource_changed", _on_resource_changed)
	GameState.connect("mode_changed",     _on_mode_changed)
	AdventurerManager.connect("wave_started", _on_wave_started)

	# Refresh all on start
	for type in GameState.resources:
		_on_resource_changed(type, GameState.resources[type])

# ── Callbacks ─────────────────────────────────────────────────────────────────
func _on_resource_changed(type: int, amount: int) -> void:
	if _res_labels.has(type):
		var key: String = RES_ICON[type]
		_res_labels[type].text = "%s: %d" % [key, amount]

func _on_mode_changed(build_mode: bool) -> void:
	if _build_btn:
		_build_btn.text         = "🏗 Build Mode" if build_mode else "👁 Watch Mode"
		var c := C_BUILD_ON if build_mode else C_BUILD_OFF
		_style_button(_build_btn, c)

func _on_wave_started(wave_num: int) -> void:
	_update_wave_label(wave_num)

func _process(_delta: float) -> void:
	# Live update adventurer count
	if _wave_label:
		var count := AdventurerManager.get_active_adventurers().size()
		# We don't store the wave number here — re-read from AdventurerManager
		_wave_label.text = "Adventurers: %d" % count

func _on_item_pressed(idx: int, item_res, btn: Button) -> void:
	_clear_item_selection()
	btn.add_theme_color_override("font_color", Color.WHITE)
	_style_button(btn, C_ITEM_SEL)
	GameState.select_item(item_res)
	var name_str := ITEM_LABELS[idx].split("\n")[0]
	_selected_label.text = "Selected:\n%s" % name_str
	_selected_label.add_theme_color_override("font_color", C_ACCENT)

func _clear_item_selection() -> void:
	for b in _item_buttons:
		_style_button(b, C_ITEM_NRM)
		b.remove_theme_color_override("font_color")
	_selected_label.text = "Selected: None"
	_selected_label.remove_theme_color_override("font_color")

func _on_build_mode_pressed() -> void:
	GameState.set_build_mode(not GameState.is_build_mode)

func _on_expand_dungeon_pressed() -> void:
	GridManager.expand_dungeon()

func _on_wave_label(wave_num: int) -> void:
	_update_wave_label(wave_num)

func _update_wave_label(wave_num: int) -> void:
	if _wave_label:
		var count := AdventurerManager.get_active_adventurers().size()
		_wave_label.text = "Wave %d  |  Adventurers: %d" % [wave_num, count]

# ── UI helpers ────────────────────────────────────────────────────────────────
func _panel(rect: Rect2, color: Color,
		anchor_right: float  = 0.0,
		anchor_bottom: float = 0.0,
		anchor_top: float    = 0.0,
		offset_left: float   = 0.0,
		offset_top: float    = 0.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.anchor_right  = anchor_right
	p.anchor_bottom = anchor_bottom
	p.anchor_top    = anchor_top
	p.offset_left   = offset_left
	p.offset_top    = rect.position.y + offset_top
	if rect.size.y > 0:
		p.offset_bottom = p.offset_top + rect.size.y
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left     = 6
	style.corner_radius_top_right    = 6
	style.corner_radius_bottom_left  = 6
	style.corner_radius_bottom_right = 6
	p.add_theme_stylebox_override("panel", style)
	return p

func _label(text: String, size: int = 14, color: Color = C_TEXT) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	return lbl

func _style_button(btn: Button, color: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color              = color
	normal.corner_radius_top_left     = 5
	normal.corner_radius_top_right    = 5
	normal.corner_radius_bottom_left  = 5
	normal.corner_radius_bottom_right = 5
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.15)
	var press := normal.duplicate() as StyleBoxFlat
	press.bg_color = color.darkened(0.15)
	btn.add_theme_stylebox_override("normal",   normal)
	btn.add_theme_stylebox_override("hover",    hover)
	btn.add_theme_stylebox_override("pressed",  press)
	btn.add_theme_stylebox_override("focus",    normal)
	btn.add_theme_color_override("font_color",  C_TEXT)
	btn.add_theme_font_size_override("font_size", 12)
