class_name PlaceableItem
extends Resource

@export var display_name: String = ""
@export var icon: Texture2D
@export var scene: PackedScene        # the actual trap / spawner scene
@export var cost: int = 50
@export var cost_resource: int = GameState.ResourceType.SCRAP
@export var valid_surfaces: Array[AnchorPoint.Surface] = []
@export var description: String = ""
