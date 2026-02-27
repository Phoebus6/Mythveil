extends Resource
class_name ShrineOptionData

@export var id: String = "option_id"
@export var title: String = "Power Name"
@export_multiline var description: String = "+50% Damage, -10% HP"
@export var icon: Texture2D

# Future-proofing costs
@export_enum("None", "Gold", "Health", "MaxHP") var cost_type: int = 0
@export var cost_amount: int = 0

# Visual Flair
@export var is_curse: bool = false # Makes text red maybe idk idk?
