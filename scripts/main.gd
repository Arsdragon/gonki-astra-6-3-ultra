extends Node3D

func _ready() -> void:
	print("Ridgeway / ", Engine.get_version_info().string, " ", ProjectSettings.get_setting("physics/3d/physics_engine"))
