class_name CardData
extends  Resource

enum Family {RED, GREEN, BLUE}

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var family : Family = Family.RED
@export var icon: Texture2D
@export var powers: Array[PowerData] = []
@export var weight: float = 1.0
@export var awaken_power: PowerData
