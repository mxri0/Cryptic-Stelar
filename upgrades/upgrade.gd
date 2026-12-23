class_name Upgrade
extends Resource

enum Stat {HEALTH, SPEED, DAMAGE, MAGNET, COUNT, COOLDOWN}

@export var id: StringName
@export var title: String
@export var text: String
@export var stat: Stat
@export var amount: float = 1.0
@export var max_stacks: int = 5
@export var weight: float = 1.0
