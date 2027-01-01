class_name PowerData
extends Resource

enum Kind {ACTIVE, PASSIVE }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var kind: Kind = Kind.PASSIVE
@export var icon: Texture2D
@export var effect_scene: PackedScene
@export var cooldown: float = 1.0
@export var projectile_count: int =1
@export var shot_delay: float = 0.05
@export var upgrades: Array[Upgrade]
@export var start_delay: float = 0.0
@export var spacing: float = 0.0


	
	
